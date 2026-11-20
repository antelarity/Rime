{ ... }:
{
  flake.aspects.fd.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.fd ];
  };
}
