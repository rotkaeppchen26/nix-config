{ ... }:
{
  flake.nixosModules.feature-communication = {
    lib, config, pkgs, ...
  }: let
    cfg = config.features.apps.communication;

    clients = {
      discord = "discord";
      discord-canary = "discord-canary";
      vesktop = "vesktop";
      element = "element-desktop";
      thunderbird = "thunderbird";
      tutanota = "tutanota-desktop";
    };
  in {
    options.features.apps.communication = {
      apps = lib.mkOption {
        type = lib.types.listOf (lib.types.enum (lib.attrNames clients));
        default = [];
        example = [ "vesktop" "thunderbird" ];
        description = "Chat and mail clients to install.";
      };
    };

    config = lib.mkIf (cfg.apps != []) {
      environment.systemPackages = map (a: pkgs.${clients.${a}}) cfg.apps;
    };
  };
}
