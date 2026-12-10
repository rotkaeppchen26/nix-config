{ inputs, ... }:
{
  flake.nixosModules.packages = {pkgs, ...}: {

    environment.systemPackages = with pkgs; [
      inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
      keepassxc
      obsidian

      # cli tools
      lshw  # hardware listener
      ncdu
      p7zip
      unrar
    ];

  };
}
