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
      backdrop-color = "#1e1e2e";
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