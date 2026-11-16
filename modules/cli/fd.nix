{ ... }:
{
  flake.aspects.fd.homeManager = { pkgs, ... }: {
    # fd-find.
    home.packages = [ pkgs.fd ];
  };
}
