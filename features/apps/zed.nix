{ ... }:
{
  den.aspects.zed = {
    homeManager = { ... }: {
      programs.zed-editor = {
        enable = true;
        extensions = [
          "nix"
          "toml"
          "elixir"
          "make"
          "git-firefly"
        ];
      };
    };
  };
}
