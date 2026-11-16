{ ... }:
{
  flake.aspects.starship.homeManager = { ... }: {
    programs.starship = {
      enable = true;
      enableZshIntegration = true;
    };
  };
}
