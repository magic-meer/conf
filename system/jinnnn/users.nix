{
  pkgs,
   config,
  userName,
  ...
}: {
  users.users.${userName} = {
    isNormalUser = true;
      hashedPasswordFile = config.age.secrets.meher-default-pass.path;
    description = "Meher Ali";
    extraGroups = [
      "wheel"
      "kvm"
      "libvirtd"
      "networkmanager"
      "docker"
    ];
    shell = pkgs.fish; ##reserarch if this sets fish as login shell, setting fish as login shell is dangerous!!
    # subUidRanges = [
    #   {
    #     startUid = 100000;
    #     count = 65536;
    #   }
    # ];
    # subGidRanges = [
    #   {
    #     startGid = 100000;
    #     count = 65536;
    #   }
    # ];
    linger = true;
  };
}
