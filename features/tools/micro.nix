{ ... }:
{
  den.aspects.tools.micro.homeManager = { ... }: {
    programs.micro = {
      enable = true;
      settings = {
        savecursor = true;
        syntax = true;
        clipboard = "external";
      };
    };
  };
}
