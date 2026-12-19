{ ... }:
{
  den.aspects.tools.bat.homeManager = { ... }: {
    programs.bat = {
      enable = true;
      config = {
        style = "numbers,changes,header";
        map-syntax = [
          "*.ino:C++"
          ".ignore:Git Ignore"
        ];
      };
    };
  };
}
