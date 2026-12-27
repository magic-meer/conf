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
    ];
    shell = pkgs.fish; ##reserarch if this sets fish as login shell, setting fish as login shell is dangerous!!
    linger = true;
  };
}
