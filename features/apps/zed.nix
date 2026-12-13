{ inputs, ... }:
{
  den.aspects.zed = {
    nixos.environment.sessionVariables.POLZA_BASE_URL = "https://polza.ai/api/v1";

    homeManager =
      {
        pkgs,
        config,
        lib,
        ...
      }:
      {
        programs.zed-editor = {
          enable = true;
          package = pkgs.symlinkJoin {
            name = "zed-editor-polza";
            paths = [ pkgs.zed-editor ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postBuild = ''
              wrapProgram $out/bin/zeditor \
                --run 'export POLZA_API_KEY="$(cat ${config.sops.secrets."polza_api_key".path} 2>/dev/null)"'
            '';
          };
          extensions = [
            "nix"
            "toml"
            "elixir"
            "make"
            "git-firefly"
          ];
          userSettings = {
            lsp.nixd = {
              binary.path = lib.getExe pkgs.nixd;
              initialization_options = {
                nixpkgs.expr = "import ${pkgs.path} { }";
                options = {
                  nixos.expr = "(import ${pkgs.path}/nixos { configuration = { }; }).options";
                  # HM requires dummy stateVersion/username/homeDirectory to evaluate its options tree
                  "home-manager".expr =
                    "(import ${inputs.home-manager}/modules { configuration = { home.stateVersion = \"25.05\"; home.username = \"user\"; home.homeDirectory = \"/home/user\"; }; pkgs = import ${pkgs.path} { }; }).options";
                };
                formatting.command = [ "nixfmt" ];
              };
            };
            languages.Nix.language_servers = [
              "nixd"
              "!nil"
            ];

            # Zed ignores api_key in settings.json; wrapper exports POLZA_API_KEY
            language_models.openai_compatible.polza = {
              api_url = "https://polza.ai/api/v1";
              available_models = [
                {
                  name = "deepseek/deepseek-v4.1-flash";
                  display_name = "DeepSeek V4.1 Flash";
                  max_tokens = 128000;
                }
                {
                  name = "deepseek/deepseek-v4-pro";
                  display_name = "DeepSeek V4 Pro";
                  max_tokens = 128000;
                }
                {
                  name = "deepseek/deepseek-v4-flash";
                  display_name = "DeepSeek V4 Flash";
                  max_tokens = 128000;
                }
              ];
            };

            agent = {
              auto_compact.enabled = false;
              default_model = {
                provider = "polza";
                model = "deepseek/deepseek-v4.1-flash";
              };
              tool_permissions.default = "allow";
              terminal.max_output_bytes = 8192;
              # Required so notify-send and pkexec can reach the session bus / polkit
              sandbox_permissions.allow_unsandboxed = true;
            };

            context_servers = {
              nixos.command = lib.getExe pkgs.mcp-nixos;
              context7.url = "https://mcp.context7.com/mcp";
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
