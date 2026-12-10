{ ... }:
{
  flake.homeModules.git = {
    programs.fish = {
      shellAliases = {
        giff = "git diff";
        gip = "git pull";
        gus = "git status";
        gf = "forgit";
      };

      functions = {
        gipz = ''
          git pull
          zeditor .
        '';

        forgit = {
          description = "Applies git command to all repos in CWD";
          body = builtins.readFile ./git/forgit.fish;
        };
      };
    };

    programs.nushell = {
      shellAliases = {
        giff = "git diff";
        gip = "git pull";
        gus = "git status";
        gf = "forgit";
      };

      # home-manager writes extraConfig above the aliases, so `gf` can use the forgit def
      extraConfig = ''
        # git pull, then open the repo in Zed
        def gipz [] {
          git pull
          zeditor .
        }

      '' + builtins.readFile ./git/forgit.nu;
    };

    programs.git = {
      enable = true;

      settings = {
        user = {
          name = "derrick";
          email = "drunkenplayer9@gmail.com";
        };

        init.defaultBranch = "main";
        push.autoSetupRemote = true;

        credential.helper = "store";
        "credential \"https://github.com\"" = {
          helper = [
            ""
            "!/run/current-system/sw/bin/gh auth git-credential"
          ];
        };
      };
    };
  };
}
