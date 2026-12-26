{ ... }:
{
  den.aspects.tools.development.android-tools.homeManager = { pkgs, ... }: {
    # systemd's built-in uaccess rules acl device nodes. no udev rules or adbusers group are needed.
    home.packages = [ pkgs.android-tools ];
  };
}
