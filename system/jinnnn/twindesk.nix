{ userName, ... }: {
   programs.twindesk = {
      enable = true;
      user = userName;

      openFirewall = true;
      uinput = true;
      enableWifiDirect = true;
      virtualCamera = true;
      
      fullKvm = true;
      fullKvmMode = "system";
   };
}
