{ ... }:
{
  flake.nixosModules.feature-service-nix-ld = {
    lib, config, pkgs, ...
  }: let
    cfg = config.features.services.nix-ld;

    # GStreamer finds plugins through GST_PLUGIN_SYSTEM_PATH_1_0, not through the nix-ld library path
    gst-run = pkgs.writeShellApplication {
      name = "gst-run";
      text = ''
        if [ $# -eq 0 ]; then
          echo "usage: gst-run <program> [args...]" >&2
          exit 1
        fi
        plugins=/run/current-system/sw/share/nix-ld/lib/gstreamer-1.0
        export GST_PLUGIN_SYSTEM_PATH_1_0="$plugins''${GST_PLUGIN_SYSTEM_PATH_1_0:+:$GST_PLUGIN_SYSTEM_PATH_1_0}"
        # own registry, so native apps keep their plugin cache
        export GST_REGISTRY_1_0="''${XDG_CACHE_HOME:-$HOME/.cache}/gstreamer-1.0/gst-run-registry.x86_64.bin"
        exec "$@"
      '';
    };
  in {
    options.features.services.nix-ld = {
      enable = lib.mkEnableOption "nix-ld, to run unpatched binaries (Unity, RPG Maker, Electron, editor-downloaded tools), and gst-run";
    };

    config = lib.mkIf cfg.enable {
      programs.nix-ld.enable = true;

      # gst-run <program>: start an unpatched program with the nix-ld GStreamer plugins
      environment.systemPackages = [ gst-run ];

      # nix-ld already adds zlib, zstd, libstdc++/libgcc (stdenv.cc.cc), curl, openssl, attr, libssh,
      # bzip2, libxml2, acl, libsodium, util-linux, xz and systemd (libudev.so.1); glibc comes with ld.so.
      # Missing library: run the binary, read "cannot open shared object file", add its package here.
      programs.nix-ld.libraries = with pkgs; [
        # graphics: OpenGL, Vulkan, GPU buffers and video decode (Unity, Godot, SDL, GLFW games)
        libGL
        libGLU
        glew
        glfw
        vulkan-loader
        libdrm
        libgbm
        libva
        libvdpau

        # X11 windows, cursor and input (Unity, SDL, GLFW, Chromium)
        libx11
        libxext
        libxrender
        libxrandr
        libxcursor
        libxi
        libxinerama
        libxfixes
        libxscrnsaver
        libxxf86vm
        libxcb
        libxkbcommon

        # native Wayland windows (SDL3, Godot 4, newer Electron)
        wayland
        libdecor

        # audio: ALSA, PulseAudio/PipeWire client, OpenAL (mkxp-z RPG Maker XP/VX ports, LWJGL, indie engines)
        alsa-lib
        libpulseaudio
        openal

        # input devices: libudev.so.0 for older Unity builds, raw USB for controllers and tools
        libudev0-shim
        libusb1

        # SDL 1.2 / 2 / 3 games (Ren'Py and others that do not bundle SDL)
        sdl12-compat
        sdl2-compat
        sdl3

        # font lookup and rendering
        fontconfig
        freetype

        # video playback: libavcodec 58 for older binaries, GStreamer for engines that play video through it
        ffmpeg_4
        gst_all_1.gstreamer
        gst_all_1.gst-plugins-base
        gst_all_1.gst-plugins-good
        gst_all_1.gst-plugins-bad
        gst_all_1.gst-plugins-ugly
        gst_all_1.gst-libav

        # NW.js / Electron / Chromium: RPG Maker MV (NW.js 0.29) and MZ (0.48+), TyranoBuilder, Electron apps
        glib
        gtk3
        gdk-pixbuf
        pango
        cairo
        at-spi2-core
        nss
        nspr
        cups
        dbus
        expat
        libxcomposite
        libxdamage
        libxshmfence
        libnotify

        # .NET apps and tools (globalization)
        icu

        # NXP USB-SIO bridge (MCU programming tools)
        libusbsio
      ];
    };
  };
}
