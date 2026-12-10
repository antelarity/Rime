{ ... }:
{
  den.aspects.cursor.homeManager =
    {
      pkgs,
      config,
      lib,
      ...
    }:

    let
      # Mode-agnostic cursor: one static theme and size, shared by every
      # consumer. The palette pipeline no longer picks the theme.
      cursor = config.rime.theme.cursor;

      # Upstream ships prebuilt archives. Building from source needs Python,
      # librsvg and xcursorgen and only reproduces the same 19-size Xcursor
      # ladder, so fetch the release archives instead.
      cursorPackage = import ./_package.nix { inherit pkgs lib; };
    in
    {
      home.pointerCursor = {
        name = cursor.name;
        size = cursor.size;
        package = cursorPackage;
        gtk.enable = true;
        x11.enable = true;
      };

      # The shell sizes its own cursors from this variable and passes it to
      # children, so cursor size keeps a single source.
      home.sessionVariables.XCURSOR_SIZE = toString cursor.size;

      # niri fails to load its config when an include is missing, so emit the
      # static cursor section during activation. desktop/shell/_niri-settings.nix
      # includes this file.
      home.activation.cursorThemeSeed = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        cursor_theme_file="${config.xdg.configHome}/niri/cursor-theme.kdl"
        run mkdir -p "$(dirname "$cursor_theme_file")"
        printf 'cursor {\n    xcursor-theme %s\n    xcursor-size %s\n}\n' \
          "${cursor.name}" "${toString cursor.size}" |
          run tee "$cursor_theme_file" >/dev/null
      '';
    };
}
