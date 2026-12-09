{ ... }:
{
  flake.homeModules.nix-config = {
    lib, config, ...
  }: let
    cfg = config.features.nixConfig;
  in {
    options.features.nixConfig = {
      makefileLink = lib.mkEnableOption "~/Makefile link to the nix-config Makefile";
      path = lib.mkOption {
        type = lib.types.str;
        default = "${config.home.homeDirectory}/nix-config";
        description = "Path of the nix-config git checkout.";
      };
    };

    config = lib.mkIf cfg.makefileLink {
      home.file."Makefile".source = config.lib.file.mkOutOfStoreSymlink "${cfg.path}/Makefile";
    };
  };
}
