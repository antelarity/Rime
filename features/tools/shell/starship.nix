{ ... }:
{
  den.aspects.tools.shell.starship.homeManager = { ... }: {
    programs.starship = {
      enable = true;
      enableZshIntegration = true;
    };
  };
}
