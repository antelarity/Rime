{
  inputs,
  den,
  lib,
  ...
}:
let
  featuresDir = ./features;

  # Every directory under features/ is an aspect. A directory aspect includes
  # its child files and subdirectory aspects, so including a group pulls its
  # whole subtree. Features allow at most two directory levels (file depth 3).
  mkDirAspects =
    path: dir:
    let
      entries = builtins.readDir dir;
      names = builtins.attrNames entries;

      isDir = name: entries.${name} == "directory";
      isNix = name: entries.${name} == "regular" && lib.hasSuffix ".nix" name;

      childPath = name: path ++ [ (if isDir name then name else lib.removeSuffix ".nix" name) ];
      childAspect = name: lib.getAttrFromPath (childPath name) den.aspects;

      dirs = builtins.filter isDir names;
      files = builtins.filter isNix names;
    in
    if builtins.length path > 2 then
      throw "features/: directory depth exceeds 2 under ${toString dir}"
    else
      {
        includes = map childAspect (files ++ dirs);
      }
      // builtins.listToAttrs (
        map (name: {
          inherit name;
          value = mkDirAspects (path ++ [ name ]) (dir + "/${name}");
        }) dirs
      );

  featureAspects = builtins.removeAttrs (mkDirAspects [ ] featuresDir) [ "includes" ];

  mkOption =
    type: default: description:
    lib.mkOption { inherit type default description; };
  mkRequiredOption = type: description: lib.mkOption { inherit type description; };
in
{
  imports = [ inputs.den.flakeModule ];

  den.aspects = featureAspects;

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
              gpu = mkOption (lib.types.enum [
                "nvidia"
                "amd"
                "none"
              ]) "none" "Primary GPU vendor.";

              cpu = mkOption (lib.types.enum [
                "intel"
                "amd"
              ]) "intel" "CPU vendor for microcode and KVM module selection.";

              bluetooth = mkOption lib.types.bool true "Whether the host has Bluetooth hardware.";
              firmware = mkOption lib.types.bool true "Whether to enable redistributable firmware.";

              facter = mkOption (lib.types.nullOr lib.types.path) null "Path to the host nixos-facter report.";

              bootLoader = mkOption (lib.types.enum [
                "limine"
                "systemd-boot"
                "grub"
              ]) "limine" "EFI boot loader to enable.";

              efiCanTouchVariables =
                mkOption lib.types.bool true
                  "Whether the boot loader may update EFI variables.";

              keyboardLayout = mkOption lib.types.str "us" "XKB layouts passed to Nihil.";
              xkbOptions = mkOption lib.types.str "" "XKB options passed to the X server.";

              outputs = mkOption (lib.types.attrsOf (
                lib.types.submodule {
                  options = {
                    width = mkRequiredOption lib.types.int "Output width in pixels.";
                    height = mkRequiredOption lib.types.int "Output height in pixels.";
                    bar = mkOption lib.types.bool true "Whether to show the status bar.";
                    pitch = mkOption lib.types.int 9 "Character cell pitch.";
                    mode = mkOption lib.types.str "preferred" "Output mode.";
                    position = mkOption lib.types.str "auto" "Output position.";
                    scale = mkOption lib.types.number 1 "Output scale factor.";
                    transform = mkOption lib.types.int 0 "Output rotation transform.";
                  };
                }
              )) { } "Nihil display output settings keyed by connector name.";

              primaryOutput = mkOption (lib.types.nullOr lib.types.str) null "Main display connector.";
              wallpaper = mkOption lib.types.str "night" "Nihil wallpaper name.";
              bootSound = mkOption lib.types.bool false "Whether Nihil plays the boot sound.";
              integratedGpu = mkOption lib.types.bool false "Whether Ollama may use an integrated GPU.";

              deck = mkOption (lib.types.submodule {
                options = {
                  enable = mkOption lib.types.bool false "Whether to enable deck support.";
                  interfaces = mkOption (lib.types.listOf lib.types.str) [ ] "Deck network interfaces.";
                  bluetooth = mkOption lib.types.bool false "Whether to enable deck Bluetooth.";
                };
              }) { } "Nihil deck settings.";

              initrdAvailableKernelModules =
                mkOption (lib.types.listOf lib.types.str) [ ]
                  "Kernel modules available in initrd.";

              kernelParams =
                mkOption (lib.types.listOf lib.types.str) [ ]
                  "Additional kernel command-line parameters.";

              ollamaEnvironmentVariables =
                mkOption (lib.types.attrsOf lib.types.str) { }
                  "Host-specific Ollama environment variables.";

              flatpak =
                mkOption lib.types.bool true
                  "Whether Flatpak is enabled. Disabling removes leftover stores.";

              dataMount =
                mkOption (lib.types.nullOr lib.types.str) null
                  "Mount point for a secondary data drive that needs a directory tmpfiles rule.";

              deployment = mkOption (lib.types.submodule {
                options = {
                  targetHost = mkOption (lib.types.nullOr lib.types.str) null "Colmena target host.";

                  targetUser = mkOption lib.types.str "root" "Colmena target user.";
                  allowLocalDeployment =
                    mkOption lib.types.bool false
                      "Whether Colmena may deploy to this host locally.";
                };
              }) { } "Colmena deployment target settings.";
            };
          };
        };

        options.userSpecs = lib.mkOption {
          description = "Typed per-user settings that aspects apply, keyed by username.";
          type = lib.types.attrsOf (
            lib.types.submodule (
              { name, ... }:
              {
                options = {
                  description = mkOption lib.types.str name "User account description.";
                  home = mkOption lib.types.str "/home/${name}" "Home directory of the user.";
                  secretsFile =
                    mkOption (lib.types.nullOr lib.types.path) null
                      "Encrypted sops file holding this user's secrets.";

                  locale = mkOption lib.types.str "en_US.UTF-8" "Locale for the user's session environment.";
                  timeZone = mkOption lib.types.str "UTC" "Time zone for the user and Nihil.";
                  polzaBaseUrl = mkOption lib.types.str "https://polza.ai/api/v1" "Base URL for the Polza API.";

                  nihil = mkOption (lib.types.submodule {
                    options = {
                      settings = mkOption (lib.types.submodule {
                        options = {
                          language = mkOption (lib.types.enum [
                            "es"
                            "en"
                          ]) "en" "Nihil interface language.";

                          locale = mkOption lib.types.str "en_US.UTF-8" "Locale for Nihil dates and the lock screen.";

                          clipboard = mkOption (lib.types.ints.between 0 100) 8 "Clipboard history entries kept by Nihil.";

                          programs = mkOption (lib.types.listOf (
                            lib.types.submodule {
                              options = {
                                name = mkRequiredOption lib.types.str "Program name.";
                                exec = mkRequiredOption lib.types.str "Program command.";
                                keys = mkRequiredOption lib.types.str "Program shortcut.";
                              };
                            }
                          )) [ ] "Nihil program launcher entries.";

                          binds = mkOption (lib.types.attrsOf lib.types.str) { } "Nihil key bindings.";
                        };
                      }) { } "Nihil shell settings.";

                      nilo = mkOption (lib.types.submodule {
                        options = {
                          enable = mkOption lib.types.bool false "Whether Nilo is enabled.";
                          contextLength =
                            mkOption (lib.types.ints.between 2048 262144) 16384
                              "Nilo context window in tokens.";
                        };
                      }) { } "Nilo assistant settings.";
                    };
                  }) { } "Nihil fields for the user.";
                };
              }
            )
          );
          default = { };
        };

        config.system.stateVersion = "26.05";
      };
  };

  # Default every user to Home Manager; a host can override it.
  den.schema.user.classes = lib.mkDefault [ "homeManager" ];
}
