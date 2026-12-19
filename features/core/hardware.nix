{ ... }:
{
  den.aspects.core.hardware.nixos =
    { config, lib, ... }:
    let
      spec = config.hostSpec;
    in
    {
      hardware.cpu.intel.updateMicrocode = spec.cpu == "intel";
      hardware.cpu.amd.updateMicrocode = spec.cpu == "amd";
      boot.kernelModules = [ "kvm-${spec.cpu}" ];

      hardware.bluetooth.enable = spec.bluetooth;
      hardware.enableRedistributableFirmware = spec.firmware;

      hardware.facter.reportPath = lib.mkIf (spec.facter != null) spec.facter;

      boot.loader.limine.enable = spec.bootLoader == "limine";
      boot.loader.systemd-boot.enable = spec.bootLoader == "systemd-boot";
      boot.loader.grub.enable = spec.bootLoader == "grub";
      boot.loader.efi.canTouchEfiVariables = spec.efiCanTouchVariables;

      boot.initrd.availableKernelModules = spec.initrdAvailableKernelModules;
      boot.kernelParams = spec.kernelParams;

      services.xserver.xkb.options = lib.mkIf (spec.xkbOptions != "") spec.xkbOptions;
      services.ollama.environmentVariables = spec.ollamaEnvironmentVariables;

      services.flatpak.enable = spec.flatpak;
      systemd.tmpfiles.rules =
        lib.optionals (spec.dataMount != null) [ "d ${spec.dataMount} 0755 root root -" ]
        ++ lib.optionals (!spec.flatpak) [
          "R /var/lib/flatpak"
          "R /var/cache/flatpak"
        ];

      deployment = {
        targetHost = spec.deployment.targetHost;
        targetUser = spec.deployment.targetUser;
        allowLocalDeployment = spec.deployment.allowLocalDeployment;
      };
    };
}
