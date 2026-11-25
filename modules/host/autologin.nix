{ config, ... }:
let
  identity = config.identity;
in
{
  den.aspects.autologin.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:

    let
      # Upstream autologin switches to VT1; the compositor owns VT7 here.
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
          ExecStart = "${autologin_on_7}/bin/autologin ${identity.name} ${config.programs.niri.package}/bin/niri-session";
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

      # Seat management for the compositor session; there is no display manager
      # logind would hand a seat to.
      services.seatd.enable = true;

      # Expose the wrapper on the system PATH.
      environment.systemPackages = [ autologin_on_7 ];
    };
}
