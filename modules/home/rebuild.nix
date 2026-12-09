{ ... }:
{
  flake.homeModules.rebuild = {
    lib, config, ...
  }: let
    cfg = config.features.rebuild;
  in {
    options.features.rebuild = {
      enable = lib.mkEnableOption "fish function `rebuild` to run the nix-config Makefile from anywhere";
      repo = lib.mkOption {
        type = lib.types.str;
        default = "${config.home.homeDirectory}/nix-config";
        description = "Path of the nix-config git checkout.";
      };
    };

    config = lib.mkIf cfg.enable {
      programs.fish.functions.rebuild = {
        description = "Run the nix-config Makefile: rebuild <host> [msg=...]";
        body = ''
          if test (count $argv) -eq 0
            echo "usage: rebuild <host> [msg=\"...\"]" >&2
            return 1
          end
          make -C ${lib.escapeShellArg cfg.repo} $argv
        '';
      };
    };
  };
}
