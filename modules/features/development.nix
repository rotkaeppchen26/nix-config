{ ... }:
{
  flake.nixosModules.feature-development = {
    lib, config, pkgs, ...
  }: let
    cfg = config.features.development;
  in {
    options.features.development = {
      enable = lib.mkEnableOption "development stuff";
      android = lib.mkEnableOption "Android device tools (adb, fastboot, scrcpy)";
    };

    config = lib.mkIf cfg.enable {

        programs.devenv.enable = true;

      environment.systemPackages = with pkgs; [
        # editors
        helix
        #vscode
        msedit
        unstable.zed-editor-fhs

        # web stuff
        wget
        curl
        git
        gh

        # build+
        jq
        gnumake

        # lsp
        nixd
        rust-analyzer

      ] ++ lib.optionals cfg.android [
        android-tools
        scrcpy
      ];

    };
  };
}
