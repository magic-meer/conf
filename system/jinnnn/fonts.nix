

{ pkgs, lib, ... }:

let
  # ------------------------------------------------------------
  # Local font package
  #
  # Sources:
  #   sauces/fonts/default/sf-pro-display
  #   sauces/fonts/nerd/NeoSpleenNerdFont-TTF
  #   sauces/fonts/emoji
  #   sauces/fonts/urdu/Noto_Nastaliq_Urdu
  #
  # Only the variable Nastaliq font is installed globally.
  # Static Nastaliq weights remain in the source directory.
  # ------------------------------------------------------------

  localFonts = pkgs.runCommand "local-fonts" {} ''
    mkdir -p $out/share/fonts/truetype/local
    mkdir -p $out/share/fonts/opentype/local

    # SF Pro Display
    cp ${../../sauces/fonts/default/sf-pro-display}/*.otf \
      $out/share/fonts/opentype/local/

    # NeoSpleen Nerd Font
    cp ${../../sauces/fonts/nerd/NeoSpleenNerdFont-TTF}/*.ttf \
      $out/share/fonts/truetype/local/

    # Apple Color Emoji
    cp ${../../sauces/fonts/emoji/AppleColorEmoji-Linux.ttf} \
      $out/share/fonts/truetype/local/

    # Noto Nastaliq Urdu - variable font only
    cp ${../../sauces/fonts/urdu/Noto_Nastaliq_Urdu/NotoNastaliqUrdu-VariableFont_wght.ttf} \
      $out/share/fonts/truetype/local/
  '';

in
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
      localFonts

      # General Unicode coverage and serif/mono fallbacks.
      noto-fonts

      # Required for the Linux TTY.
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
          "SF Pro Display"
          "Noto Nastaliq Urdu"
          "Noto Sans"
        ];

        serif = lib.mkForce[
          "Noto Nastaliq Urdu"
          "Noto Serif"
        ];

        monospace = lib.mkForce [
          "NeoSpleen Nerd Font"
          "JetBrainsMono Nerd Font"
          "Noto Sans Mono"
        ];

        emoji = lib.mkForce [
          "Apple Color Emoji"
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
