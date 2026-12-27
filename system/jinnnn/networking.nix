{systemName, ...}: {
  networking.hostName = systemName;

  networking.networkmanager.enable = true;

  services.tailscale = {
    enable = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
  };
}
