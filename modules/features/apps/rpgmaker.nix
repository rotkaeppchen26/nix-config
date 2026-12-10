{ ... }:
{
  flake.nixosModules.feature-rpgmaker = {
    lib, config, pkgs, ...
  }: let
    cfg = config.features.apps.gaming.rpgmaker;

    # RPG Maker MV core scripts before corescript PR #191 (2018-10) freeze the screen when the clock
    # jumps back: Graphics.render checks `this._skipCount === 0`, the fix is `<= 0`
    rpgmv-fix-freeze = pkgs.writeShellApplication {
      name = "rpgmv-fix-freeze";
      runtimeInputs = with pkgs; [ coreutils gnugrep gnused ];
      text = ''
        bug='this\._skipCount *=== *0'
        fixed='this\._skipCount *<= *0'

        count() {
          grep -oE "$1" "$2" | wc -l
        }

        fix_game() {
          local dir=$1 core=""
          for c in "$dir/www/js/rpg_core.js" "$dir/js/rpg_core.js"; do
            if [ -f "$c" ]; then
              core=$c
              break
            fi
          done
          if [ -z "$core" ]; then
            echo "$dir: no www/js/rpg_core.js or js/rpg_core.js (not RPG Maker MV, or packed into the exe)" >&2
            return 1
          fi

          local bad good
          bad=$(count "$bug" "$core")
          good=$(count "$fixed" "$core")
          if [ "$bad" -eq 0 ] && [ "$good" -ge 1 ]; then
            echo "$core: already fixed"
            return 0
          fi
          if [ "$bad" -ne 1 ]; then
            echo "$core: expected 1 'this._skipCount === 0', found $bad; no change" >&2
            return 1
          fi

          if [ ! -e "$core.orig" ]; then
            cp -p "$core" "$core.orig"
          fi
          sed -E -i 's/this\._skipCount( *)===( *)0/this._skipCount\1<=\20/' "$core"
          echo "$core: fixed (backup: $core.orig)"
        }

        if [ "''${1:-}" = "-h" ] || [ "''${1:-}" = "--help" ]; then
          echo "usage: rpgmv-fix-freeze [game-dir ...]  (default: current folder)"
          echo "Fixes the RPG Maker MV screen freeze (corescript PR #191) in rpg_core.js."
          exit 0
        fi

        status=0
        for dir in "''${@:-.}"; do
          fix_game "$dir" || status=1
        done
        exit "$status"
      '';
    };
  in {
    options.features.apps.gaming.rpgmaker = {
      enable = lib.mkEnableOption "RPG Maker tools (rpgmv-fix-freeze)";
    };

    config = lib.mkIf (config.features.apps.gaming.enable && cfg.enable) {
      environment.systemPackages = [ rpgmv-fix-freeze ];
    };
  };
}
