{ ... }:
{
  flake.nixosModules.feature-streaming = {
    lib, config, pkgs, ...
  }: let
    cfg = config.features.apps.streaming;
  in {
    options.features.apps.streaming = {
      enable = lib.mkEnableOption "game streaming clients (moonlight, parsec)";
      host.enable = lib.mkEnableOption "sunshine game streaming host";
    };

    config = lib.mkMerge [
      (lib.mkIf cfg.enable {
        environment.systemPackages = with pkgs; [
          moonlight-qt
          parsec-bin
        ];
      })

      (lib.mkIf cfg.host.enable {
        services.sunshine = {
          enable = true;
          autoStart = false;
          openFirewall = true;
          capSysAdmin = true;
        };
      })
    ];
  };
}
