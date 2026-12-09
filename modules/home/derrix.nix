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
      {
        programs.fish.enable = true;
      }
    ];
  };
}
