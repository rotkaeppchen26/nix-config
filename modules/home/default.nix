{ self, inputs, lib, ... }: {
  # Provides the mergeable flake.homeModules option
  imports = [ inputs.home-manager.flakeModules.home-manager ];

  flake.nixosModules.home = { ... }: {
    imports = [ inputs.home-manager.nixosModules.home-manager ]
      ++ lib.attrValues (lib.filterAttrs (n: _: lib.hasPrefix "home-" n) self.nixosModules);

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "bak";
      extraSpecialArgs = { inherit inputs; };
    };
  };
}
