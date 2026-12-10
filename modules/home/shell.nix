{ ... }:
{
  flake.homeModules.shell = { pkgs, ... }: {
    home.packages = with pkgs; [
      fortune # shell greeting
      eza     # aliased as ls in fish
      fd      # modern find
    ];

    programs.fish = {
      shellAliases = {
        # file management
        ls = "eza";
        lla = "eza -la";
      };

      functions = {
        fish_greeting = "fortune";

        cls = "clear && pwd && ls $argv";
      };

      plugins = [
        # auto-close brackets and quotes
        {
          name = "autopair";
          src = pkgs.fishPlugins.autopair.src;
        }
      ];
    };

    # nushell keeps its own structured ls; fish, starship and zoxide are set up system-wide
    programs.nushell = {
      enable = true;
      loadSessionVariables = true;

      settings.show_banner = false;

      shellAliases = {
        lla = "ls -la";
      };

      extraConfig = ''
        # clear, then show where you are and what is here
        def cls [...args] {
          clear
          print (pwd)
          ls ...$args
        }

        ${pkgs.fortune}/bin/fortune
      '';
    };

    # prompt and smart cd for nushell only; fish gets them from features.shell
    programs.starship = {
      enable = true;
      enableFishIntegration = false;
    };

    programs.zoxide = {
      enable = true;
      enableFishIntegration = false;
      options = [ "--cmd" "cd" ];
    };
  };
}
