{ config, lib, pkgs, ... }: let
   opencode-port = 4096;
 in {
   imports = [
    ./boot.nix
    ./docker.nix
    ./fonts.nix
    ./hardware_configuration.nix
    ./kanata.nix
    ./keyboard-rgb.nix
    ./locale.nix
    ./networking.nix
    ./packages.nix
    ./users.nix
    ./virtualisation.nix
    # ./windscribe.nix
    ./openssh.nix
    ./syncthing.nix
    ./stylix.nix
      ./twindesk.nix
    # ./audioshare.nix
  ];

  options.services.opencode.port = lib.mkOption {
    type = lib.types.port;
    default = opencode-port;
    description = "OpenCode web server port";
  };

  config = {
    services.opencode.port = opencode-port;

    services.upower.enable = true;

    system.stateVersion = "26.05"; ## leave this alone

    services.gvfs.enable = true;

    #secrets
    age = {
      identityPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
      secrets = {
        meher-default-pass.file = ../../secrets/meher-default-pass.age;
        syncthing-pass = {
          file = ../../secrets/syncthing-pass.age;
          owner = "meher";
          group = "users";
          mode = "0400";
        };
        github-mcp-token = {
          file = ../../secrets/github-mcp-token.age;
          owner = "meher";
          group = "users";
          mode = "0400";
        };
        kaggle-mcp-token = {
          file = ../../secrets/kaggle-mcp-token.age;
          owner = "meher";
          group = "users";
          mode = "0400";
        };
        nix-access-tokens = {
          file = ../../secrets/nix-access-tokens.age;
          owner = "root";
          group = "users";
          mode = "0440";
        };
      };
    };

    # KVM for Android Emulator acceleration
    boot.kernelModules = [ "kvm-amd" ];

    #Enabling flakes and nix command
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Include agenix-managed GitHub token for both root (daemon) and user Nix commands
    nix.extraOptions = ''
      !include ${config.age.secrets.nix-access-tokens.path}
    '';

    # Auto-cleanup old generations after 15 days
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 15d";
    };

    # Allow generic dynamically linked binaries (Android SDK tools, Gradle/AGP
    # aapt2, the Kotlin Toolchain's JetBrains Runtime, ...) to run outside the
    # store (stub-ld). The X11/graphics/font libs are what a downloaded JBR's
    # AWT + Skia need on NixOS.
    programs.nix-ld.enable = true;
    programs.nix-ld.libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      libX11
      libXext
      libXrender
      libXtst
      libXi
      libXcursor
      libXinerama
      libXrandr
      freetype
      fontconfig
      glib
      libGL
      ncurses
    ];
  };
}
