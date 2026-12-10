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
          communication.apps = [
            "discord" "discord-canary" "vesktop"
            "element"
            "thunderbird" "tutanota"
          ];
          gaming = {
            enable = true;
            cardgames = true;
            rpgmaker.enable = true;
            emulators.devices = [
              "nes" "snes"
              "gb" "gbc" "gba"
              "nds" "3ds"
              "gamecube" "wii" "switch"
              "ps1" "ps2" "ps3" "psp"
              "saturn"
            ];
          };
          graphics.enable = true;
          streaming = {
            enable = true;
            host.enable = true;
          };
          media = {
            enable = true;
            music = true;
          };
        };

        features.development = {
          enable = true;
          android = true;
        };

        features.services = {
          flatpak.enable = true;
          zerotier.enable = true;
          nix-ld.enable = true;
        };
      }
    ];
  };

}
