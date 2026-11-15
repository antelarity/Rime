{ ... }:
{
  # `cat` aliases to bat in shell.nix.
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
}