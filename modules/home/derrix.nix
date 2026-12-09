{ self, ... }:
{
  flake.nixosModules.home-derrix = import ./_mkUser.nix {
    name = "derrix";
    description = "derrix";
    packages = pkgs:
      with pkgs; [
        liferea
      ];
    homeModules = with self.homeModules; [
      git
      nix-config
      liferea
      {
        programs.fish.enable = true;
        #features.nixConfig.makefileLink = true;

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
