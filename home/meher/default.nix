{ config, inputs, pkgs, ... }: {
imports = [
    inputs.nixvim.homeModules.nixvim  # Temporarily disabled due to keymaps format issue
    inputs.agenix.homeManagerModules.default
    inputs.zen-browser.homeModules.beta

    # ./android.nix
    ./kotlin.nix
    ./packages.nix
    ./fish.nix
    ./zed.nix
    ./git.nix
    ./zen-browser
    ./shell.nix
    ./nixvim
    ./niri
    # ./kitty
    ./fuzzel.nix
    # ./gtk.nix
    ./ai-agents
    # inputs.zapfast.homeManagerModules.default
    ./zapfast.nix
    ./swaylock.nix
    ./waybar
    ./swaync
    ./tlauncher
    # ./quickshell  # standalone project now — symlink ~/.config/quickshell/shell is managed manually
    ./stylix.nix
    ./ghostty.nix
    ./foot.nix
    ./starship.nix
    ./btop.nix
      # ./cliamp.nix
  ];

  programs.keepassxc = {
    enable = true;
    package = pkgs.keepassxc;
    settings = {
      Browser = {
        Enabled = true;
        UpdateBinaryPath = false;
      };
    };
  };

  age = {
    identityPaths = [ "${config.home.homeDirectory}/.ssh/id_ed25519" ];
  };

  home = {
    # username = userName;
    username = "meher";
    homeDirectory = "/home/meher";

    # Don't change this after the initial install unless you know why.
    stateVersion = "26.05";

    sessionVariables = {
      TERMINAL = "foot";
      BROWSER = "zen-beta";
      FILE_MANAGER = "superfile";
      DISPLAY = ":0";
      XDG_PICTURES_DIR = "$HOME/Pictures";

      # Qt transparency and theming
      QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
      QT_AUTO_SCREEN_SCALE_FACTOR = "1";
    };

    sessionPath = [ "$HOME/.local/bin" ];
  };

  programs.home-manager.enable = true;
}
