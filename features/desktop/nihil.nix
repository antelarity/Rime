{ den, inputs, ... }:
{
  flake-file.inputs = {
    # import nihil module files from the flake input. follow our inputs to avoid duplicate pins.
    nihil = {
      url = "github:antelarity/Nihil-Rime";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
      inputs.stylix.follows = "stylix";
    };
  };

  den.schema.host.imports = [
    ({ lib, ... }: {
      options.nihil = lib.mkOption {
        type = lib.types.submodule {
          options = {
            outputs = lib.mkOption {
              type = lib.types.attrsOf (
                lib.types.submodule {
                  options = {
                    width = lib.mkOption {
                      type = lib.types.ints.positive;
                      description = "Output width in pixels.";
                    };

                    height = lib.mkOption {
                      type = lib.types.ints.positive;
                      description = "Output height in pixels.";
                    };

                    bar = lib.mkOption {
                      type = lib.types.bool;
                      default = true;
                      description = "Whether to show the status bar.";
                    };

                    pitch = lib.mkOption {
                      type = lib.types.ints.positive;
                      default = 9;
                      description = "Character cell pitch.";
                    };

                    mode = lib.mkOption {
                      type = lib.types.str;
                      default = "preferred";
                      description = "Output mode.";
                    };

                    position = lib.mkOption {
                      type = lib.types.str;
                      default = "auto";
                      description = "Output position.";
                    };

                    scale = lib.mkOption {
                      type = lib.types.number;
                      default = 1;
                      description = "Output scale factor.";
                    };

                    transform = lib.mkOption {
                      type = lib.types.ints.between 0 7;
                      default = 0;
                      description = "Output rotation transform.";
                    };
                  };
                }
              );
              default = { };
              description = "Nihil displays keyed by connector name.";
            };

            primaryOutput = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              description = "Main display connector.";
            };

            wallpaperSource = lib.mkOption {
              type = lib.types.enum [
                "asciispace"
                "custom"
              ];
              default = "asciispace";
              description = "Default Nihil wallpaper source.";
            };

            wallpaperMode = lib.mkOption {
              type = lib.types.enum [
                "dots"
                "ascii"
                "image"
              ];
              default = "dots";
              description = "Default Nihil render mode for custom wallpapers.";
            };

            wallpaper = lib.mkOption {
              type = lib.types.str;
              default = "rift";
              description = "Default Nihil asciispace scene.";
            };

            ascii = lib.mkOption {
              type = lib.types.submodule {
                options.enable = lib.mkOption {
                  type = lib.types.bool;
                  default = true;
                  description = "Whether to enable the asciispace engine and built-in scenes.";
                };
              };
              default = { };
              description = "Nihil asciispace settings.";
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
                    description = "Whether to enable deck support.";
                  };

                  port = lib.mkOption {
                    type = lib.types.port;
                    default = 64445;
                    description = "Deck HTTPS port.";
                  };

                  interfaces = lib.mkOption {
                    type = lib.types.listOf lib.types.str;
                    default = [ ];
                    description = "Deck network interfaces.";
                  };

                  bluetooth = lib.mkOption {
                    type = lib.types.bool;
                    default = false;
                    description = "Whether to enable deck Bluetooth.";
                  };
                };
              };
              default = { };
              description = "Nihil deck settings.";
            };
          };
        };
        default = { };
        description = "Nihil host settings.";
      };
    })
  ];

  den.schema.user.imports = [
    ({ lib, ... }: {
      options.nihil = lib.mkOption {
        type = lib.types.submodule {
          options = {
            language = lib.mkOption {
              type = lib.types.enum [
                "es"
                "en"
              ];
              default = "en";
              description = "Nihil interface language.";
            };

            clipboard = lib.mkOption {
              type = lib.types.ints.between 0 100;
              default = 8;
              description = "Clipboard history entries kept by Nihil.";
            };

            programs = lib.mkOption {
              type = lib.types.listOf (
                lib.types.submodule {
                  options = {
                    name = lib.mkOption {
                      type = lib.types.str;
                      description = "Program name.";
                    };

                    exec = lib.mkOption {
                      type = lib.types.str;
                      description = "Program command.";
                    };

                    keys = lib.mkOption {
                      type = lib.types.nullOr lib.types.str;
                      default = null;
                      description = "Program shortcut.";
                    };
                  };
                }
              );
              default = [ ];
              description = "Nihil program launcher entries.";
            };

            binds = lib.mkOption {
              type = lib.types.attrsOf (lib.types.nullOr lib.types.str);
              default = { };
              description = "Nihil key bindings.";
            };

            nilo = lib.mkOption {
              type = lib.types.submodule {
                options = {
                  enable = lib.mkOption {
                    type = lib.types.bool;
                    default = false;
                    description = "Whether Nilo is enabled.";
                  };

                  contextLength = lib.mkOption {
                    type = lib.types.ints.between 2048 262144;
                    default = 32768;
                    description = "Nilo context window in tokens.";
                  };
                };
              };
              default = { };
              description = "Nilo assistant settings.";
            };
          };
        };
        default = { };
        description = "Nihil user settings.";
      };
    })
  ];

  den.aspects.desktop.nihil = {
    includes = [ den.aspects.desktop.stylix ];

    nixos =
      { host, lib, ... }:
      let
        userName = host.primaryUser;
        user = host.users.${userName};
        outputs = host.nihil.outputs;
        outputNames = builtins.attrNames outputs;
        preferred = lib.filter (lib.hasPrefix "eDP") outputNames ++ outputNames;
        primaryOutput =
          if host.nihil.primaryOutput != null then
            host.nihil.primaryOutput
          else if preferred != [ ] then
            lib.head preferred
          else
            "";
        acceleration = {
          nvidia = "cuda";
          amd = "rocm";
          none = "cpu";
        }.${host.gpu};
      in
      {
        imports = [ inputs.nihil.nixosModules.default ];

        nihil = {
          inherit outputs;
          inherit primaryOutput;
          wallpaper = host.nihil.wallpaper;
          wallpaperSource = host.nihil.wallpaperSource;
          wallpaperMode = host.nihil.wallpaperMode;
          ascii.enable = host.nihil.ascii.enable;
          bootSound = host.nihil.bootSound;
          language = user.nihil.language;
          clipboard = user.nihil.clipboard;
          programs = user.nihil.programs;
          binds = user.nihil.binds;
          deck = host.nihil.deck;
          user = {
            name = userName;
            fullName = if user.fullName != "" then user.fullName else userName;
          };
          nilo = {
            enable = user.nihil.nilo.enable;
            contextLength = user.nihil.nilo.contextLength;
            acceleration = acceleration;
            integratedGpu = host.nihil.integratedGpu;
          };
        };
      };

    homeManager = { lib, ... }: {
      imports = [ inputs.nihil.homeModules.default ];

      # nihil enables zen-browser upstream even when it is not used.
      programs.zen-browser = {
        enable = lib.mkForce false;
        setAsDefaultBrowser = lib.mkForce false;
        profiles = lib.mkForce { };
      };
      stylix.targets.zen-browser.enable = lib.mkForce false;
    };
  };
}
