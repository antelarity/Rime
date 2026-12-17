{ ... }:
{
  den.aspects.localsend = {
    nixos = {
      programs.localsend = {
        enable = true;
        openFirewall = true;
      };
    };

    homeManager = { pkgs, ... }: {
      # Keep the daemon ready for incoming transfers without manual launch.
      systemd.user.services.localsend = {
        Unit = {
          Description = "LocalSend tray daemon";
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
        Service = {
          ExecStart = "${pkgs.localsend}/bin/localsend_app --hidden";
          Restart = "on-failure";
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
  };
}
