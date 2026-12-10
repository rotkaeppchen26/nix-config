{ ... }:
{
  flake.nixosModules.feature-media = {
    lib, config, pkgs, ...
  }: let
    cfg = config.features.apps.media;
    sub = name: default:
      lib.mkOption {
        type = lib.types.bool;
        inherit default;
        description = "Enable ${name}.";
      };
  in {
    options.features.apps.media = {
      enable = lib.mkEnableOption "media players and tooling";
      music = sub "CD ripping, tagging and music playback" false;
    };

    config = lib.mkIf cfg.enable {

      environment.systemPackages = with pkgs; [
        plex-htpc
        haruna
      ] ++ lib.optionals cfg.music [
        # rip
        abcde
        sound-juicer
        # tag
        kid3
        picard
        # play
        rhythmbox
        ffmpeg
      ];

      xdg.portal = {
        # Plex login fix
        enable = true;
        xdgOpenUsePortal = true;
      };

    };
  };
}
