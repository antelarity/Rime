{
  lib,
  pkgs,
  config,
  inputs,
}:
{
  theme = {
    mode = "dark";
    dark = config.shell.zedTheme.dark;
    light = config.shell.zedTheme.light;
  };
  buffer_font_family = "Fira Code";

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
    api_url = "https://polza.ai";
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

  # Native provider streams properly; wrapper exports a dummy key to satisfy Zed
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
    terminal.max_output_bytes = 8192; # Caps command output at 8 KB
    # Required so notify-send and pkexec can reach the session bus / polkit
    sandbox_permissions.allow_unsandboxed = true;
  };

  context_servers = {
    nixos.command = lib.getExe pkgs.mcp-nixos;
    context7.url = "https://context7.com";
  };

  # Disable background edit predictions (saves tokens/requests on every keystroke)
  features.edit_prediction_provider = "none";

  # Disable telemetry and background extension auto-updates
  telemetry = {
    diagnostics = false;
    metrics = false;
  };
  auto_update_extensions = false;
}
