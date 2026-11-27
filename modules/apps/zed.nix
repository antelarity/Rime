{ ... }:
{
  den.aspects.zed = {
    nixos = { ... }: {
      # Same endpoint as the language_models block below; tools that only read
      # the base URL from the environment get it from here.
      environment.sessionVariables.POLZA_BASE_URL = "https://polza.ai/api/v1";
    };

    homeManager =
      { pkgs, config, ... }:

      let
        # Zed resolves an openai_compatible provider's credential from
        # <PROVIDER_ID>_API_KEY in its own process env ("polza" -> POLZA_API_KEY);
        # keys in settings.json are ignored, and without a running Secret Service
        # the keychain fails. Wrap the package so every launch path (CLI, desktop
        # entry) gets the decrypted key. Only the runtime path is baked in, never
        # the secret value. The local llama.cpp server accepts any key, so its
        # placeholder is a literal.
        #
        # The wrapper also owns llama.cpp's lifetime: it starts the service on
        # launch, so the model is warm before the first compaction, and stops it
        # when Zed exits. The llama-cpp aspect grants local active sessions a
        # polkit rule for exactly these two units, so no prompt appears.
        zedWithKeys = pkgs.symlinkJoin {
          name = "zed-editor-polza";
          paths = [ pkgs.zed-editor ];
          preferLocalBuild = true;
          postBuild = ''
            rm $out/bin/zeditor
            cat > $out/bin/zeditor <<'EOF'
            #!${pkgs.runtimeShell}
            export POLZA_API_KEY="$(${pkgs.coreutils}/bin/cat ${
              config.sops.secrets."polza_api_key".path
            } 2>/dev/null)"
            export LLAMACPP_API_KEY=local

            cleanup() {
              ${pkgs.systemd}/bin/systemctl stop llama-cpp-proxy.service \
                llama-cpp.service >/dev/null 2>&1 || true
            }
            trap cleanup EXIT INT TERM HUP

            ${pkgs.systemd}/bin/systemctl start llama-cpp.service >/dev/null 2>&1 || true

            "${pkgs.zed-editor}/bin/zeditor" "$@"
            EOF
            chmod +x $out/bin/zeditor
          '';
        };
      in
      {
        programs.zed-editor = {
          enable = true;
          package = zedWithKeys;
          # Declarative, read-only settings.json (no runtime jq merge).
          mutableUserSettings = false;
          extensions = [
            "nix"
            "toml"
            "elixir"
            "make"
            "git-firefly"
          ];
          userSettings = {
            # theme comes from DMS/Matugen (dank-zed-theme.json)
            theme = {
              mode = "dark";
              dark = "DankShell Dark";
              light = "DankShell Light";
            };
            buffer_font_family = "Fira Code";

            # The nix extension ships both nil and nixd; point nixd at its own
            # slot and turn nil off so only one server owns the buffer.
            lsp.nixd.binary.path = "${pkgs.nixd}/bin/nixd";
            languages.Nix.language_servers = [ "nixd" "!nil" ];

            # No api_key here: Zed ignores it in settings.json. The wrapped package
            # exports POLZA_API_KEY (derived from provider id "polza") instead.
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

            # The local llama.cpp server (system/services/llama-cpp.nix) is
            # reached through Zed's native llama.cpp provider, which streams
            # its output instead of routing it through the generic
            # OpenAI-compatible client. The server checks no key; the wrapper
            # exports a placeholder because Zed still asks for one.
            #
            # The context is pinned to the server's ctx-size (24576): both the
            # provider-wide context_window and the per-model max_tokens are set to
            # it. Zed's schema requires max_tokens on each model, and for the
            # llama.cpp provider it doubles as the context-length override, so
            # keeping both at 24576 aligns Zed's compaction math with the server's
            # real limit.
            language_models."llama.cpp" = {
              api_url = "http://127.0.0.1:8080";
              auto_discover = false;
              context_window = 24576;
              available_models = [
                {
                  name = "qwen3.6-35b-a3b";
                  display_name = "Qwen3.6 35B A3B (local)";
                  max_tokens = 24576;
                  supports_tools = true;
                  supports_images = false;
                }
              ];
            };

            # A negative threshold compacts once fewer than that many tokens
            # remain in the active model's window. Leaving 10000 tokens gives the
            # summarization request room to fit and absorbs the gap between
            # Zed's token count and the provider's, so a long thread keeps
            # compacting instead of overrunning the context size.
            #
            # Compaction runs on the local model, which the wrapper starts with
            # Zed, so it is warm by the time a thread needs summarizing and the
            # summaries cost no API tokens. The local context is 24k, so a long
            # thread is summarized from its tail.
            agent = {
              auto_compact = {
                enabled = true;
                threshold = -10000;
              };
              compaction_model = {
                provider = "llama.cpp";
                model = "qwen3.6-35b-a3b";
              };
              # DeepSeek V4.1 Flash remains selectable through the polza provider
              # below; the local llama.cpp model is still available as an
              # alternative.
              default_model = {
                provider = "polza";
                model = "deepseek/deepseek-v4.1-flash";
              };

              # Blanket auto-approval: every tool call runs without a prompt.
              # Deletions are deliberately excluded — they fall through to
              # "confirm" so removal of files/dirs still needs a human click.
              tool_permissions = {
                default = "allow";
                tools = {
                  delete_path.default = "confirm";
                  terminal = {
                    default = "allow";
                    always_confirm = [
                      { pattern = "\\brm\\b"; }
                      { pattern = "\\brmdir\\b"; }
                      { pattern = "\\bunlink\\b"; }
                      { pattern = "\\bshred\\b"; }
                      { pattern = "\\btruncate\\b"; }
                      { pattern = "\\bfind\\b.*-delete\\b"; }
                      { pattern = "\\bgit\\s+(rm|clean)\\b"; }
                      { pattern = "\\bgit\\s+reset\\s+--hard\\b"; }
                      { pattern = "\\bgit\\s+push\\b.*(--force|-f)\\b"; }
                      { pattern = "\\bsudo\\b"; }
                      { pattern = "\\bnixos-rebuild\\b"; }
                      { pattern = "\\bcolmena\\s+apply\\b"; }
                      { pattern = "\\bdd\\b"; }
                      { pattern = "\\bmkfs(\\.[a-z0-9]+)?\\b"; }
                    ];
                  };
                };
              };

              # No bwrap confinement and no host/write-path prompts for
              # terminal commands. rm -rf /, ~, . and .. stay blocked by
              # Zed's built-in rules, which no setting can override.
              sandbox_permissions.allow_unsandboxed = true;
            };

            # fetch and filesystem MCP servers were removed as redundant with
            # Zed's built-in tools. All uvx entries resolve their package from
            # PyPI on first launch.
            context_servers = {
              web-search = {
                command = "${pkgs.uv}/bin/uvx";
                args = [ "duckduckgo-mcp-server" ];
              };

              # Real nixpkgs/home-manager/nix-darwin/nixvim option data
              # instead of recalled attribute names.
              nixos = {
                command = "${pkgs.uv}/bin/uvx";
                args = [ "mcp-nixos" ];
              };

              # Version-specific library docs. The hosted endpoint works
              # anonymously (rate-limited); an API key goes in an
              # "Authorization: Bearer <key>" header.
              context7 = {
                url = "https://mcp.context7.com/mcp";
              };

              # No --repository: each tool takes the repo path it is asked
              # about. Confining it would hardcode a checkout path in a
              # reusable aspect.
              git = {
                command = "${pkgs.uv}/bin/uvx";
                args = [ "mcp-server-git" ];
              };
            };
          };
        };

        # Force the settings symlink.
        xdg.configFile."zed/settings.json".force = true;
      };
  };
}
