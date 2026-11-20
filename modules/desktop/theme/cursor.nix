{ ... }:
{
  flake.aspects.cursor.homeManager = { pkgs, config, lib, ... }:

    let
      # The cursor is wallpaper-owned: DMS runs its Matugen pipeline, our
      # template maps the generated primary to the closest Material Bibata
      # palette, and the hook below applies it. DMS's own cursorSettings only
      # feeds DMS's Qt cursors, so it must not name a theme (see
      # config/dms/settings.json). The pipeline the hook joins is assembled in
      # desktop/theme/matugen.nix.
      dms = builtins.fromJSON (builtins.readFile ../../../config/dms/settings.json);

      # themes.json (vendored from the pinned upstream revision below) is both
      # the matcher's palette list and the set of themes installed here, so the
      # two cannot drift apart.
      themesFile = ../../../config/matugen/themes.json;
      themes = builtins.attrNames (builtins.fromJSON (builtins.readFile themesFile));

      # Matugen template input: the generated primary becomes color13 for the
      # matcher, plus the light/dark mode. Declared here so the template has no
      # separate file that could drift from its only consumer below.
      cursorTemplate = (pkgs.formats.json { }).generate "matugen-cursors.json" {
        colors.color13 = "{{colors.primary.default.hex}}";
        mode = "{{mode}}";
      };

      cursorPackage = pkgs.callPackage ../../../pkgs/material-bibata-cursor.nix { };

      # Both Xcursor search roots get the same themes, so one mapper feeds both.
      byCursorRoot = root:
        lib.listToAttrs (map (name: {
          name = "${root}/Bibata-Material-${name}";
          value.source = "${cursorPackage}/share/icons/Bibata-Material-${name}";
        }) themes);

      # Upstream hook and matcher, pinned to the revision whose docs/MATUGEN.md
      # this follows. The v1.5.0 release tag predates mode-aware matching and
      # the niri include, so the tag's own scripts are not enough.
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
        runtimeInputs = [ pkgs.coreutils pkgs.glib pkgs.python3 ];
        text = ''
          # Upstream resolves themes.json and color_match.py from its own
          # directory and also sets the GTK (gsettings) and XCursor fallback
          # (~/.icons/default) themes. Invoke the copy in XDG_CONFIG_HOME so
          # those resolve to the vendored files, through bash because store
          # files are not executable.
          script="''${XDG_CONFIG_HOME:-$HOME/.config}/matugen/post-hook-scripts/cursor_matugen.sh"
          export BIBATA_MATUGEN_COLORS_FILE="''${XDG_CONFIG_HOME:-$HOME/.config}/colors.json"
          output="$("${pkgs.bash}/bin/bash" "$script")"
          printf '%s\n' "$output"

          theme=""
          while IFS= read -r line; do
            case "$line" in
              "Matched cursor theme: "*) theme="''${line#Matched cursor theme: }" ;;
            esac
          done <<< "$output"

          if [ -z "$theme" ]; then
            echo "cursor-matugen: upstream hook reported no matched theme" >&2
            exit 1
          fi

          size="''${XCURSOR_SIZE:-24}"
          case "$size" in
            "" | *[!0-9]*) size=24 ;;
          esac

          niri_dir="''${XDG_CONFIG_HOME:-$HOME/.config}/niri"
          target="$niri_dir/cursor-theme.kdl"
          mkdir -p "$niri_dir"

          tmp="$(mktemp "$target.XXXXXX")"
          printf 'cursor {\n    xcursor-theme "%s"\n    xcursor-size %s\n}\n' \
            "$theme" "$size" > "$tmp"

          # Nothing to do when the wallpaper keeps the same palette.
          if [ -f "$target" ] && cmp -s "$tmp" "$target"; then
            rm -f "$tmp"
            exit 0
          fi
          mv -f "$tmp" "$target"

          if command -v niri >/dev/null 2>&1; then
            niri msg action load-config-file >/dev/null 2>&1 ||
              echo "cursor-matugen: niri reload failed; theme applies on next config load" >&2
          fi
        '';
      };
    in
    {
      # Installed under both Xcursor search roots. ~/.icons is the legacy path
      # some toolkits still use and is also where the hook writes
      # default/index.theme, so that directory itself is never linked to the
      # store.
      home.file = byCursorRoot ".icons";
      xdg.dataFile = byCursorRoot "icons";

      # DMS sizes its own cursors from the same setting and passes it to
      # children; the hook reuses it, so cursor size keeps a single source.
      home.sessionVariables.XCURSOR_SIZE = toString dms.cursorSettings.size;

      # niri fails to load its config when an include is missing, and this file
      # only appears on the first Matugen run, so seed a size-only version
      # during activation. The hook replaces it with theme + size on the first
      # wallpaper.
      home.activation.cursorThemeSeed = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        cursor_theme_file="${config.xdg.configHome}/niri/cursor-theme.kdl"
        if [[ ! -e "$cursor_theme_file" ]]; then
          run mkdir -p "$(dirname "$cursor_theme_file")"
          printf 'cursor {\n    xcursor-size %s\n}\n' "${toString dms.cursorSettings.size}" |
            run tee "$cursor_theme_file" >/dev/null
        fi
      '';

      # The cursor template runs first: every hook reads the colors.json it
      # writes, so the chain is anchored on it (desktop/theme/matugen.nix).
      theming.matugen = {
        hookTemplate = "cursor";
        templates.cursor = {
          input = cursorTemplate;
          output = "${config.xdg.configHome}/colors.json";
        };
        hooks = [ { order = 20; package = cursorHook; } ];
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
