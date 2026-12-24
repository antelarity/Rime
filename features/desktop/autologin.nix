{ den, ... }:
{
  den.aspects.desktop.autologin = {
    includes = [ den.aspects.desktop.nihil ];

    nixos =
      {
        config,
        host,
        lib,
        pkgs,
        ...
      }:

      let
        userName = host.primaryUser;

        # Upstream autologin uses VT1. The compositor claims VT7.
        autologin_on_7 = pkgs.autologin.overrideAttrs (_: {
          postPatch = ''
            substituteInPlace "main.c" \
              --replace-fail "setup_vt(1);" "setup_vt(7);" \
              --replace-fail "XDG_VTNR=1" "XDG_VTNR=7"
          '';
        });
      in
      {
        systemd.services.autologin = {
          enable = true;
          restartIfChanged = lib.mkForce false;
          description = "Autologin";
          after = [
            "systemd-user-sessions.service"
            "plymouth-quit-wait.service"
          ];
          serviceConfig = {
            ExecStart = "${autologin_on_7}/bin/autologin ${userName} ${config.programs.hyprland.package}/bin/Hyprland";
            Type = "simple";
            IgnoreSIGPIPE = "no";
            SendSIGHUP = "yes";
            TimeoutStopSec = "30s";
            KeyringMode = "shared";
            Restart = "always";
            RestartSec = "10";
          };
          startLimitBurst = 5;
          startLimitIntervalSec = 30;
          aliases = [ "display-manager.service" ];
          wantedBy = [ "multi-user.target" ];
        };
        security.pam.services.autologin = {
          enable = true;
          name = "autologin";
          startSession = true;
          setLoginUid = true;
          updateWtmp = true;
        };

        # No display manager hands logind a seat. Enable seatd instead.
        services.seatd.enable = true;

        environment.systemPackages = [ autologin_on_7 ];
      };
  };
}
