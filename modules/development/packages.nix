{ ... }:
{
  den.aspects.android-tools.homeManager = { pkgs, ... }: {
    # adb + fastboot. Device nodes are ACLed by systemd's built-in uaccess rules,
    # so no extra udev rules or adbusers group are needed.
    home.packages = [ pkgs.android-tools ];
  };

  den.aspects.git.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.git ];
  };

  den.aspects.python3.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.python3 ];
  };
}
