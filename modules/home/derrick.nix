{ self, ... }:
{
  flake.nixosModules.home-derrick = import ./_mkUser.nix {
    name = "derrick";
    description = "derrick";
    packages = pkgs:
      with pkgs; [
        protonplus
        edopro
        forge-mtg
        gimp krita
        abcde
        sound-juicer
        kid3
        picard
        pavucontrol
        rhythmbox
      ];
    homeModules = with self.homeModules; [
      git
      nix-config
      yarr
      {
        programs.fish.enable = true;
        features.nixConfig.makefileLink = true;
        features.yarr.enable = true;
      }
    ];
  };
}
