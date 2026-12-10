{ ... }:
{
  flake.homeModules.yarr = {
    lib, config, pkgs, ...
  }: let
    cfg = config.features.yarr;
    dir = "${config.xdg.configHome}/yarr";
    db = "${dir}/storage.db";
    opml = "${dir}/feeds.opml";
    url = "http://${cfg.address}:${toString cfg.port}";

    # same escaping as Go's html.EscapeString, which yarr uses for its own OPML export
    esc = x: "replace(replace(replace(replace(replace(coalesce(${x}, ''), '&', '&amp;'), '<', '&lt;'), '>', '&gt;'), '\"', '&#34;'), '''', '&#39;')";
    feedLine = indent: f: "'${indent}<outline type=\"rss\" text=\"' || ${esc "${f}.title"} || '\" xmlUrl=\"' || ${esc "${f}.feed_link"} || '\" htmlUrl=\"' || ${esc "${f}.link"} || '\"/>'";

    # yarr export order: folders (title, nocase) with their feeds, then feeds without folder
    exportSql = pkgs.writeText "yarr-opml.sql" ''
      with fo as (
        select id, title from folders
        where exists (select 1 from feeds where feeds.folder_id = folders.id)
      ),
      rows as (
        select 0 as grp, fo.title as k1, fo.id as k2, 0 as k3, ''' as k4, 0 as k5,
               '  <outline text="' || ${esc "fo.title"} || '">' as line
          from fo
        union all
        select 0, fo.title, fo.id, 1, fe.title, fe.id, ${feedLine "    " "fe"}
          from feeds fe join fo on fe.folder_id = fo.id
        union all
        select 0, fo.title, fo.id, 2, ''', 0, '  </outline>'
          from fo
        union all
        select 1, ''', 0, 1, fe.title, fe.id, ${feedLine "  " "fe"}
          from feeds fe where fe.folder_id is null
      )
      select line from rows
      order by grp, k1 collate nocase, k2, k3, k4 collate nocase, k5;
    '';

    # report a broken feeds.opml link on stderr (journal) and as a desktop notification
    checkLink = ''
      problem=""
      if [ ! -L "$out" ]; then
        problem="$out is not a symlink into the nix-config checkout"
      elif [ ! -d "$(dirname "$(readlink "$out")")" ]; then
        problem="$out points to $(readlink "$out"), but that folder does not exist; check features.rebuild.repo"
      fi
      report() {
        echo "yarr: $1" >&2
        notify-send -u critical -a yarr "yarr feed list" "$1" 2>/dev/null || true
      }
    '';

    export = pkgs.writeShellApplication {
      name = "yarr-opml-export";
      runtimeInputs = with pkgs; [ sqlite coreutils diffutils gnugrep libnotify ];
      text = ''
        db=${lib.escapeShellArg db}
        out=${lib.escapeShellArg opml}
        [ -f "$db" ] || exit 0
        ${checkLink}
        if [ -n "$problem" ]; then
          report "export failed: $problem"
          exit 1
        fi

        # collect a burst of writes into one export
        sleep 5

        feeds=$(sqlite3 -readonly "$db" "select count(*) from feeds" 2>/dev/null || echo 0)
        if [ "$feeds" = 0 ] && grep -q xmlUrl "$out" 2>/dev/null; then
          echo "yarr db has no feeds; keep $out"
          exit 0
        fi

        tmp=$(mktemp)
        trap 'rm -f "$tmp"' EXIT
        {
          echo '<?xml version="1.0" encoding="UTF-8"?>'
          echo '<opml version="1.1">'
          echo '<head><title>subscriptions</title></head>'
          echo '<body>'
          sqlite3 -readonly -batch -noheader -list "$db" < ${exportSql}
          echo '</body>'
          echo '</opml>'
        } > "$tmp"

        # write through the symlink, so the file in the git checkout changes
        if ! cmp -s "$tmp" "$out"; then
          cat "$tmp" > "$out"
          echo "exported $feeds feeds to $(realpath "$out")"
        fi
      '';
    };

    seed = pkgs.writeShellApplication {
      name = "yarr-opml-seed";
      runtimeInputs = with pkgs; [ sqlite curl coreutils gnugrep libnotify ];
      text = ''
        out=${lib.escapeShellArg opml}
        ${checkLink}
        if [ -n "$problem" ]; then
          report "no restore: $problem"
          exit 0
        fi
        grep -q xmlUrl "$out" 2>/dev/null || exit 0

        for _ in $(seq 50); do
          curl -fsS -o /dev/null ${url}/ && break
          sleep 0.2
        done

        feeds=$(sqlite3 -readonly ${lib.escapeShellArg db} "select count(*) from feeds" 2>/dev/null || echo 0)
        if [ "$feeds" = 0 ]; then
          curl -fsS -o /dev/null -F "opml=@$out" ${url}/opml/import
          echo "imported feeds from $(realpath "$out")"
        fi
      '';
    };
  in {
    options.features.yarr = {
      enable = lib.mkEnableOption "yarr RSS reader with the feed list kept in git";
      address = lib.mkOption {
        type = lib.types.str;
        default = "127.0.0.1";
        description = "Address of the yarr web UI.";
      };
      port = lib.mkOption {
        type = lib.types.port;
        default = 7070;
        description = "Port of the yarr web UI.";
      };
      opmlFile = lib.mkOption {
        type = lib.types.str;
        default = "files/yarr/${config.home.username}.opml";
        description = "OPML feed list, relative to features.rebuild.repo.";
      };
    };

    config = lib.mkIf cfg.enable {
      home.packages = [ pkgs.yarr export ];

      # out-of-store symlink, so exports write into the git checkout
      xdg.configFile."yarr/feeds.opml".source =
        config.lib.file.mkOutOfStoreSymlink "${config.features.rebuild.repo}/${cfg.opmlFile}";

      home.activation.yarrFeedlistCheck = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        target=${lib.escapeShellArg "${config.features.rebuild.repo}/${cfg.opmlFile}"}
        if [ ! -d "$(dirname "$target")" ]; then
          warnEcho "yarr: $(dirname "$target") does not exist; feed export and restore are off. Check features.rebuild.repo."
        elif [ ! -f "$target" ]; then
          warnEcho "yarr: $target does not exist yet; the first export creates it."
        fi
      '';

      systemd.user.services.yarr = {
        Unit.Description = "yarr RSS reader";
        Service = {
          ExecStart = "${lib.getExe pkgs.yarr} -addr ${cfg.address}:${toString cfg.port} -db ${db}";
          ExecStartPost = lib.getExe seed;
          Restart = "on-failure";
        };
        Install.WantedBy = [ "default.target" ];
      };

      systemd.user.services.yarr-opml-export = {
        Unit.Description = "Export yarr feeds to the OPML file in nix-config";
        Service = {
          Type = "oneshot";
          ExecStart = lib.getExe export;
        };
      };

      systemd.user.paths.yarr-opml-export = {
        Unit.Description = "Watch the yarr database for changes";
        Path = {
          PathModified = [ db "${db}-wal" ];
        };
        Install.WantedBy = [ "default.target" ];
      };
    };
  };
}
