{ inputs, ... }:
{
  den.aspects.niri = {
    nixos = { config, pkgs, ... }: {
      programs.niri.enable = true;

      # A shell that owns the session starts niri itself; otherwise the
      # compositor's own user unit is the way in.
      systemd.user.services.niri.enableDefaultPath = !config.shell.ownsSession;

      # niri 26.04 has no built-in Xwayland; it spawns this on demand for any
      # X11 client (and for Sober if it is switched back to its X11 backend).
      environment.systemPackages = [ pkgs.xwayland-satellite ];

      xdg.portal.enable = true;
      xdg.portal.config.niri = {
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
      };
    };

    homeManager = {
      imports = [ inputs.niri.homeModules.niri ];

      programs.niri.settings = import ./_niri-settings.nix;
      # no spawn-at-startup: a session-owning shell starts the compositor.
    };
  };

  flake-file.inputs.niri = {
    url = "github:epireyn/niri-flake";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # niri-flake pins these two by tag (github:niri-wm/niri/v26.04 and
  # github:Supreeeme/xwayland-satellite/v0.8.3), which the npins backend cannot
  # express for transitive inputs (it only understands branches and revisions).
  # Declaring them here without a ref lets npins resolve the latest release and
  # seeds the pin before niri-flake's tag URL is discovered.
  flake-file.inputs.niri-stable.url = "github:niri-wm/niri";
  flake-file.inputs.xwayland-satellite-stable.url = "github:Supreeeme/xwayland-satellite";
}
