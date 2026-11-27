{ ... }:
{
  den.aspects.libnotify.homeManager = { pkgs, ... }: {
    # notify-send: CLI entry point to org.freedesktop.Notifications. DMS runs the
    # daemon, so scripts and background agents can surface work to the operator.
    home.packages = [ pkgs.libnotify ];
  };
}
