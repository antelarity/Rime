{ ... }:
{
  den.aspects.nixfmt.homeManager = { pkgs, ... }: {
    # Formatter used by scripts/check.sh and scripts/fmt.sh.
    home.packages = [ pkgs.nixfmt ];
  };
}
