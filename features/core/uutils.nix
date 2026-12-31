{ lib, ... }:
{
  den.aspects.core.uutils.nixos = { pkgs, ... }: {
    # priority above core packages (default + 3) and below user packages (default)
    environment.systemPackages = map (pkg: lib.setPrio (lib.meta.defaultPriority + 2) pkg) [
      pkgs.uutils-acl
      pkgs.uutils-coreutils-noprefix
      pkgs.uutils-diffutils
      pkgs.uutils-findutils
      pkgs.uutils-procps
      pkgs.uutils-sed
      pkgs.uutils-tar
      pkgs.uutils-util-linux
    ];
  };
}
