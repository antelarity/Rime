{ ... }:
{
  flake.aspects.zoxide.homeManager = { ... }: {
    # Backs the `cd` alias in shell/zsh.nix.
    programs.zoxide.enable = true;
  };
}
