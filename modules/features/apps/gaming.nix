{ ... }:
{
  flake.nixosModules.feature-gaming = {
    lib, config, pkgs, ...
  }: let
    cfg = config.features.apps.gaming;
    sub = name: default:
      lib.mkOption {
        type = lib.types.bool;
        inherit default;
        description = "Enable ${name}.";
      };
  in {
    options.features.apps.gaming = {
      enable = lib.mkEnableOption "gaming launchers and tooling";
      cardgames = sub "card game clients (edopro, forge-mtg)" false;
    };

    config = lib.mkIf cfg.enable {

      programs.steam = {
        enable = true;
        gamescopeSession.enable = true;
      };

      programs.gamemode.enable = true;

      environment.systemPackages = with pkgs; [
        gamescope
        vulkan-tools
        mangohud

        # proton tooling
        protonup-qt
        protontricks

        # Installers & Launchers
        unstable.umu-launcher
        faugus-launcher
        heroic
      ] ++ lib.optionals cfg.cardgames [
        edopro
        forge-mtg
      ];

    };
  };
}
