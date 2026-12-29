{ den, ... }:
{
  den.schema.host.imports = [
    ({ lib, ... }: {
      options = {
        cpu = lib.mkOption {
          type = lib.types.enum [
            "intel"
            "amd"
          ];
          default = "intel";
          description = "CPU vendor for microcode and KVM module selection.";
        };

        bluetooth = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Whether the host has Bluetooth hardware.";
        };

        keyboardLayout = lib.mkOption {
          type = lib.types.str;
          default = "us";
          description = "XKB layouts for the X server and desktop sessions.";
        };

        xkbOptions = lib.mkOption {
          type = lib.types.str;
          default = "";
          description = "XKB options for the X server.";
        };

        firmware = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Whether to enable redistributable firmware.";
        };

        facter = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          default = null;
          description = "Path to the host nixos-facter report.";
        };

        bootLoader = lib.mkOption {
          type = lib.types.enum [
            "limine"
            "systemd-boot"
            "grub"
          ];
          default = "limine";
          description = "EFI boot loader to enable.";
        };

        efiCanTouchVariables = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Whether the boot loader may update EFI variables.";
        };

        initrdAvailableKernelModules = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = "Kernel modules available in initrd.";
        };

        kernelParams = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = "Additional kernel command-line parameters.";
        };

        ollamaEnvironmentVariables = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          default = { };
          description = "Host-specific Ollama environment variables.";
        };

        flatpak = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Whether Flatpak is enabled. Disabling removes leftover stores.";
        };

        dataMount = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Mount point for a secondary data drive that needs a directory tmpfiles rule.";
        };

        deployment = lib.mkOption {
          type = lib.types.submodule {
            options = {
              targetHost = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Colmena target host.";
              };

              targetUser = lib.mkOption {
                type = lib.types.str;
                default = "root";
                description = "Colmena target user.";
              };

              allowLocalDeployment = lib.mkOption {
                type = lib.types.bool;
                default = false;
                description = "Whether Colmena may deploy to this host locally.";
              };
            };
          };
          default = { };
          description = "Colmena deployment target settings.";
        };
      };
    })
  ];

  den.aspects.core.hardware.nixos =
    { host, lib, pkgs, ... }:
    {
      boot.kernelPackages = pkgs.linuxPackages_xanmod;

      hardware.cpu.intel.updateMicrocode = host.cpu == "intel";
      hardware.cpu.amd.updateMicrocode = host.cpu == "amd";
      boot.kernelModules = [ "kvm-${host.cpu}" ];

      hardware.bluetooth.enable = host.bluetooth;
      hardware.enableRedistributableFirmware = host.firmware;

      hardware.facter.reportPath = lib.mkIf (host.facter != null) host.facter;

      boot.loader.limine.enable = host.bootLoader == "limine";
      boot.loader.systemd-boot.enable = host.bootLoader == "systemd-boot";
      boot.loader.grub.enable = host.bootLoader == "grub";
      boot.loader.efi.canTouchEfiVariables = host.efiCanTouchVariables;

      boot.initrd.availableKernelModules = host.initrdAvailableKernelModules;
      boot.kernelParams = host.kernelParams;

      services.xserver.xkb.layout = host.keyboardLayout;
      services.xserver.xkb.options = lib.mkIf (host.xkbOptions != "") host.xkbOptions;
      services.ollama.environmentVariables = host.ollamaEnvironmentVariables;

      services.flatpak.enable = host.flatpak;
      systemd.tmpfiles.rules =
        lib.optionals (host.dataMount != null) [ "d ${host.dataMount} 0755 root root -" ]
        ++ lib.optionals (!host.flatpak) [
          "R /var/lib/flatpak"
          "R /var/cache/flatpak"
        ];

      deployment = {
        targetHost = host.deployment.targetHost;
        targetUser = host.deployment.targetUser;
        allowLocalDeployment = host.deployment.allowLocalDeployment;
      };
    };
}
