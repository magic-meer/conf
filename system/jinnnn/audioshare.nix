{ config, lib, pkgs, ... }: let
  # Audio Share: share this PC's audio to an Android phone over the network.
  # Single source of truth for port, bind address, firewall and auto-start.
  audioshare-port = 59001;
  # Bind to 0.0.0.0 (all IPv4 interfaces) instead of a hardcoded LAN IP:
  # - survives DHCP / dynamic LAN IP changes
  # - also covers Tailscale (it's just another interface)
  audioshare-bind = "0.0.0.0";

  audio-share = pkgs.stdenv.mkDerivation {
    pname = "audio-share";
    version = "0.3.4";
    src = pkgs.fetchurl {
      url = "https://github.com/mkckr0/audio-share/releases/download/v0.3.4/audio-share-server-cmd-linux.tar.gz";
      sha256 = "1qdvxzfbri9ijpv78k0mlh6baxm2cahzhxlrb3s8kd30ys092g2r";
    };
    buildInputs = [ pkgs.pipewire ];
    installPhase = ''
      tar xzf $src
      mkdir -p $out/bin
      cp bin/as-cmd $out/bin/as-cmd.real
      cat > $out/bin/as-cmd <<EOF
#!${pkgs.bash}/bin/bash
exec env LD_LIBRARY_PATH="${pkgs.pipewire}/lib" "\$0.real" "\$@"
EOF
      chmod +x $out/bin/as-cmd $out/bin/as-cmd.real
    '';
  };
in {
  options.services.audioshare = {
    enable = lib.mkEnableOption "Audio Share server";
    port = lib.mkOption {
      type = lib.types.port;
      default = audioshare-port;
      description = "Audio Share server port";
    };
    bind = lib.mkOption {
      type = lib.types.str;
      default = audioshare-bind;
      description = "Address the Audio Share server binds to (0.0.0.0 = all interfaces, handles dynamic LAN IP)";
    };
  };

  config = {
    services.audioshare.enable = true;
    services.audioshare.port = audioshare-port;
    services.audioshare.bind = audioshare-bind;

    # Make as-cmd available system-wide (one place — here, not home manager).
    environment.systemPackages = [ audio-share ];

    # Firewall: Audio Share needs both TCP and UDP on its port.
    networking.firewall.allowedTCPPorts = [
      config.services.opencode.port
      config.services.audioshare.port
    ];
    networking.firewall.allowedUDPPorts = [ config.services.audioshare.port ];

    # Auto-start one server instance bound to all interfaces (covers LAN + Tailscale,
    # and survives DHCP changing your LAN IP).
    systemd.services.audioshare = {
      description = "Audio Share server";
      wantedBy = [ "multi-user.target" ];
      after = [ "network-online.target" ];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${audio-share}/bin/as-cmd --bind=${config.services.audioshare.bind}:${toString config.services.audioshare.port}";
        Restart = "on-failure";
        RestartSec = 5;
        User = "meher";
        Group = "users";
      };
    };
  };
}
