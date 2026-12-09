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
    enable = true;
    xdgOpenUsePortal = true;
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

  services.udev.extraRules = ''
    # Wii U GameCube Adapter
    # Nintendo Wii U GameCube Adapter
    # KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="057e", ATTRS{idProduct}=="0337", MODE="0666", GROUP="users"
    SUBSYSTEM=="usb", ATTR{idVendor}=="057e", ATTR{idProduct}=="0337", MODE="0666", ENV{ID_SEAT}="ignore", ENV{UDEV_DISABLE_SEAT_RULES}="1", ENV{UDISKS_IGNORE}="1"
  '';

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

    lutris mangohud steam-devices-udev-rules
    mesen
    pcsx2 dolphin-emu desmume ppsspp rpcs3 yabause azahar ryubing pkgs."2511".duckstation melonds mgba
    deluge
    zerotierone parsec-bin moonlight-qt
    element-desktop
    tutanota-desktop

    figlet lolcat

    protontricks
    android-tools scrcpy
  ];
}
