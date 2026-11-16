{ ... }:
{
  flake.aspects.autologin = {
    nixos = { user, ... }: {
      # getty logs the user in instead of a hand-rolled autologin service. PAM
      # then creates a real logind session, so niri is given a seat and the user
      # manager (and with it DMS) starts the ordinary way.
      services.getty.autologinUser = user.name;

      # Unused while logind holds the seat; kept as the fallback libseat takes
      # when it does not.
      services.seatd.enable = true;
    };

    homeManager = { ... }: {
      # zsh sources .zprofile in login shells, so the compositor becomes the
      # session's own process. The console-VT guard keeps SSH, tmux and `su -`
      # from being replaced. When niri exits the shell ends and getty respawns.
      programs.zsh.profileExtra = ''
        if [ -z "$WAYLAND_DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
          exec niri-session
        fi
      '';
    };
  };
}
