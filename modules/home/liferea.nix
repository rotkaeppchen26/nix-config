{ ... }:
{
  flake.homeModules.liferea = {
    lib, config, pkgs, ...
  }: let
    cfg = config.features.liferea;
    enabledFeeds = lib.filter (f: f.enable) cfg.feeds;
    outline = f: let
      title = lib.escapeXML f.title;
      htmlUrl = lib.optionalString (f.htmlUrl != null) " htmlUrl=\"${lib.escapeXML f.htmlUrl}\"";
    in "    <outline title=\"${title}\" text=\"${title}\" type=\"rss\" xmlUrl=\"${lib.escapeXML f.url}\"${htmlUrl}/>";
    feedlist = pkgs.writeText "liferea-feedlist.opml" ''
      <?xml version="1.0"?>
      <opml version="1.0">
        <head>
          <title>feedlist</title>
        </head>
        <body>
      ${lib.concatMapStringsSep "\n" outline enabledFeeds}
        </body>
      </opml>
    '';
    target = "${config.xdg.configHome}/liferea/feedlist.opml";
    stamp = "${config.xdg.stateHome}/liferea/feedlist.opml.source";
  in {
    options.features.liferea = {
      enable = lib.mkEnableOption "Liferea with a feed list managed in git";
      feeds = lib.mkOption {
        default = [];
        description = "RSS/Atom feeds written to the Liferea feed list.";
        type = lib.types.listOf (lib.types.submodule {
          options = {
            enable = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Include this feed in the feed list.";
            };
            title = lib.mkOption {
              type = lib.types.str;
              description = "Feed title shown in Liferea.";
            };
            url = lib.mkOption {
              type = lib.types.str;
              description = "Feed URL (RSS or Atom).";
            };
            htmlUrl = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Website of the feed.";
            };
          };
        });
      };
    };

    config = lib.mkIf cfg.enable {
      home.packages = [ pkgs.liferea ];

      # Liferea replaces feedlist.opml on save, so install a writable copy instead of a symlink.
      # The copy is refreshed only when the feed list in git changes; feeds added in the UI
      # survive until then. The previous file is kept as feedlist.opml.bak.
      home.activation.lifereaFeedlist = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ "$(cat ${lib.escapeShellArg stamp} 2>/dev/null)" != "${feedlist}" ]; then
          run mkdir -p "$(dirname ${lib.escapeShellArg target})" "$(dirname ${lib.escapeShellArg stamp})"
          if [ -f ${lib.escapeShellArg target} ]; then
            run cp ${lib.escapeShellArg target} ${lib.escapeShellArg "${target}.bak"}
          fi
          run install -m 644 ${feedlist} ${lib.escapeShellArg target}
          if [ -z "''${DRY_RUN:-}" ]; then
            echo "${feedlist}" > ${lib.escapeShellArg stamp}
          fi
        fi
      '';
    };
  };
}
