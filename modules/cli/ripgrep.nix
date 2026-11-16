{ ... }:
{
  flake.aspects.ripgrep.homeManager = { pkgs, ... }: {
    # `grep` aliases to rg in shell/zsh.nix.
    home.packages = [ pkgs.ripgrep ];
  };
}
