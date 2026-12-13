{ ... }:
{
  den.aspects.ast-grep.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.ast-grep ];
    };
}
