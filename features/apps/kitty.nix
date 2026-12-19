{ ... }:
{
  den.aspects.apps.kitty.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # Nihil toggles smoked glass in ~/.local/state/nihil/glass and reloads kitty with USR1.
      glass = pkgs.writeShellScript "kitty-glass" ''
        if [ "$(cat "${config.xdg.stateHome}/nihil/glass" 2> /dev/null)" = on ]; then
          echo "background_opacity 0.8"
        fi
      '';
    in
    {
      xdg.configFile = {
        "kitty/shaders/nihil-rice.pipeline".text = ''
          startgroup
          animation_start cursor-trail-move
          animation_stop cursor-trail-stop
          var bool CONNECTED true
          var int MOTION_BLUR_SAMPLES 64
          shaders cursor-trail-motion-blur
          endgroup
        '';

        "kitty/shaders/nihil-railgun.pipeline".text = ''
          startgroup
          animation_start cursor-trail-move
          animation_stop 1300
          animation_step 16
          var int MODE 0
          var float LIFETIME 0.6875
          shaders cursor-trail-default cursor-trail-particles
          endgroup
        '';
      };

      programs.kitty = {
        enable = true;

        settings = {
          confirm_os_window_close = 0;
          window_padding_width = 16;
          window_border_width = "1pt";
          window_margin_width = 4;

          cursor_shape = "block";
          cursor_blink_interval = 0;
          cursor_trail = 1;
          cursor_trail_decay = "0.35 0.85";
          cursor_trail_start_threshold = 0;
          custom_shaders = "nihil-rice nihil-railgun";

          tab_bar_style = "fade";
          tab_fade = 1;
          active_tab_font_style = "bold";
          inactive_tab_font_style = "bold";
          dynamic_background_opacity = true;
        };

        extraConfig = "geninclude ${glass}";

        keybindings = {
          "shift+insert" = "paste_from_clipboard";
          "ctrl+insert" = "copy_to_clipboard";
        };

        # Stylix sets the terminal size to 11. One zoom-out step in kitty is -2, so use 9.
        font.size = lib.mkForce 9;
      };
    };
}
