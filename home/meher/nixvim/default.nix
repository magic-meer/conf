{ 
   inputs,
   ...
}: {
   
imports = [
        ./options.nix
        ./keybinds.nix
        ./plugins
        ./lsp
      ];

   programs.nixvim = {
      enable = true;
      defaultEditor = true;
   };
}
