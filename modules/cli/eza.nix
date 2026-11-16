{ ... }:
{
  flake.aspects.eza.homeManager = { pkgs, ... }: {
    # `ls`/`ll`/`tree` alias to eza in cli/zsh.nix.
    home.packages = [ pkgs.eza ];
  };
}
