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

        xdg.configFile."zed/settings.json".force = true;
      };
  };
}
