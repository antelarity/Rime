{ ... }:
{
  den.aspects.fzf.homeManager = { ... }: {
    programs.fzf.enable = true;
  };

  den.aspects.starship.homeManager = { ... }: {
    programs.starship = {
      enable = true;
      enableZshIntegration = true;
    };
  };

  den.aspects.zoxide.homeManager = { ... }: {
    # Backs the `cd` alias in zsh.nix.
    programs.zoxide.enable = true;
  };
}
