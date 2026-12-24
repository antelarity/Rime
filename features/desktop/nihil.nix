{ den, inputs, ... }:
let
  pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;

  # Nihil hardcodes its fonts in read-only design tokens.
  # Patch the text font tokens to Nordwand Mono but keep Doto for pixel clocks
  # and JetBrains Mono Nerd Font for Material Design icons.
  nihilSrc = pkgs.runCommand "nihil-patched" { } ''
    cp -r ${inputs.nihil} $out
    chmod -R u+w $out
    substituteInPlace $out/theme/nihil.nix \
      --replace-fail 'sans  = "Space Grotesk";' 'sans  = "Nordwand Mono";' \
      --replace-fail 'mono  = "Space Mono";' 'mono  = "Nordwand Mono";' \
      --replace-fail 'code  = "JetBrainsMono Nerd Font";' 'code  = "Nerdwand Mono";'
    # Nixpkgs unstable renamed programs.regreet to services.displayManager.regreet.
    substituteInPlace $out/modules/regreet.nix \
      --replace-fail 'programs.regreet =' 'services.displayManager.regreet ='
    substituteInPlace $out/modules/greeter.nix \
      --replace-fail 'config.programs.regreet.package' 'config.services.displayManager.regreet.package'
  '';
in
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
                    default = 16384;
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

  den.aspects.desktop.nihil = {
    includes = [
      den.aspects.desktop.nihil-overrides
      den.aspects.desktop.stylix
    ];

    nixos =
      { config, host, lib, ... }:
      let
        userName = host.primaryUser;
        user = host.users.${userName};
      in
      {
        # Nihil's home modules read flake inputs.
        home-manager.extraSpecialArgs = { inherit inputs; };

        imports = [
          "${nihilSrc}/modules/nihil.nix"
          "${nihilSrc}/modules/binds.nix"
          "${nihilSrc}/modules/deck.nix"
          "${nihilSrc}/modules/boot-sound.nix"
          "${nihilSrc}/modules/nix.nix"
          "${nihilSrc}/modules/users.nix"
          "${nihilSrc}/modules/packages.nix"
          "${nihilSrc}/modules/hyprland.nix"
          "${nihilSrc}/modules/nihil-cli.nix"
          "${nihilSrc}/modules/stylix.nix"
          "${nihilSrc}/modules/regreet.nix"
          "${nihilSrc}/modules/greeter.nix"
        ];

        # Feature defaults merge host facts and the primary user's settings.
        nihil.settings = lib.mkMerge [
          {
            version = 1;
            host.name = config.networking.hostName;
            keyboard.layout = host.keyboardLayout;
            outputs = host.outputs;
            wallpaper = host.wallpaper;
            bootSound = host.bootSound;
            user = {
              name = userName;
              fullName = if user.fullName != "" then user.fullName else userName;
            };
            language = user.nihil.settings.language;
            locale = user.nihil.settings.locale;
            timeZone = user.timeZone;
            clipboard = user.nihil.settings.clipboard;
            programs = user.nihil.settings.programs;
            binds = user.nihil.settings.binds;
            nilo = {
              acceleration =
                {
                  nvidia = "cuda";
                  amd = "rocm";
                  none = "cpu";
                }
                .${host.gpu};
              integratedGpu = host.integratedGpu;
            };
            deck = host.deck;
          }
          (lib.optionalAttrs (host.primaryOutput != null) {
            primaryOutput = host.primaryOutput;
          })
        ];

        nihil.nilo = {
          enable = user.nihil.nilo.enable;
          contextLength = user.nihil.nilo.contextLength;
        };
      };

    homeManager =
      {
        lib,
        osConfig,
        ...
      }:
      {
        # Stylix auto-imports its Home Manager module for each user.
        # Importing inputs.stylix.homeModules.stylix here would define read-only options twice.
        imports = [
          "${nihilSrc}/home/shell.nix"
          "${nihilSrc}/home/wallpaper.nix"
          "${nihilSrc}/home/scripts.nix"
          "${nihilSrc}/home/hyprland.nix"
          "${nihilSrc}/home/hyprlock.nix"
          "${nihilSrc}/home/hypridle.nix"
          "${nihilSrc}/home/clipboard.nix"
          "${nihilSrc}/home/fastfetch.nix"
          "${nihilSrc}/home/zen.nix"
          "${nihilSrc}/home/gtk.nix"
        ];

        # Stylix sets only x-western Zen font prefs. Mirror the Stylix fonts for Cyrillic pages.
        programs.zen-browser.profiles.default.settings = {
          "font.name.monospace.x-cyrillic" = osConfig.stylix.fonts.monospace.name;
          "font.name.sans-serif.x-cyrillic" = osConfig.stylix.fonts.sansSerif.name;
          "font.name.serif.x-cyrillic" = osConfig.stylix.fonts.serif.name;
        };

        wayland.windowManager.hyprland.settings.config.input.kb_options =
          osConfig.services.xserver.xkb.options;

        # Nihil binds mouse drags with drag = true, which fires only on release.
        # Hyprland requires mouse = true for mouse binds.
        wayland.windowManager.hyprland.extraConfig = ''
          hl.unbind("SUPER + mouse:272")
          hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
          hl.unbind("mouse:274")
          hl.bind("mouse:274", hl.dsp.window.drag(), { mouse = true })
        '';
      };
  };
}
