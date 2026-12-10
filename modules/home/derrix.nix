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
      shell
      rebuild
      yarr
      {
        programs.fish.enable = true;
        features.rebuild.enable = true;
        features.yarr.enable = true;
      }
    ];
  };
}
