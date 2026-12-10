{ pkgs, ... }:

{
  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true;

  boot.blacklistedKernelModules = [ "hid_gc" ];
  # gcc adapter overclocking mod
  #boot.extraModulePackages = [
  #  config.boot.kernelPackages.gcadapter-oc-kmod
  #];
  #boot.kernelModules = [
  #  "gcadapter_oc"
  #];

  # Mount second drive to /mnt/geldspeicher
  fileSystems."/mnt/geldspeicher" = {
    device = "/dev/disk/by-uuid/97332ade-4f93-431b-b8a7-566d8ab7530f";
    fsType = "ext4";
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  services.xserver.videoDrivers = [ "amdgpu" ];

  # Enable CUPS to print documents.
  services.printing.enable = true;

  xdg.portal = {
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
    ];
    config = {
      common = {
        default = [ "gtk" ];
      };
    };
  };

  #  rules
  services.udev.packages = with pkgs; [
    dolphin-emu
    game-devices-udev-rules
  ];

  services.sunshine = {
    enable = true;
    autoStart = false;
    openFirewall = true;
    capSysAdmin = true;
  };

  services.zerotierone = {
    enable = true;
  };

  programs.partition-manager.enable = true;

  environment.systemPackages = with pkgs; [
    lshw ncdu unrar
    discord vesktop
    qpwgraph ffmpeg

    mangohud
    mesen
    pcsx2 dolphin-emu desmume ppsspp rpcs3 yabause azahar ryubing pkgs."2511".duckstation melonds mgba
    deluge
    parsec-bin moonlight-qt
    element-desktop
    tutanota-desktop

    figlet lolcat

    protontricks
    android-tools scrcpy
  ];
}
