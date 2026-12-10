{
  self,
  inputs,
  ...
}: {

  flake.nixosConfigurations.holly = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      system features home
      ./_hardware-configuration.nix
      ./_system.nix
      {
        networking.hostName = "nixos";
        system.stateVersion = "25.05";

        home.derrick = {
          enable = true;
          admin = true;
        };

        features.desktop = "kde";

        features.shell = {
          enable = true;
          users = [ "derrick" ];
        };

        features.apps = {
          gaming = {
            enable = true;
            cardgames = true;
          };
          media.enable = true;
        };

        features.development.enable = true;

        features.services.flatpak.enable = true;
      }
    ];
  };

}
