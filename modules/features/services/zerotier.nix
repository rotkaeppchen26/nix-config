{ ... }:
{
  flake.nixosModules.feature-service-zerotier = {
    lib, config, ...
  }: let
    cfg = config.features.services.zerotier;
  in {
    options.features.services.zerotier = {
      enable = lib.mkEnableOption "ZeroTier VPN";
    };

    config = lib.mkIf cfg.enable {
      services.zerotierone.enable = true;
    };
  };
}
