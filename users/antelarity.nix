{
  config,
  lib,
  den,
  ...
}:
let
  identity = config.identity;
in
{
  # State identity once; every other module derives from it.
  options.identity = lib.mkOption {
    type = lib.types.submodule {
      options = {
        name = lib.mkOption { type = lib.types.str; };
        home = lib.mkOption { type = lib.types.str; };
      };
    };
    default = {
      name = "antelarity";
      home = "/home/antelarity";
    };
  };

  # The aspect name matches the user entry in hosts/rime/default.nix.
  config.den.aspects.antelarity = {
    includes = [
      den.batteries.define-user
      den.batteries.primary-user
      (den.batteries.user-shell "zsh")
      # Project the host's homeManager aspects to this user.
      den.batteries.host-aspects
    ];

    user.description = identity.name;
    user.extraGroups = [ "seat" ];

    nixos =
      { lib, ... }:
      {
        environment.sessionVariables.POLZA_BASE_URL = "https://polza.ai/api/v1";

        i18n.extraLocaleSettings = {
          LC_ADDRESS = "ru_RU.UTF-8";
          LC_IDENTIFICATION = "ru_RU.UTF-8";
          LC_MEASUREMENT = "ru_RU.UTF-8";
          LC_MONETARY = "ru_RU.UTF-8";
          LC_NAME = "ru_RU.UTF-8";
          LC_NUMERIC = "ru_RU.UTF-8";
          LC_PAPER = "ru_RU.UTF-8";
          LC_TELEPHONE = "ru_RU.UTF-8";
          LC_TIME = "ru_RU.UTF-8";
        };

        # Nihil's users module sets description from fullName. Override it to keep one value.
        users.users.${identity.name}.description = lib.mkForce identity.name;

        # User-specific Nihil settings. Feature defaults live in features/desktop/nihil.nix and host settings in hosts/rime/default.nix.
        nihil.settings = lib.mkMerge [
          {
            user = {
              name = identity.name;
              fullName = identity.name;
            };
            language = "en";
            locale = "en_US.UTF-8";
            timeZone = "Europe/Moscow";
            clipboard = 8;

            # Nihil defaults Terminal to SUPER + Super_L, which fires on SUPER press. Use literal keys instead.
            programs = [
              {
                name = "Terminal";
                exec = "kitty";
                keys = "SUPER + Return";
              }
              {
                name = "Files";
                exec = "thunar";
                keys = "SUPER + E";
              }
              {
                name = "Zen";
                exec = "zen-beta";
                keys = "SUPER + B";
              }
            ];
            binds.screenshot = "SUPER + SHIFT + S";
          }
        ];

        nihil.nilo.enable = true;
        # Nilo's 16384-token default overflows on long runs.
        nihil.nilo.contextLength = 32768;
      };

    homeManager =
      {
        inputs,
        pkgs,
        config,
        lib,
        ...
      }:
      let
        free-search-mcp = pkgs.stdenvNoCC.mkDerivation {
          pname = "free-search-mcp";
          version = "1.0.1";
          src = pkgs.fetchurl {
            url = "https://github.com/sweetcornna/free-search-mcp/releases/download/v1.0.1/free-search-mcp-1.0.1-linux-x86_64.tar.gz";
            hash = "sha256-kbUdh7VfQws1uzFJdUF1jQ5VnKIfa1XZgUpi+zsaw3A=";
          };
          # The release tarball contains only the binary. Skip unpack directory detection.
          sourceRoot = ".";
          nativeBuildInputs = [ pkgs.autoPatchelfHook ];
          buildInputs = [ pkgs.stdenv.cc.cc.lib ];
          dontBuild = true;
          dontStrip = true;
          installPhase = ''
            runHook preInstall
            install -Dm755 free-search-mcp $out/bin/free-search-mcp
            ln -s free-search-mcp $out/bin/search-mcp
            runHook postInstall
          '';
          meta = {
            description = "Local-first, keyless web search, fetch, and document reading MCP server";
            homepage = "https://github.com/sweetcornna/free-search-mcp";
            license = lib.licenses.mit;
            mainProgram = "free-search-mcp";
          };
        };
      in
      {
        home.username = identity.name;
        home.homeDirectory = identity.home;
        home.stateVersion = "26.05";

        programs.home-manager.enable = true;

        programs.zed-editor = {
          # Zed ignores api_key in settings.json. Export POLZA_API_KEY from sops in the wrapper.
          package = pkgs.symlinkJoin {
            name = "zed-editor-polza";
            paths = [ pkgs.zed-editor ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postBuild = ''
              wrapProgram $out/bin/zeditor \
                --run 'export POLZA_API_KEY="$(cat ${config.sops.secrets."polza_api_key".path} 2>/dev/null)"'
            '';
          };
          userSettings = {
            lsp.nixd = {
              binary.path = lib.getExe pkgs.nixd;
              initialization_options = {
                nixpkgs.expr = "import ${pkgs.path} { }";
                options = {
                  nixos.expr = "(import ${pkgs.path}/nixos { configuration = { }; }).options";
                  # Home Manager requires these dummy values to evaluate its options tree.
                  "home-manager".expr =
                    "(import ${inputs.home-manager}/modules { configuration = { home.stateVersion = \"26.05\"; home.username = \"user\"; home.homeDirectory = \"/home/user\"; }; pkgs = import ${pkgs.path} { }; }).options";
                };
                formatting.command = [ "nixfmt" ];
              };
            };
            languages.Nix.language_servers = [
              "nixd"
              "!nil"
            ];

            language_models = {
              openai_compatible.polza = {
                api_url = "https://polza.ai/api/v1";
                available_models = [
                  {
                    name = "deepseek/deepseek-v4.1-flash-1214";
                    display_name = "DeepSeek V4.1 Flash (1214)";
                    max_tokens = 128000;
                    capabilities = {
                      tools = true;
                      images = true;
                      parallel_tool_calls = true;
                      prompt_cache_key = true;
                    };
                  }
                ];
              };
              ollama = {
                api_url = "http://localhost:11434";
                context_window = 32768;
              };
            };

            agent = {
              auto_compact.enabled = false;
              default_model = {
                provider = "polza";
                model = "deepseek/deepseek-v4.1-flash-1214";
              };
              default_profile = "write";
              profiles = {
                write = {
                  name = "Write";
                  enable_all_context_servers = true;
                  tools = {
                    fetch = false;
                    search_web = false;
                  };
                };
                ask = {
                  name = "Ask";
                  tools = {
                    fetch = false;
                    search_web = false;
                  };
                };
                minimal = {
                  name = "Minimal";
                  tools = {
                    fetch = false;
                    search_web = false;
                  };
                };
              };
              tool_permissions = {
                default = "allow";
                tools = {
                  fetch.default = "deny";
                  search_web.default = "deny";
                };
              };
              terminal.max_output_bytes = 8192;
              # notify-send and pkexec need the session bus and polkit outside the sandbox.
              sandbox_permissions.allow_unsandboxed = true;
            };

            context_servers = {
              nixos.command = lib.getExe pkgs.mcp-nixos;
              search = {
                command = lib.getExe free-search-mcp;
                # Exec tool runs can last up to 120 s.
                timeout = 150;
              };
            };

            features.edit_prediction_provider = "none";
            telemetry = {
              diagnostics = false;
              metrics = false;
            };
          };
        };
      };
  };
}
