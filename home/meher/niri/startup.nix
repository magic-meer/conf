{
  ...
}: {
  programs.niri.settings.spawn-at-startup = [
    # Qt theming is pinned off for the shell: no platform theme (which would
    # hand the window's look to GTK/adwaita/gnome) and Fusion as the base
    # style, which is compiled into qtbase so there is no plugin to load.
    # The shell's own colours come from Settings.qml.
    # quickshell removed from auto-start — run it standalone to avoid conflicts
    { argv = ["swaync"]; }
    { argv = ["mpvpaper" "-o" "no-audio loop hwdec=auto" "ALL" "/home/meher/wallpapers/dynamic/crimson-blind-faith.1920x1080.mp4"]; }
  ];
}
