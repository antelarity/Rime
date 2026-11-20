{ ... }:
{
  flake.aspects.jq.homeManager = { pkgs, ... }: {
    # The cursor hook reads Matugen's colors.json with jq.
    home.packages = [ pkgs.jq ];
  };
}
