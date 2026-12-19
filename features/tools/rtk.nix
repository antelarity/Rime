{ ... }:
{
  den.aspects.tools.rtk.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.rtk ];
    };
}
