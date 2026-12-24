{ den, ... }:
{
  den.aspects.tools.opencode = {
    includes = [
      den.aspects.core.security.secrets
      den.aspects.tools.free-search-mcp
    ];

    homeManager =
      {
        lib,
        pkgs,
        user,
        ...
      }:
      let
        polzaModels = lib.importJSON ./polza-models.json;
      in
      {
        sops.secrets = lib.mkIf (user.secretsFile != null) {
          "ai_api_key" = { };
        };

        home.packages = [
          pkgs.mcp-nixos
          pkgs.opencode
        ];

        xdg.configFile."opencode/opencode.json".text = builtins.toJSON {
          "$schema" = "https://opencode.ai";
          model = "opencode/deepseek-v4.1-flash-free";
          providers.polza = {
            name = "Polza";
            package = "@opencode/ai/providers/openai-compatible";
            settings = {
              baseURL = "{env:POLZA_BASE_URL}";
              apiKey = "{file:~/.config/sops-nix/secrets/ai_api_key}";
            };
            models = polzaModels;
          };
          plugins = [
            "@tarquinen/opencode-dcp@latest"
          ];

          # Last match wins: allow everything without prompts, deny built-in web tools in favor of free-search-mcp.
          permissions = [
            {
              action = "*";
              resource = "*";
              effect = "allow";
            }
            {
              action = "webfetch";
              resource = "*";
              effect = "deny";
            }
            {
              action = "websearch";
              resource = "*";
              effect = "deny";
            }
          ];

          mcp = {
            timeout = {
              startup = 30000;
              catalog = 30000;
              execution = 150000;
            };
            servers = {
              nixos = {
                type = "local";
                command = [ (lib.getExe pkgs.mcp-nixos) ];
              };
              search = {
                type = "local";
                command = [ "free-search-mcp" ];
              };
            };
          };
        };
      };
  };
}
