{ config, pkgs, lib, ... }:

let
  c = config.lib.stylix.colors;
  blurEnabled = (config.zapfast.blur.enable or true);

  # Solid Stylix colours — fallback when blur is off.
  solid = {
    window = "#${c.base00}";
    panel = "#${c.base01}";
    surface = "#${c.base02}";
    surface_hover = "#${c.base03}";
    surface_active = "#${c.base04}";
    outline = "#${c.base03}";
    text = "#${c.base05}";
    secondary = "#${c.base04}";
    dim = "#${c.base03}";
    accent = "#${c.base0D}";
    accent_hover = "#${c.base0D}";
    on_accent = "#${c.base00}";
    danger = "#${c.base08}";
    warning = "#${c.base0A}";
    overlay = "#${c.base01}";
    shadow = "#00000000";
    bubble_in = "#${c.base02}";
    bubble_out = "#${c.base0D}";
    link = "#${c.base0D}";
    read = "#${c.base0D}";
  };

  # Transparent/elevated colours — niri's background blur shows through.
  # window is fully transparent; panels/surfaces are semi-transparent so they
  # read as elevated but still blurred behind. chat is unset so it follows
  # window per ZapFast's theme rules and matches it exactly.
  blurred = {
    window = "#00000000";
    panel = "#1a1a1aCC";
    surface = "#2a2a2aAA";
    surface_hover = "#3a3a3a99";
    surface_active = "#4a4a4a88";
    outline = "#ffffff33";
    text = "#${c.base05}";
    secondary = "#${c.base04}CC";
    dim = "#${c.base03}99";
    accent = "#${c.base0D}CC";
    accent_hover = "#${c.base0D}AA";
    on_accent = "#${c.base00}";
    danger = "#${c.base08}CC";
    warning = "#${c.base0A}CC";
    overlay = "#1a1a1aDD";
    shadow = "#00000044";
    bubble_in = "#${c.base02}CC";
    bubble_out = "#${c.base0D}BB";
    link = "#${c.base0D}CC";
    read = "#${c.base0D}BB";
  };

  theme = if blurEnabled then blurred else solid;

  themeText = ''
    {
      "base": "dark",
      "colors": {
        "window": "${theme.window}",
        "panel": "${theme.panel}",
        "surface": "${theme.surface}",
        "surface_hover": "${theme.surface_hover}",
        "surface_active": "${theme.surface_active}",
        "outline": "${theme.outline}",
        "text": "${theme.text}",
        "secondary": "${theme.secondary}",
        "dim": "${theme.dim}",
        "accent": "${theme.accent}",
        "accent_hover": "${theme.accent_hover}",
        "on_accent": "${theme.on_accent}",
        "danger": "${theme.danger}",
        "warning": "${theme.warning}",
        "overlay": "${theme.overlay}",
        "shadow": "${theme.shadow}",
        "bubble_in": "${theme.bubble_in}",
        "bubble_out": "${theme.bubble_out}",
        "link": "${theme.link}",
        "read": "${theme.read}"
      }
    }
    '';
in
{
  options.zapfast.blur.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      Generate a transparent ZapFast theme so niri's background blur shows through.
      Cards/buttons stay semi-transparent so they read as elevated.
      Set to false to fall back to plain solid Stylix colours.
    '';
  };

  config = {
    home.file.".config/zapfast/themes/stylix.json" = {
      text = themeText;
    };
  };
}
