{
   inputs,
   pkgs,
   ... 
}: {
   home.packages = [
      pkgs.nh
      # pkgs.openrgb
      # pkgs.snapshot
      # pkgs.iwgtk
      # pkgs.fuzzel
      # pkgs.waybar
      # pkgs.superfile
      # pkgs.swaylock
      pkgs.overskride
      pkgs.zed-editor
      pkgs.mpvpaper
      pkgs.swaynotificationcenter
      pkgs.brightnessctl
      pkgs.power-profiles-daemon
      pkgs.zip
      pkgs.unzip
      pkgs.kdePackages.okular
      pkgs.kdePackages.calligra
      pkgs.steam-run
      pkgs.quickshell
      pkgs.gimp
      pkgs.ripgrep
      pkgs.ghostty
      pkgs.pavucontrol
      pkgs.nixd
      pkgs.starship
      pkgs.qt6Packages.qtdeclarative # qmlls for Zed QML extension
      pkgs.keepassxc
      pkgs.btop
      pkgs.obs-studio
      pkgs.zapfast  
      pkgs.syncthingtray-minimal

      #Developers thigss
      pkgs.python3 pkgs.jdk25 pkgs.kotlin
      pkgs.stdenv.cc.cc.lib # libstdc++.so.6 for numpy in python venvs
      pkgs.direnv
      pkgs.bun # LifeOS install tooling runs on bun (TypeScript)
      pkgs.android-tools
      pkgs.kotlin-language-server
      pkgs.ruff
      pkgs.uv
      # pkgs.androidStudioPackages.dev

      #Audio and Video Players/Provider/Deps
      # pkgs.cliamp pkgs.yt-dlp 
      pkgs.mpv

      #Terminal Apps
      pkgs.peaclock pkgs.cava pkgs.cmatrix pkgs.pipes

#Ai agnets
       # inputs.antigravity-nix.packages.x86_64-linux.google-antigravity-cli
       # pkgs.antigravity-ide-fhs  # fails to download source on slow connection
       pkgs.antigravity-cli
       # pkgs.kiro-fhs
       #        pkgs.deepseek-harness
       pkgs.opencode
       pkgs.obscura

       # Minimal LaTeX: template packages + tables (tools: array/tabularx/longtable, multirow)
       # + code (listings/minted) + latexmk. graphicx/fontenc/indentfirst come from scheme-small.
       # bidi = bidirectional typesetting, required by polyglossia for RTL/Urdu/Arabic.
       # zref = ships zref-abspage.sty, which bidi.sty requires unconditionally.
       # amiri = Arabic typeface with full diacritic support.
       # NOTE: whole application needs parens — bare `f (x)` splits into two list elements in Nix.
       (pkgs.texliveSmall.withPackages (ps: with ps; [
         geometry graphics float fancyhdr setspace hyperref listings xcolor
         titlesec booktabs lm tools multirow minted latexmk cm-super
         bidi zref amiri enumitem
       ]))
    ];
  }
