{
  self,
  inputs,
  ...
}: {

  flake.nixosConfigurations.lenny = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      system features home
      ./_hardware-configuration.nix
      ./_system.nix
      inputs.nixos-hardware.nixosModules.lenovo-legion-16iah7h
      {
        networking.hostName = "lenny";
        system.stateVersion = "25.05";

        home.derrix = {
          enable = true;
          admin = true;
          homeManager.enable = true;
        };

        features.desktop = "kde";

        features.shell = {
          enable = true;
          users = [ "derrix" ];
        };

        features.hardware.kone-aimo.enable = true;

        features.apps = {
          communication.apps = [ "discord-canary" "thunderbird" ];
          gaming = {
            enable = true;
            cardgames = false;
            rpgmaker.enable = true;
          };
          graphics.enable = true;
          media.enable = true;
        };

        features.development.enable = true;

        features.services = {
          podman.enable = true;
          appimage.enable = true;
          flatpak.enable = true;
          nix-ld.enable = true;
        };

      }
    ];
  };

}
