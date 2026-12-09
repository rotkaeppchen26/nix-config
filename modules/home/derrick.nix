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
      nix-config
      liferea
      {
        programs.fish.enable = true;
        features.nixConfig.makefileLink = true;

        # set enable = true to manage the liferea feed list from here
        features.liferea = {
          enable = false;
          feeds = [
            {
              title = "NixOS announcements";
              url = "https://nixos.org/blog/announcements-rss.xml";
              htmlUrl = "https://nixos.org/blog/announcements";
            }
          ];
        };
      }
    ];
  };
}
