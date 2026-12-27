{
   inputs,
   pkgs,
   ...
}: {
   # Allow unfree packages
   nixpkgs.config.allowUnfree = true;

   # Accept the Android SDK license (required by nixpkgs androidenv; without
   # this every androidenv SDK fails to evaluate)
   nixpkgs.config.android_sdk.accept_license = true;

   # List packages installed in system profile.
   environment.systemPackages = with pkgs; [
     vim
     git
     tree
     bat
     fastfetch
     btop
     chromium
     tmux
     usbutils
     pciutils
     lm_sensors
     file
     psmisc
       nautilus
       inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
       inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.herdr
   ];

   programs.fish.enable = true;
   programs.niri.enable = true;

   services.power-profiles-daemon.enable = true;
}
