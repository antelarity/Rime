{ ... }:
{
  den.aspects.zed = {
    nixos = { ... }: {
      # Same endpoint as the language_models block below; tools that only read
      # the base URL from the environment get it from here.
      environment.sessionVariables.POLZA_BASE_URL = "https://polza.ai/api/v1";
    };

    homeManager = { pkgs, config, ... }:

      let
        # Zed resolves an openai_compatible provider's credential from
        # <PROVIDER_ID>_API_KEY in its own process env ("polza" -> POLZA_API_KEY);
        # keys in settings.json are ignored, and without a running Secret Service
        # the keychain fails. Wrap the package so every launch path (CLI, desktop
        # entry) gets the decrypted key. Only the runtime path is baked in, never
        # the secret value. The local llama.cpp server accepts any key, so its
        # placeholder is a literal.
        zedWithKeys = pkgs.symlinkJoin {
          name = "zed-editor-polza";
          paths = [ pkgs.zed-editor ];
          preferLocalBuild = true;
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/zeditor \
              --run 'export POLZA_API_KEY="$(${pkgs.coreutils}/bin/cat ${config.sops.secrets."polza_api_key".path} 2>/dev/null)"' \
              --run 'export LLAMACPP_API_KEY=local'
          '';
        };
      in
      {
        programs.zed-editor = {
          enable = true;
          package = zedWithKeys;
          # Declarative, read-only settings.json (no runtime jq merge).
          mutableUserSettings = false;
          extensions = [ "nix" "toml" "elixir" "make" ];
          userSettings = {
            # theme comes from DMS/Matugen (dank-zed-theme.json)
            theme = {
              mode = "dark";
              dark = "DankShell Dark";
              light = "DankShell Light";
            };
            buffer_font_family = "Fira Code";

            lsp.nil.binary.path = "${pkgs.nixd}/bin/nixd";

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
            # real limit (the previous 32768 was what let requests overshoot it).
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

            # context_autocompact was removed from current Zed; the live setting is
            # agent.auto_compact. A negative threshold compacts once fewer than that
            # many tokens remain in the 24576 window. Leaving 10000 tokens (rather
            # than the old 5000) gives the summarization request itself room to fit
            # and absorbs the gap between Zed's token count and the server's, so a
            # long thread keeps compacting instead of overrunning the ctx-size.
            #
            # No compaction_model: compaction uses the thread's current model (the
            # local Qwen), so the thread summarizes itself and needs no remote
            # provider to keep running.
            agent = {
              auto_compact = {
                enabled = true;
                threshold = -10000;
              };
              default_model = {
                provider = "llama.cpp";
                model = "qwen3.6-35b-a3b";
              };
            };

            context_servers = {
              fetch.command = "${pkgs.mcp-server-fetch}/bin/mcp-server-fetch";
              filesystem = {
                command = "${pkgs.mcp-server-filesystem}/bin/mcp-server-filesystem";
                args = [ config.home.homeDirectory ];
              };
              git.command = "${pkgs.mcp-server-git}/bin/mcp-server-git";
              web-search = {
                command = "${pkgs.uv}/bin/uvx";
                args = [ "duckduckgo-mcp-server" ];
              };
            };
          };
        };

        # Replace the leftover symlink from the old sops-template generation.
        xdg.configFile."zed/settings.json".force = true;
      };
  };
}
