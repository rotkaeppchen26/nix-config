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
        liferea
        rhythmbox
      ];
    homeModules = with self.homeModules; [
      git
      liferea
      {
        programs.fish.enable = true;
      }
    ];
  };
}
