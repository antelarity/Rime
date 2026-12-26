{ den, ... }:
{
  den.aspects.apps.ayugram.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.ayugram-desktop ];
  };
}
