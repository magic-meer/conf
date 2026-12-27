{
  ...
}: {
  programs.niri.settings.spawn-at-startup = [
    { argv = ["swaync"]; }
    { argv = ["tailscale" "systray" "--theme" "dark"]; }
    { argv = ["awww-daemon"]; }
    # awww img fails if the daemon socket is not ready yet.
    { argv = ["sh" "-c" "until awww query >/dev/null 2>&1; do sleep 0.1; done; awww img --transition-type none ${../assets/linus-torvalds.jpg}"]; }
  ];
}
