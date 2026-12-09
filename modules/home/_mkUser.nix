{
  name,
  description ? name,
  groups ? [],
  packages ? (pkgs: []),
  homeModules ? [],
  ...
}: {
  lib, config, pkgs, ...
}: let
  cfg = config.home.${name};
in {
  options.home.${name} = {
    enable = lib.mkEnableOption "user ${name}";
    admin = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Grant sudo access via the wheel group.";
    };
    homeManager = {
      enable = lib.mkEnableOption "home-manager for user ${name}";
      stateVersion = lib.mkOption {
        type = lib.types.str;
        default = "26.05";
        description = "home.stateVersion of the home-manager configuration.";
      };
      modules = lib.mkOption {
        type = lib.types.listOf lib.types.deferredModule;
        default = [];
        description = "Extra host-specific home-manager modules for user ${name}.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    users.users.${name} = {
      inherit description;
      isNormalUser = true;
      extraGroups =
        ["networkmanager"]
        ++ groups
        ++ lib.optional cfg.admin "wheel";
        #++ lib.optional cfg.features.services.docker.enable "docker";
      packages = packages pkgs;
    };

    home-manager.users.${name} = lib.mkIf cfg.homeManager.enable {
      imports = homeModules ++ cfg.homeManager.modules;
      home.stateVersion = cfg.homeManager.stateVersion;
    };
  };
}
