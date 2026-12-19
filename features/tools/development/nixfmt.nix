{ ... }:
{
  den.aspects.tools.development.nixfmt.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.nixfmt ];
  };
}
