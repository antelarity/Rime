{ ... }:
{
  flake.aspects.zoxide.homeManager = { ... }: {
    # Backs the `cd` alias in cli/zsh.nix.
    programs.zoxide.enable = true;
  };
}
