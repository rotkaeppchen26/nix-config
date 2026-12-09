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
      link = lib.mkOption {
        type = lib.types.raw;
        readOnly = true;
        default = path: config.lib.file.mkOutOfStoreSymlink "${cfg.path}/${path}";
        description = "Out-of-store symlink to a file in the checkout, by relative path.";
      };
    };

    config = lib.mkIf cfg.makefileLink {
      home.file."Makefile".source = config.lib.file.mkOutOfStoreSymlink "${cfg.path}/Makefile";
    };
  };
}
