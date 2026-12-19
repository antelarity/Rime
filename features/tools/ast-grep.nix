{ ... }:
{
  den.aspects.tools.ast-grep.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.ast-grep ];
    };
}
