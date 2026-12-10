{ self, ... }:
{
  flake.nixosModules.home-derrick = import ./_mkUser.nix {
    name = "derrick";
    description = "derrick";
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
