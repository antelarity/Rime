{ ... }:
{
  den.aspects.jq.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.jq ];
  };
}
