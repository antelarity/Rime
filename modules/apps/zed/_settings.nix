{
  pkgs,
  config,
  inputs,
}:
{
  # Theme names are the shell's contract (desktop/shell.nix); stock Zed themes
  # are the fallback when no shell provides a palette.
  theme = {
    mode = "dark";
    dark = config.shell.zedTheme.dark;
    light = config.shell.zedTheme.light;
  };
  buffer_font_family = "Fira Code";

  # The nix extension ships both nil and nixd; point nixd at its own
  # slot and turn nil off so only one server owns the buffer.
  lsp.nixd = {
    binary.path = "${pkgs.nixd}/bin/nixd";

    # nixd completion/definition is only as good as the expressions it is
    # pointed at. Both use the host's own pkgs pin, never a channel, so what
    # the editor offers matches what the machine actually builds.
    initialization_options = {
      nixpkgs.expr = "import ${pkgs.path} { }";
      options = {
        nixos.expr = "(import ${pkgs.path}/nixos { configuration = { }; }).options";
        # The HM module set insists on home.stateVersion/username/homeDirectory
        # being set before it yields an options tree; only the tree is read.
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
  # No compaction_model: summaries run on whichever model the thread
  # is already using, preserving its full context instead of
  # squeezing a long thread through the 24k local model.
  agent = {
    auto_compact = {
      enabled = true;
      threshold = -10000;
    };
    # DeepSeek V4.1 Flash remains selectable through the polza provider
    # below; the local llama.cpp model is still available as an
    # alternative.
    default_model = {
      provider = "polza";
      model = "deepseek/deepseek-v4.1-flash";
    };

    # Blanket auto-approval: every tool call runs without a prompt.
    # Only genuinely destructive operations are held for a human click —
    # file/dir removal and history-rewriting git commands. Everything
    # else runs unattended, including notify-send and pkexec (polkit
    # still prompts the operator for the root password). sudo stays on
    # confirm so a stray call cannot block a detached shell on a password
    # prompt; AGENTS.md bans it in favour of pkexec.
    tool_permissions = {
      default = "allow";
      tools = {
        delete_path.default = "confirm";
        terminal = {
          default = "allow";
          always_allow = [
            { pattern = "^\\s*notify-send\\b"; }
            { pattern = "^\\s*pkexec\\b"; }
          ];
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
            { pattern = "^\\s*sudo\\b"; }
            { pattern = "\\bdd\\b"; }
            { pattern = "\\bmkfs(\\.[a-z0-9]+)?\\b"; }
          ];
        };
      };
    };

    # Sandbox off entirely for agent terminal commands. This is what lets
    # notify-send reach the session bus and pkexec reach polkit without an
    # escalation prompt. rm -rf /, ~, . and .. stay blocked by Zed's
    # built-in rules, which no setting can override.
    sandbox_permissions.allow_unsandboxed = true;
  };

  # fetch and filesystem MCP servers were removed as redundant with
  # Zed's built-in tools. All uvx entries resolve their package from
  # PyPI on first launch.
  context_servers = {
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
}
