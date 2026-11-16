{ ... }:
{
  flake.aspects.eza.homeManager = { pkgs, ... }: {
    # `ls`/`ll`/`tree` alias to eza in shell/zsh.nix.
    home.packages = [ pkgs.eza ];
  };
}
