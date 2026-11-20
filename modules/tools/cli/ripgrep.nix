{ ... }:
{
  flake.aspects.ripgrep.homeManager = { pkgs, ... }: {
    # `grep` aliases to rg in terminal/zsh.nix.
    home.packages = [ pkgs.ripgrep ];
  };
}
