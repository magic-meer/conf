{
   config,
   ...
}: {
   services.syncthing = {
      enable = true;
      openDefaultPorts = true;
      user = "meher";
      group = "users";
      dataDir = "/home/meher/.local/share/syncthing";
      guiPasswordFile = config.age.secrets.syncthing-pass.path;
   settings = {
      gui.user = "meher";
   devices = {
      "balail" = { id = "LIZW3OF-4M55GVF-NUVOQYR-5PDBWAJ-FABKLVS-SNYUQH7-QENZ53C-N6X6KAZ"; };
      "hackie" = { id = "OFG2CMR-4UYZCED-BCN54TX-LRANQPV-EDBXJPS-ASJOX3R-6LVJGVQ-NISWKAT"; };
      };
   folders = {
   "things" = {
      path = "/home/meher/things";
      devices = [ "balail" "hackie" ];
      };
   "documents" = {
      path = "/home/meher/documents";
      devices = [ "balail" "hackie" ];
   };
   };
   };
   };
}
