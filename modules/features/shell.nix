{ ... }:
{
  flake.nixosModules.feature-shell = {
    lib, config, pkgs, ...
  }: let
    cfg = config.features.shell;
  in {
    options.features.shell = {
      enable = lib.mkEnableOption "fish shell with starship, zoxide and direnv";
      users = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = "Users that get fish as login shell.";
      };
    };

    config = lib.mkIf cfg.enable {
      users.users = lib.genAttrs cfg.users (_: { shell = pkgs.fish; });

      programs.fish.enable = true;
      programs.starship.enable = true;
      programs.zoxide = {
        enable = true;
        flags = [ "--cmd cd" ];
      };

      # starship uses nerd font symbols
      fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

      # enable direnv for easier dev shells
      programs.direnv.enable = true;
    };
  };
}
