{ ... }:
{
  den.aspects.tools.btop.homeManager = { ... }: {
    programs.btop = {
      enable = true;
      settings = {
        update_ms = 1000;
        truecolor = true;
        graph_symbol = "braille";
        shown_boxes = "cpu mem net proc";
        rounded_corners = true;
      };
    };
  };
}
