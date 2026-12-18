{
  inputs,
  den,
  lib,
  ...
}:
{
  imports = [ inputs.den.flakeModule ];

  # Acknowledge Den's scoped user content. Hosts accept user nixos content through den.batteries.user-aspects.
  den.migrations.user-host-content.acknowledged = true;

  den.default = {
    includes = [ den.batteries.hostname ];

    nixos =
      { lib, ... }:
      {
        options.hostSpec = lib.mkOption {
          description = "Typed machine facts that aspects use to select host configuration.";
          type = lib.types.submodule {
            options = {
              gpu = lib.mkOption {
                type = lib.types.enum [
                  "nvidia"
                  "amd"
                  "none"
                ];
                default = "none";
                description = "Primary GPU vendor.";
              };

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

              keyboardLayout = lib.mkOption {
                type = lib.types.str;
                default = "us";
                description = "XKB layouts passed to Nihil.";
              };

              xkbOptions = lib.mkOption {
                type = lib.types.str;
                default = "";
                description = "XKB options passed to the X server.";
              };

              outputs = lib.mkOption {
                type = lib.types.attrsOf (
                  lib.types.submodule {
                    options = {
                      width = lib.mkOption { type = lib.types.int; };
                      height = lib.mkOption { type = lib.types.int; };
                      bar = lib.mkOption {
                        type = lib.types.bool;
                        default = true;
                      };
                      pitch = lib.mkOption {
                        type = lib.types.int;
                        default = 9;
                      };
                      mode = lib.mkOption {
                        type = lib.types.str;
                        default = "preferred";
                      };
                      position = lib.mkOption {
                        type = lib.types.str;
                        default = "auto";
                      };
                      scale = lib.mkOption {
                        type = lib.types.number;
                        default = 1;
                      };
                      transform = lib.mkOption {
                        type = lib.types.int;
                        default = 0;
                      };
                    };
                  }
                );
                default = { };
                description = "Nihil display output settings keyed by connector name.";
              };

              primaryOutput = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Main display connector.";
              };

              wallpaper = lib.mkOption {
                type = lib.types.str;
                default = "night";
                description = "Nihil wallpaper name.";
              };

              bootSound = lib.mkOption {
                type = lib.types.bool;
                default = false;
                description = "Whether Nihil plays the boot sound.";
              };

              integratedGpu = lib.mkOption {
                type = lib.types.bool;
                default = false;
                description = "Whether Ollama may use an integrated GPU.";
              };

              deck = lib.mkOption {
                type = lib.types.submodule {
                  options = {
                    enable = lib.mkOption {
                      type = lib.types.bool;
                      default = false;
                    };
                    interfaces = lib.mkOption {
                      type = lib.types.listOf lib.types.str;
                      default = [ ];
                    };
                    bluetooth = lib.mkOption {
                      type = lib.types.bool;
                      default = false;
                    };
                  };
                };
                default = { };
                description = "Nihil deck settings.";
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
                    };
                    targetUser = lib.mkOption {
                      type = lib.types.str;
                      default = "root";
                    };
                    allowLocalDeployment = lib.mkOption {
                      type = lib.types.bool;
                      default = false;
                    };
                  };
                };
                default = { };
                description = "Colmena deployment target settings.";
              };
            };
          };
        };

        config.system.stateVersion = "26.05";
      };
  };

  # Default every user to Home Manager; a host can override it.
  den.schema.user.classes = lib.mkDefault [ "homeManager" ];
}
