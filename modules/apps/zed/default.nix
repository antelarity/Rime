{ inputs, ... }:
{
  den.aspects.zed = {
    nixos = { ... }: {
      # Same endpoint as the language_models block below; tools that only read
      # the base URL from the environment get it from here.
      environment.sessionVariables.POLZA_BASE_URL = "https://polza.ai/api/v1";
    };

    homeManager =
      {
        pkgs,
        config,
        lib,
        ...
      }:

      let
        zedWithKeys = import ./_package.nix { inherit pkgs config; };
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
          userSettings = import ./_settings.nix {
            inherit
              pkgs
              config
              lib
              inputs
              ;
          };
        };

        # Force the settings symlink.
        xdg.configFile."zed/settings.json".force = true;
      };
  };
}
