{ pkgs, ... }: {
   programs.ghostty = {
      enable = true;
      package = pkgs.ghostty;

      enableFishIntegration = true;

   settings = {
      font-family = [ "Spleen 16x32" "Noto Sans Mono" ];
      background-opacity = 0;
         scrollbar = "never";
         window-decoration = "none";
         window-padding-x = 10;
         window-padding-y = 5;
         confirm-close-surface = false;
   };
   };
}
