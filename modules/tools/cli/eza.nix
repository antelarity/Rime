{ ... }:
{
  flake.aspects.eza.homeManager = { pkgs, ... }: {
    # `ls`/`ll`/`tree` alias to eza in terminal/zsh.nix.
    home.packages = [ pkgs.eza ];
  };
}
