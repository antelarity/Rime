{ den, ... }:
{
  den.schema.host.imports = [
    ({ lib, ... }: {
      options = {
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
                width = lib.mkOption {
                  type = lib.types.int;
                  description = "Output width in pixels.";
                };

                height = lib.mkOption {
                  type = lib.types.int;
                  description = "Output height in pixels.";
                };

                bar = lib.mkOption {
                  type = lib.types.bool;
                  default = true;
                  description = "Whether to show the status bar.";
                };

                pitch = lib.mkOption {
                  type = lib.types.int;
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
                  type = lib.types.int;
                  default = 0;
                  description = "Output rotation transform.";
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

        asciispace = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Enable the asciispace engine and built-in scenes.";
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
    })
  ];

  den.schema.user.imports = [
    ({ lib, ... }: {
      options.nihil = lib.mkOption {
        type = lib.types.submodule {
          options = {
            settings = lib.mkOption {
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

                  locale = lib.mkOption {
                    type = lib.types.str;
                    default = "en_US.UTF-8";
                    description = "Locale for Nihil dates and the lock screen.";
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
                            type = lib.types.str;
                            description = "Program shortcut.";
                          };
                        };
                      }
                    );
                    default = [ ];
                    description = "Nihil program launcher entries.";
                  };

                  binds = lib.mkOption {
                    type = lib.types.attrsOf lib.types.str;
                    default = { };
                    description = "Nihil key bindings.";
                  };
                };
              };
              default = { };
              description = "Nihil shell settings.";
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
        description = "Nihil fields for the user.";
      };
    })
  ];

  den.aspects.desktop.nihil.options = { };
}
