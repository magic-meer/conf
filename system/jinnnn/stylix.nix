{ pkgs, ... }: {
   stylix = {
      enable = true;
      polarity = "dark";
      image = ../../home/meher/assets/linus-torvalds.jpg;
      base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";
      targets = {
         gtk.enable = true;
         # Disabled: the Stylix Qt target only set QT_QPA_PLATFORMTHEME=gnome
         # (no installed plugin) and QT_STYLE_OVERRIDE=adwaita-dark.
         qt.enable = false;
         nixvim.enable = false;
      };
    };
 }
