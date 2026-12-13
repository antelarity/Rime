{ ... }:
{
  den.aspects.rtk.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.rtk ];
    };
}
