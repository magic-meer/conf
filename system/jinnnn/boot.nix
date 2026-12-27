{ lib, ... }: {
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Load amdgpu in the initrd so it is available from the start; otherwise the
  # late amdgpu takeover resets the console font.
  boot.initrd.availableKernelModules = lib.mkAfter [ "amdgpu" ];
}
