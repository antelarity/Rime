{ ... }:
{
  den.aspects.tools.development.nixd.homeManager = { pkgs, ... }: {
    home.packages = [
      pkgs.nixd
      pkgs.nixf-diagnose
    ];
  };
}
