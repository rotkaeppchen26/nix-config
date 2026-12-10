{ ... }:
{
  flake.nixosModules.feature-emulators = {
    lib, config, pkgs, ...
  }: let
    cfg = config.features.apps.gaming.emulators;

    # device -> emulator (attribute path in pkgs); where emulators overlap, the better one is default
    defaults = {
      nes = "mesen";
      snes = "mesen";
      pce = "mesen";
      sms = "mesen";
      gamegear = "mesen";
      wonderswan = "mesen";
      gb = "mgba";
      gbc = "mgba";
      gba = "mgba";
      nds = "melonds";
      "3ds" = "azahar";
      gamecube = "dolphin-emu";
      wii = "dolphin-emu";
      switch = "ryubing";
      ps1 = "2511.duckstation";
      ps2 = "pcsx2";
      ps3 = "rpcs3";
      psp = "ppsspp";
      saturn = "yabause";
    };

    emulator = device:
      cfg.overrides.${device} or (lib.getAttrFromPath (lib.splitString "." defaults.${device}) pkgs);
    usesDolphin = lib.any (d: lib.elem d cfg.devices) [ "gamecube" "wii" ];
  in {
    options.features.apps.gaming.emulators = {
      devices = lib.mkOption {
        type = lib.types.listOf (lib.types.enum (lib.attrNames defaults));
        default = [];
        example = [ "snes" "gba" "nds" "gamecube" "ps2" ];
        description = ''
          Devices to emulate; each installs its emulator:
          ${lib.concatStringsSep ", " (lib.mapAttrsToList (d: e: "${d} = ${e}") defaults)}.
        '';
      };
      overrides = lib.mkOption {
        type = lib.types.attrsOf lib.types.package;
        default = {};
        example = lib.literalExpression "{ nds = pkgs.desmume; }";
        description = "Emulator package per device, instead of the default.";
      };
    };

    config = lib.mkIf (config.features.apps.gaming.enable && cfg.devices != []) {
      environment.systemPackages = lib.unique (map emulator cfg.devices);

      # GameCube adapter and Wiimote / DolphinBar access
      services.udev.packages = lib.optional usesDolphin (emulator (if lib.elem "gamecube" cfg.devices then "gamecube" else "wii"));
    };
  };
}
