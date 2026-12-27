{ ... }:
{
  den.aspects.tools.shell.carapace.homeManager = { ... }: {
    programs.carapace = {
      enable = true;
      enableZshIntegration = true;
      environment.CARAPACE_BRIDGES = "zsh,bash";
    };
  };
}
