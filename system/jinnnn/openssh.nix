{
   ...
}: {
   services.openssh = {
      enable = true;

      settings = {
         PasswordAuthentication = false;
         MaxAuthTries = 2;
      };
   };
}
