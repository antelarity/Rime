{ ... }:
{
  den.aspects.tools.jq.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.jq ];
  };
}
