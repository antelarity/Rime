{ config, ... }:
let
  # Build a Zed theme family from one palette's base anchors. Only fields we
  # are certain about are emitted; Zed fills the rest from its defaults.
  mkTheme = name: appearance: base: {
    "$schema" = "https://zed.dev/schema/themes/v0.2.0.json";
    name = name;
    author = "rime";
    themes = [
      {
        inherit name appearance;
        style = {
          background = base.bg;
          text = base.fg;
          border = base.muted;

          "text.muted" = base.muted;
          "text.accent" = base.accent;

          "editor.background" = base.bg;
          "editor.foreground" = base.fg;
          "editor.gutter.background" = base.bg;
          "editor.line_number" = base.muted;
          "editor.active_line_number" = base.fg;
          "editor.active_line.background" = base.surface;
          "editor.document_highlight.read_background" = base.surface;
          "editor.document_highlight.write_background" = base.surface;

          "surface.background" = base.surface;
          "panel.background" = base.surface;
          "status_bar.background" = base.surface;
          "title_bar.background" = base.surface;
          "title_bar.inactive_background" = base.bg;
          "toolbar.background" = base.surface;

          "tab_bar.background" = base.surface;
          "tab.active_background" = base.bg;
          "tab.inactive_background" = base.surface;

          "element.background" = base.surface;
          "element.hover" = base.surface;
          "element.active" = base.surface;
          "element.selected" = base.surface;
          "ghost_element.hover" = base.surface;
          "ghost_element.selected" = base.surface;

          "border.variant" = base.surface;
          "border.focused" = base.accent;
          "border.selected" = base.accent;

          "scrollbar.thumb.background" = base.muted;
          "scrollbar.track.background" = base.bg;

          accents = [
            base.accent
            base.fg
            base.muted
            base.surface
            base.bg
          ];
          players = [
            {
              cursor = base.accent;
              selection = base.surface;
              background = base.accent;
            }
          ];
        };
      }
    ];
  };
in
{
  # Zed only reads local themes; it never rewrites these files, so managing
  # them read-only through HM is safe.
  xdg.configFile."zed/themes/rime-dark.json".text = builtins.toJSON (
    mkTheme "Rime Dark" "dark" config.rime.theme.palette.dark.base
  );
  xdg.configFile."zed/themes/rime-light.json".text = builtins.toJSON (
    mkTheme "Rime Light" "light" config.rime.theme.palette.light.base
  );
}
