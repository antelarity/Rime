{ ... }:
{
  den.aspects.tools.development.android-tools.homeManager = { pkgs, ... }: {
    # the built-in systemd uaccess rules acl device nodes; no udev rules or adbusers group are needed
    home.packages = [ pkgs.android-tools ];
  };
}
