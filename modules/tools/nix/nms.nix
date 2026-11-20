{ ... }:
{
  flake.aspects.nms.homeManager = { pkgs, ... }: {
    # no more secrets: the Sneakers decryption effect.
    home.packages = [ pkgs.nms ];
  };
}
