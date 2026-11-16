{ ... }:
{
  flake.aspects.btop.homeManager = { ... }: {
    programs.btop = {
      enable = true;
      settings = {
        update_ms = 1000;
        color_theme = "Default";
        truecolor = true;
        theme_background = false;
        graph_symbol = "braille";
        shown_boxes = "cpu mem net proc";
        rounded_corners = true;
      };
    };
  };
}
