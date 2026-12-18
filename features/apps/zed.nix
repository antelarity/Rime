{ ... }:
{
  den.aspects.zed = {
    homeManager =
      {
        config,
        inputs,
        lib,
        osConfig,
        pkgs,
        ...
      }:
      let
        userSpec = osConfig.userSpecs.${config.home.username};
      in
      {
        programs.zed-editor = {
          enable = true;
          extensions = [
            "nix"
            "toml"
            "elixir"
            "make"
            "git-firefly"
          ];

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
                api_url = userSpec.polzaBaseUrl;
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
              auto_compact.enabled = true;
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
                command = "free-search-mcp";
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
