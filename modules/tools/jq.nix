{ ... }:
{
  den.aspects.jq.homeManager = { pkgs, ... }: {
    # rime-theme-apply reads its app registry with jq.
    home.packages = [ pkgs.jq ];
  };
}
