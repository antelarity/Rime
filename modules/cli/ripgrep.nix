{ ... }:
{
  flake.aspects.ripgrep.homeManager = { pkgs, ... }: {
    # `grep` aliases to rg in cli/zsh.nix.
    home.packages = [ pkgs.ripgrep ];
  };
}
