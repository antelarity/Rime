{ ... }:
{
  flake.aspects.zoxide.homeManager = { ... }: {
    # Backs the `cd` alias in zsh.nix.
    programs.zoxide.enable = true;
  };
}
