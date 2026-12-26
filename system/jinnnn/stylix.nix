{ pkgs, lib, ... }: {
   stylix = {
      enable = true;
      polarity = "dark";
      # Palette is derived from the video wallpaper (a frame of
      # ~/wallpapers/dynamic/crimson-blind-faith.1920x1080.mp4) so the theme
      # matches what is on screen.
      image = ../../home/meher/assets/crimson-blind-faith.png;
      targets = {
         gtk.enable = true;
         # Off: the QML shell paints everything from its own Settings.qml
         # palette, and this only injected QT_QPA_PLATFORMTHEME=gnome +
         # QT_STYLE_OVERRIDE=adwaita-dark into every Qt process.
         qt.enable = false;
         nixvim.enable = false;
      };
# fonts = {
#            monospace = {
#               package = pkgs.spleen;
#               name = "Spleen 16x32";
#            };
#         };
    };
 }
