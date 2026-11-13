{ pkgs, config, lib, ... }:
let
  # The cursor is wallpaper-owned: DMS runs its Matugen pipeline, our template
  # maps the generated primary to the closest Material Bibata palette, and the
  # hook in this file applies it. DMS's own cursorSettings only feeds DMS's Qt
  # cursors, so it must not name a theme (see config/dms/settings.json).
  dms = builtins.fromJSON (builtins.readFile ../../config/dms/settings.json);

  # themes.json (vendored from the pinned upstream revision below) is both the
  # matcher's palette list and the set of themes installed here, so the two
  # cannot drift apart.
  themesFile = ../../config/matugen/themes.json;
  themes = builtins.attrNames (builtins.fromJSON (builtins.readFile themesFile));

  # Matugen template input: the generated primary becomes color13 for the
  # matcher, plus the light/dark mode. The remaining roles feed the Zen bridge
  # (zen.nix) through the same synchronously written file, so one Matugen run
  # covers cursor, fastfetch and the browser.
  cursorTemplate = (pkgs.formats.json { }).generate "matugen-cursors.json" {
    colors = {
      color13 = "{{colors.primary.default.hex}}";
      surface = "{{colors.surface.default.hex}}";
      surface_container_lowest = "{{colors.surface_container_lowest.default.hex}}";
      surface_container_highest = "{{colors.surface_container_highest.default.hex}}";
      on_surface = "{{colors.on_surface.default.hex}}";
      on_surface_variant = "{{colors.on_surface_variant.default.hex}}";
      secondary = "{{colors.secondary.default.hex}}";
      tertiary = "{{colors.tertiary.default.hex}}";
    };
    mode = "{{mode}}";
  };

  cursorPackage = pkgs.callPackage ../../pkgs/material-bibata-cursor.nix { };

  # Upstream hook and matcher, pinned to the revision whose docs/MATUGEN.md this
  # follows. The v1.5.0 release tag predates mode-aware matching and the niri
  # include, so the tag's own scripts are not enough.
  upstream = pkgs.fetchFromGitHub {
    owner = "SakibShahariar";
    repo = "material-bibata-cursor";
    rev = "248743b8d5fd5fea756ef3ff601af5b7160fea88";
    hash = "sha256-v6Xl0oTaTuhPpnH5mxp9iIRCJl8Wbnr+N72haIQB78s=";
  };

  # Upstream only rewrites cursor-theme.kdl when the include sits in the main
  # config.kdl (ours is in the generated hm.kdl), and niri does not watch
  # included files. So run its hook, write the include ourselves, then ask niri
  # to reload. Size comes from XCURSOR_SIZE, which mirrors the DMS setting.
  cursorHook = pkgs.writeShellApplication {
    name = "cursor-matugen";
    runtimeInputs = [ pkgs.coreutils pkgs.glib pkgs.jq pkgs.python3 pkgs.imagemagick ];
    text = ''
      # Upstream resolves themes.json and color_match.py from its own directory
      # and also sets the GTK (gsettings) and XCursor fallback
      # (~/.icons/default) themes. Invoke the copy in XDG_CONFIG_HOME so those
      # resolve to the vendored files, through bash because store files are
      # not executable.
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

      # Publish the palette for zen.nix's matugen-bridge.uc.js. Keys are the
      # hyphenated ones the bridge reads; colors.json is written synchronously
      # by the template above, so it already holds the current wallpaper.
      colors_json="${config.xdg.configHome}/colors.json"
      PRIMARY=$(jq -r '.colors.color13 // "#cba6f7"' "$colors_json" 2>/dev/null || echo "#cba6f7")
      zen_vars=$(jq -c '{
        bg: (.colors.surface // "#1e1e2e"),
        "bg-dark": (.colors.surface_container_lowest // "#11111b"),
        "bg-light": (.colors.surface_container_highest // "#313244"),
        fg: (.colors.on_surface // "#cdd6f4"),
        "fg-light": (.colors.on_surface_variant // "#bac2de"),
        accent: (.colors.color13 // "#cba6f7"),
        secondary: (.colors.secondary // "#89b4fa"),
        tertiary: (.colors.tertiary // "#f5c2e7")
      }' "$colors_json" 2>/dev/null) || zen_vars=""
      if [ -n "$zen_vars" ]; then
        for chrome in "$HOME"/.zen/*/chrome; do
          [ -d "$chrome" ] || continue
          f="$chrome/matugen-vars.json"
          # Skip identical writes so the bridge does not reload needlessly.
          if [ -f "$f" ] && [ "$(cat "$f")" = "$zen_vars" ]; then
            continue
          fi
          printf '%s\n' "$zen_vars" > "$f"
        done
      fi

      # Nothing to do when the wallpaper keeps the same palette.
      if [ -f "$target" ] && cmp -s "$tmp" "$target"; then
        rm -f "$tmp"
        exit 0
      fi
      mv -f "$tmp" "$target"

      # Recolour the fastfetch logo from the primary Matugen writes into
      # colors.json: it lands synchronously, whereas the generated fastfetch
      # config is still stale while the hook runs.
      images="''${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch/images"
      mkdir -p "$images"
      magick "$images/nixos-logo.webp" -colorspace gray -fill "$PRIMARY" -tint 100 -modulate 100,150 "$images/nixos-colored.png"

      if command -v niri >/dev/null 2>&1; then
        niri msg action load-config-file >/dev/null 2>&1 ||
          echo "cursor-matugen: niri reload failed; theme applies on next config load" >&2
      fi
    '';
  };
in
{
  # Installed under both Xcursor search roots. ~/.icons is the legacy path some
  # toolkits still use and is also where the hook writes default/index.theme, so
  # that directory itself is never linked to the store.
  home.file = lib.listToAttrs (
    map (name: {
      name = ".icons/Bibata-Material-${name}";
      value.source = "${cursorPackage}/share/icons/Bibata-Material-${name}";
    }) themes
  );

  xdg.dataFile = lib.listToAttrs (
    map (name: {
      name = "icons/Bibata-Material-${name}";
      value.source = "${cursorPackage}/share/icons/Bibata-Material-${name}";
    }) themes
  );

  # DMS sizes its own cursors from the same setting and passes it to children;
  # the hook reuses it, so cursor size keeps a single source.
  home.sessionVariables.XCURSOR_SIZE = toString dms.cursorSettings.size;

  # niri fails to load its config when an include is missing, and this file only
  # appears on the first Matugen run, so seed a size-only version during
  # activation. The hook replaces it with theme + size on the first wallpaper.
  home.activation.cursorThemeSeed = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    cursor_theme_file="${config.xdg.configHome}/niri/cursor-theme.kdl"
    if [[ ! -e "$cursor_theme_file" ]]; then
      run mkdir -p "$(dirname "$cursor_theme_file")"
      printf 'cursor {\n    xcursor-size %s\n}\n' "${toString dms.cursorSettings.size}" |
        run tee "$cursor_theme_file" >/dev/null
    fi
  '';

  xdg.configFile = {
    # DMS copies the [config] section and appends the [templates …] sections of
    # this file to the Matugen config it generates, so the cursor follows every
    # wallpaper change without DMS owning the cursor itself.
    "matugen/config.toml".text = ''
      [templates.cursor]
      input_path = "${cursorTemplate}"
      output_path = "${config.xdg.configHome}/colors.json"
      post_hook = "${cursorHook}/bin/cursor-matugen"

      # DMS reads this one file, so every template is registered here even
      # though the fastfetch template itself lives in apps.nix.
      [templates.fastfetch]
      input_path = "${config.xdg.configHome}/matugen/templates/fastfetch.jsonc"
      output_path = "${config.xdg.configHome}/fastfetch/config.jsonc"
    '';

    # The upstream script resolves themes.json and color_match.py next to
    # itself, so all three live here; themes.json is the vendored copy above.
    "matugen/post-hook-scripts/cursor_matugen.sh".source = "${upstream}/scripts/cursor_matugen.sh";
    "matugen/post-hook-scripts/themes.json".source = themesFile;
    "matugen/post-hook-scripts/color_match.py".source = "${upstream}/scripts/color_match.py";
  };
}
