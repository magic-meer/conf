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
    { argv = ["tailscale" "systray" "--theme" "dark"]; }
    { argv = ["awww-daemon"]; }
    # awww img fails if the daemon socket is not ready yet.
    { argv = ["sh" "-c" "until awww query >/dev/null 2>&1; do sleep 0.1; done; awww img --transition-type none ${../assets/linus-torvalds.jpg}"]; }
  ];
}
