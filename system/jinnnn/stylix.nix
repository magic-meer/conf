{ pkgs, ... }: {
   stylix = {
      enable = true;
      polarity = "dark";
      image = ../../home/meher/assets/linus-torvalds.jpg;
      base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";
      targets = {
         gtk.enable = true;
         # Off: the QML shell paints everything from its own Settings.qml
         # palette, and this only injected QT_QPA_PLATFORMTHEME=gnome +
         # QT_STYLE_OVERRIDE=adwaita-dark into every Qt process.
         qt.enable = false;
         nixvim.enable = false;
      };
    };
 }
