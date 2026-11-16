{ ... }:
{
  flake.aspects.bat.homeManager = { ... }: {
    # `cat` aliases to bat in shell/zsh.nix.
    programs.bat = {
      enable = true;
      config = {
        theme = "ansi";
        style = "numbers,changes,header";
        map-syntax = [
          "*.ino:C++"
          ".ignore:Git Ignore"
        ];
      };
    };
  };
}
