{ ... }:
{
  # niri
  programs.niri.settings = {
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
    # No quality knob exists: turn on every animation and bias the springs
    # toward long, soft settles (lower stiffness, ~0.9 damping) for the
    # smoothest possible motion.
    animations = {
      window-open.kind.spring = {
        damping-ratio = 0.9;
        stiffness = 700;
        epsilon = 0.0001;
      };
      window-close.kind.spring = {
        damping-ratio = 1.0;
        stiffness = 800;
        epsilon = 0.0001;
      };
      window-movement.kind.spring = {
        damping-ratio = 0.9;
        stiffness = 800;
        epsilon = 0.0001;
      };
      window-resize.kind.spring = {
        damping-ratio = 0.9;
        stiffness = 800;
        epsilon = 0.0001;
      };
      horizontal-view-movement.kind.spring = {
        damping-ratio = 0.9;
        stiffness = 700;
        epsilon = 0.0001;
      };
      workspace-switch.kind.spring = {
        damping-ratio = 0.9;
        stiffness = 750;
        epsilon = 0.0001;
      };
      overview-open-close.kind.spring = {
        damping-ratio = 0.9;
        stiffness = 700;
        epsilon = 0.0001;
      };
      config-notification-open-close.kind.spring = {
        damping-ratio = 0.8;
        stiffness = 800;
        epsilon = 0.0001;
      };
      exit-confirmation-open-close.kind.spring = {
        damping-ratio = 0.8;
        stiffness = 800;
        epsilon = 0.0001;
      };
      recent-windows-close.kind.spring = {
        damping-ratio = 0.9;
        stiffness = 800;
        epsilon = 0.0001;
      };
      screenshot-ui-open.kind.easing = {
        duration-ms = 300;
        curve = "ease-out-expo";
      };
    };
    # DMS used to emit these into dms/layout.kdl; that include is gone, so the
    # rounded border-only tile look is owned here.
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
      backdrop-color = "#808080"; # neutral gray, not the near-white surface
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
        max-scroll-amount = "0%";
      };
      warp-mouse-to-focus.enable = true;
    };
  };
  # no spawn-at-startup: systemd owns DMS.
}