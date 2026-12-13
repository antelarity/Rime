{ ... }:
{
  den.aspects.jq.homeManager = { pkgs, ... }: {
    # jq for scripting and JSON.
    home.packages = [ pkgs.jq ];
  };
}
