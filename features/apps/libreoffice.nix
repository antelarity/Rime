{ ... }:
{
  den.aspects.apps.libreoffice.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.libreoffice ];
    };
}
