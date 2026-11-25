# Machine hardware (nixos-generate-config); manual overrides go in default.nix.
{
  config,
  lib,
  modulesPath,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ahci"
    "usbhid"
    "usb_storage"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/f1dd9d1d-2fba-49b8-a91a-4aa68bee6a64";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/4469-5942";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [
    { device = "/dev/disk/by-uuid/65fc8fb7-d8ea-4ad5-840e-e590a8f0a64f"; }
  ];

  # Secondary drive; never format it.
  fileSystems."/mnt/data" = {
    device = "/dev/disk/by-uuid/066b2e5b-dc66-40a1-b45f-c319335b7d87";
    fsType = "ext4";
    options = [
      "nofail"
      "users"
    ];
  };
  systemd.tmpfiles.rules = [
    "d /mnt/data 0755 root root -"
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
