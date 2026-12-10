{ self, ... }:
{
  flake.nixosModules.home-derrick = import ./_mkUser.nix {
    name = "derrick";
    description = "derrick";
    packages = pkgs:
      with pkgs; [
        krita
      ];
    homeModules = with self.homeModules; [
      git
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
