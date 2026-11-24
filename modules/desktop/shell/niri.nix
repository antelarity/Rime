{ inputs, ... }:
{
  den.aspects.niri = {
    nixos = { pkgs, ... }: {
      programs.niri.enable = true;

      # DMS runs the session; niri must not spawn a second user service.
      systemd.user.services.niri.enableDefaultPath = false;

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

      programs.niri.settings = {
        # Written by the Matugen hook in desktop/theme/cursor.nix; seeded by that
        # module's activation step because niri rejects a missing include.
        includes = [ "cursor-theme.kdl" ];
        layout = {
          gaps = 10;
          center-focused-column = "on-overflow";
          always-center-single-column = true;
          default-column-width.proportion = 1.0;
          preset-column-widths = [
            { proportion = 1.0; }
            { proportion = 0.5; }
            { proportion = 0.33333; }
          ];
          border = {
            enable = true;
            width = 2;
          };
          "focus-ring".width = 2;
        };
        # No quality knob exists: turn on every animation and keep the springs
        # critically damped (damping-ratio 1.0) so nothing overshoots its bounds.
        animations = {
          window-open.kind.spring = {
            damping-ratio = 1.0;
            stiffness = 700;
            epsilon = 0.0001;
          };
          window-close.kind.spring = {
            damping-ratio = 1.0;
            stiffness = 800;
            epsilon = 0.0001;
          };
          window-movement.kind.spring = {
            damping-ratio = 1.0;
            stiffness = 800;
            epsilon = 0.0001;
          };
          window-resize.kind.spring = {
            damping-ratio = 1.0;
            stiffness = 800;
            epsilon = 0.0001;
          };
          horizontal-view-movement.kind.spring = {
            damping-ratio = 1.0;
            stiffness = 700;
            epsilon = 0.0001;
          };
          workspace-switch.kind.spring = {
            damping-ratio = 1.0;
            stiffness = 750;
            epsilon = 0.0001;
          };
          overview-open-close.kind.spring = {
            damping-ratio = 1.0;
            stiffness = 700;
            epsilon = 0.0001;
          };
          config-notification-open-close.kind.spring = {
            damping-ratio = 1.0;
            stiffness = 800;
            epsilon = 0.0001;
          };
          exit-confirmation-open-close.kind.spring = {
            damping-ratio = 1.0;
            stiffness = 800;
            epsilon = 0.0001;
          };
          recent-windows-close.kind.spring = {
            damping-ratio = 1.0;
            stiffness = 800;
            epsilon = 0.0001;
          };
          screenshot-ui-open.kind.easing = {
            duration-ms = 300;
            curve = "ease-out-expo";
          };
        };
        # DMS used to emit these into dms/layout.kdl; that include is gone, so
        # the rounded border-only tile look is owned here.
        window-rules = [
          {
            geometry-corner-radius = 16.0;
            clip-to-geometry = true;
            draw-border-with-background = false;
            tiled-state = true;
          }
        ];
        overview = {
          zoom = 0.5;
          backdrop-color = "#1e1e2e"; # pre-split dark blue-gray backdrop
        };
        prefer-no-csd = true;
        hotkey-overlay.skip-at-startup = true;
        input = {
          keyboard.xkb = {
            layout = "us,ru";
            options = "grp:alt_shift_toggle";
          };
          focus-follows-mouse = {
            enable = true;
            max-scroll-amount = "33%";
          };
          warp-mouse-to-focus.enable = true;
        };
      };
      # no spawn-at-startup: systemd owns DMS.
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
