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
      # The cursor is wallpaper-owned: the shell runs its Matugen pipeline, our
      # template maps the generated primary to the closest Material Bibata
      # palette, and the hook below applies it. The shell's cursor settings only
      # size its own Qt cursors, so they must not name a theme (see
      # desktop/shell/dms.nix). The pipeline the hook joins is assembled in
      # desktop/theme/matugen.nix.
      cursorSize = config.shell.cursorSize;

      # The palette data (vendored from the pinned upstream revision below) is
      # both the matcher's palette list and the set of themes installed here, so
      # the two cannot drift apart.
      themesData = import ./_themes.nix;
      themesFile = (pkgs.formats.json { }).generate "themes.json" themesData;
      themes = builtins.attrNames themesData;

      # Matugen template input: the generated primary becomes color13 for the
      # matcher, plus the light/dark mode. Declared here so the template has no
      # separate file that could drift from its only consumer below.
      cursorTemplate = (pkgs.formats.json { }).generate "matugen-cursors.json" {
        colors.color13 = "{{colors.primary.default.hex}}";
        mode = "{{mode}}";
      };

      # Upstream ships prebuilt archives. Building from source needs Python,
      # librsvg and xcursorgen and only reproduces the same 19-size Xcursor
      # ladder, so fetch the release archives instead.
      #
      # Only the Xcursor trees are installed. niri has no Hyprcursor support, and
      # the `cursors_scalable` SVGs are a third copy of the same artwork, so
      # dropping both keeps the closure to roughly a third of the archives.
      cursorPackage = import ./_package.nix { inherit pkgs lib; };

      # Both Xcursor search roots get the same themes, so one mapper feeds both.
      byCursorRoot =
        root:
        lib.listToAttrs (
          map (name: {
            name = "${root}/Bibata-Material-${name}";
            value.source = "${cursorPackage}/share/icons/Bibata-Material-${name}";
          }) themes
        );

      # Upstream hook and matcher, pinned past the v1.5.0 tag: it predates
      # mode-aware matching and the niri include.
      upstream = pkgs.fetchFromGitHub {
        owner = "SakibShahariar";
        repo = "material-bibata-cursor";
        rev = "248743b8d5fd5fea756ef3ff601af5b7160fea88";
        hash = "sha256-v6Xl0oTaTuhPpnH5mxp9iIRCJl8Wbnr+N72haIQB78s=";
      };

      # Upstream only rewrites cursor-theme.kdl when the include sits in the
      # main config.kdl (ours is in the generated hm.kdl), and niri does not
      # watch included files. So run its hook, write the include ourselves,
      # then ask niri to reload. Size comes from XCURSOR_SIZE, which mirrors the
      # DMS setting.
      cursorHook = pkgs.writeShellApplication {
        name = "cursor-matugen";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.glib
          pkgs.python3
        ];
        text =
          builtins.replaceStrings
            [ "@bash@" "@paletteFile@" ]
            [ "${pkgs.bash}/bin/bash" config.theming.matugen.paletteFile ]
            (builtins.readFile ./cursor-hook.sh);
      };
    in
    {
      # Installed under both Xcursor search roots. ~/.icons is the legacy path
      # some toolkits still use and is also where the hook writes
      # default/index.theme, so that directory itself is never linked to the
      # store.
      home.file = byCursorRoot ".icons";
      xdg.dataFile = byCursorRoot "icons";

      # The shell sizes its own cursors from the same setting and passes it to
      # children; the hook reuses it, so cursor size keeps a single source.
      home.sessionVariables.XCURSOR_SIZE = toString cursorSize;

      # niri fails to load its config when an include is missing, and this file
      # only appears on the first Matugen run, so seed a size-only version
      # during activation. The hook replaces it with theme + size on the first
      # wallpaper.
      home.activation.cursorThemeSeed = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        cursor_theme_file="${config.xdg.configHome}/niri/cursor-theme.kdl"
        if [[ ! -e "$cursor_theme_file" ]]; then
          run mkdir -p "$(dirname "$cursor_theme_file")"
          printf 'cursor {\n    xcursor-size %s\n}\n' "${toString cursorSize}" |
            run tee "$cursor_theme_file" >/dev/null
        fi
      '';

      # The cursor template runs first: every hook reads the colors.json it
      # writes, so the chain is anchored on it (desktop/theme/matugen.nix).
      theming.matugen = {
        hookTemplate = "cursor";
        templates.cursor = {
          input = cursorTemplate;
          output = config.theming.matugen.paletteFile;
        };
        hooks = [
          {
            order = 20;
            package = cursorHook;
          }
        ];
      };

      xdg.configFile = {
        # The upstream script resolves themes.json and color_match.py next to
        # itself, so all three live here; themes.json is the vendored copy
        # above.
        "matugen/post-hook-scripts/cursor_matugen.sh".source = "${upstream}/scripts/cursor_matugen.sh";
        "matugen/post-hook-scripts/themes.json".source = themesFile;
        "matugen/post-hook-scripts/color_match.py".source = "${upstream}/scripts/color_match.py";
      };
    };
}
