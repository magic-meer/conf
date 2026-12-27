{ ... }: {
   programs.nixvim = {
      imports = [
         ./actions-preview.nix
         ./blink-indent.nix
         ./blink-cmp.nix
         ./blink-pairs.nix
         ./blink-ripgrep.nix
         ./ccc.nix
         ./neo-tree.nix
         ./transparent.nix
         ./fugit2.nix
         ./gitsigns.nix
         ./web-devicons.nix
         ./hardtime.nix
         ./intellitab.nix
         ./zen-mode.nix
         ./which-key.nix
         ./twilight.nix
         ./treesitter.nix
         ./telescope.nix
         ./showkeys.nix
         ./rainbow.nix
         ./lualine.nix
         ./neoscroll.nix
         ./notify.nix
         ./nui.nix
         ./noice.nix
         ./snacks.nix
         ./dashboard.nix
         ./luasnip.nix
         ./srcery.nix
         ./python.nix
         ./java.nix
         ./code-runner.nix
      ];
   };
}
