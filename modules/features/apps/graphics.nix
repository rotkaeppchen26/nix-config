{ ... }:
{
  flake.nixosModules.feature-graphics = {
    lib, config, pkgs, ...
  }: let
    cfg = config.features.apps.graphics;
  in {
    options.features.apps.graphics = {
      enable = lib.mkEnableOption "drawing and image editing";
    };

    config = lib.mkIf cfg.enable {
      environment.systemPackages = with pkgs; [
        krita
      ];
    };
  };
}
