

{ pkgs, lib, ... }:

{
  # ------------------------------------------------------------
  # Linux virtual console (TTY)
  # ------------------------------------------------------------

  console = {
    font = "spleen-16x32";
    packages = [ pkgs.spleen ];
  };

  # Re-apply Spleen after DRM GPU driver takeover.
  systemd.services.console-font = {
    description = "Re-apply console font after DRM takeover";

    wantedBy = [ "multi-user.target" ];
    after = [ "dev-dri-card1.device" ];

    path = [ pkgs.kbd ];

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      StandardInput = "null";

      ExecStart = pkgs.writeShellScript "reapply-console-font" ''
        for tty in /dev/tty{1..12}; do
          [ -e "$tty" ] && setfont spleen-16x32 -C "$tty"
        done
      '';
    };
  };

  # ------------------------------------------------------------
  # System fonts
  # ------------------------------------------------------------

  fonts = {
    enableDefaultPackages = false;

    packages = with pkgs; [
      # General Unicode coverage and Nastaliq Urdu.
      noto-fonts
      noto-fonts-color-emoji

      # Required for the Linux TTY and the terminal monospace font.
      spleen
    ];

    # ----------------------------------------------------------
    # Fontconfig
    # ----------------------------------------------------------

    fontconfig = {
      enable = true;

      # Generic font families used by graphical applications.
      defaultFonts = {
        sansSerif = lib.mkForce [
          "Noto Sans"
          "Noto Nastaliq Urdu"
        ];

        serif = lib.mkForce [
          "Noto Serif"
          "Noto Nastaliq Urdu"
        ];

        monospace = lib.mkForce [
          "Spleen 16x32"
          "Noto Sans Mono"
        ];

        emoji = lib.mkForce [
          "Noto Color Emoji"
        ];
      };

      # --------------------------------------------------------
      # Language-specific fallback
      #
      # Prefer Noto Nastaliq Urdu for Urdu and Arabic text,
      # including when applications request generic font families.
      # --------------------------------------------------------

      localConf = ''
        <?xml version="1.0"?>
        <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">

        <fontconfig>
          <!-- Urdu: sans-serif -->
          <match target="pattern">
            <test name="lang" compare="contains">
              <string>ur</string>
            </test>

            <test qual="any" name="family" compare="contains">
              <string>sans-serif</string>
            </test>

            <edit name="family" mode="prepend" binding="strong">
              <string>Noto Nastaliq Urdu</string>
            </edit>
          </match>

          <!-- Urdu: serif -->
          <match target="pattern">
            <test name="lang" compare="contains">
              <string>ur</string>
            </test>

            <test qual="any" name="family" compare="contains">
              <string>serif</string>
            </test>

            <edit name="family" mode="prepend" binding="strong">
              <string>Noto Nastaliq Urdu</string>
            </edit>
          </match>

          <!-- Urdu: monospace -->
          <match target="pattern">
            <test name="lang" compare="contains">
              <string>ur</string>
            </test>

            <test qual="any" name="family" compare="contains">
              <string>monospace</string>
            </test>

            <edit name="family" mode="prepend" binding="strong">
              <string>Noto Nastaliq Urdu</string>
            </edit>
          </match>

          <!-- Arabic: sans-serif -->
          <match target="pattern">
            <test name="lang" compare="contains">
              <string>ar</string>
            </test>

            <test qual="any" name="family" compare="contains">
              <string>sans-serif</string>
            </test>

            <edit name="family" mode="prepend" binding="strong">
              <string>Noto Nastaliq Urdu</string>
            </edit>
          </match>

          <!-- Arabic: serif -->
          <match target="pattern">
            <test name="lang" compare="contains">
              <string>ar</string>
            </test>

            <test qual="any" name="family" compare="contains">
              <string>serif</string>
            </test>

            <edit name="family" mode="prepend" binding="strong">
              <string>Noto Nastaliq Urdu</string>
            </edit>
          </match>

          <!-- Arabic: monospace -->
          <match target="pattern">
            <test name="lang" compare="contains">
              <string>ar</string>
            </test>

            <test qual="any" name="family" compare="contains">
              <string>monospace</string>
            </test>

            <edit name="family" mode="prepend" binding="strong">
              <string>Noto Nastaliq Urdu</string>
            </edit>
          </match>
        </fontconfig>
      '';
    };
  };
}
