{ ... }:
{
  den.aspects.tools.development.android-tools.homeManager = { pkgs, ... }: {
    # systemd's built-in uaccess rules ACL device nodes. No udev rules or adbusers group are needed.
    home.packages = [ pkgs.android-tools ];
  };
}
