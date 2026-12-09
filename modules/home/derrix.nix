{ self, ... }:
{
  flake.nixosModules.home-derrix = import ./_mkUser.nix {
    name = "derrix";
    description = "derrix";
    packages = pkgs:
      with pkgs; [

      ];
    homeModules = with self.homeModules; [
      git
      nix-config
      yarr
      {
        programs.fish.enable = true;
        #features.nixConfig.makefileLink = true;
        features.yarr.enable = true;
      }
    ];
  };
}
