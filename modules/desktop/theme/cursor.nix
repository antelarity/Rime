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
      # The cursor is wallpaper-owned: DMS runs its Matugen pipeline, our
      # template maps the generated primary to the closest Material Bibata
      # palette, and the hook below applies it. DMS's own cursorSettings only
      # feeds DMS's Qt cursors, so it must not name a theme (see
      # desktop/shell/dms.nix). The pipeline the hook joins is assembled in
      # desktop/theme/matugen.nix.
      dms = config.programs.dank-material-shell.settings;

      # The palette data (vendored from the pinned upstream revision below) is
      # both the matcher's palette list and the set of themes installed here, so
      # the two cannot drift apart.
      themesData = {
        Classic = {
          label = "Classic";
          body = "#000000";
          primary = "#ffffff";
          watch = "#000000";
        };
        Ice-Blue = {
          label = "Ice Blue";
          body = "#1a333d";
          primary = "#a8cbe2";
          watch = "#001e27";
        };
        Sky-Blue = {
          label = "Sky Blue";
          body = "#0e3251";
          primary = "#8dcdff";
          watch = "#001d3a";
        };
        Deep-Blue = {
          label = "Deep Blue";
          body = "#003340";
          primary = "#00b4d8";
          watch = "#001f2b";
        };
        Soft-Blue = {
          label = "Soft Blue";
          body = "#353f61";
          primary = "#b2c5ff";
          watch = "#152241";
        };
        Mint = {
          label = "Mint";
          body = "#00382f";
          primary = "#65dac4";
          watch = "#00221a";
        };
        Seafoam = {
          label = "Seafoam";
          body = "#003730";
          primary = "#85dfcf";
          watch = "#00221b";
        };
        Teal = {
          label = "Teal";
          body = "#002020";
          primary = "#009797";
          watch = "#001716";
        };
        Peach = {
          label = "Peach";
          body = "#4e2a1f";
          primary = "#ffb59a";
          watch = "#341300";
        };
        Apricot = {
          label = "Apricot";
          body = "#4e2e1d";
          primary = "#ffc9a8";
          watch = "#331600";
        };
        Sunset = {
          label = "Sunset";
          body = "#4e2b14";
          primary = "#ffb785";
          watch = "#351400";
        };
        Blush = {
          label = "Blush";
          body = "#4e2a27";
          primary = "#ffb4a8";
          watch = "#341311";
        };
        Salmon = {
          label = "Salmon";
          body = "#532226";
          primary = "#fa8072";
          watch = "#390b11";
        };
        Pink-Pastel = {
          label = "Pink Pastel";
          body = "#502334";
          primary = "#ffb0cb";
          watch = "#370c1e";
        };
        Pink-Rose = {
          label = "Pink Rose";
          body = "#502a3d";
          primary = "#ffbade";
          watch = "#351124";
        };
        Lilac = {
          label = "Lilac";
          body = "#373151";
          primary = "#ccbeff";
          watch = "#1e1a37";
        };
        Violet = {
          label = "Violet";
          body = "#402848";
          primary = "#edb8ff";
          watch = "#291331";
        };
        Sage = {
          label = "Sage";
          body = "#354a23";
          primary = "#c7f69a";
          watch = "#162a00";
        };
        Lime = {
          label = "Lime";
          body = "#3c4a30";
          primary = "#d5f6b8";
          watch = "#1c2911";
        };
        Moss = {
          label = "Moss";
          body = "#232208";
          primary = "#98971a";
          watch = "#181500";
        };
        Sand = {
          label = "Sand";
          body = "#3d352f";
          primary = "#d7c4b6";
          watch = "#241d17";
        };
        Beige = {
          label = "Beige";
          body = "#4a4232";
          primary = "#f5e6ca";
          watch = "#2a2315";
        };
        Brown = {
          label = "Brown";
          body = "#392312";
          primary = "#cb824d";
          watch = "#281300";
        };
        Cloud = {
          label = "Cloud";
          body = "#2e3138";
          primary = "#abb2bf";
          watch = "#191c22";
        };
        Grey = {
          label = "Grey";
          body = "#35373c";
          primary = "#c7ccd6";
          watch = "#1d1f23";
        };
        Slate = {
          label = "Slate";
          body = "#1f262b";
          primary = "#7f93a5";
          watch = "#10171c";
        };
        Noir = {
          label = "Noir";
          body = "#1a1a1a";
          primary = "#8c8c8c";
          watch = "#101010";
        };
        Midnight = {
          label = "Midnight";
          body = "#080a07";
          primary = "#6d8c5a";
          watch = "#000000";
        };
        Charcoal = {
          label = "Charcoal";
          body = "#0f1519";
          primary = "#6790a4";
          watch = "#000d12";
        };
        Ice-Blue-Light = {
          label = "Ice Blue Light";
          body = "#e0eaf1";
          primary = "#126ba6";
          watch = "#f3f5f6";
        };
        Sky-Blue-Light = {
          label = "Sky Blue Light";
          body = "#dfeaf3";
          primary = "#1557bd";
          watch = "#f3f5f6";
        };
        Deep-Blue-Light = {
          label = "Deep Blue Light";
          body = "#d9edf0";
          primary = "#037086";
          watch = "#f3f6f6";
        };
        Soft-Blue-Light = {
          label = "Soft Blue Light";
          body = "#e0e5f3";
          primary = "#0531b9";
          watch = "#f3f4f6";
        };
        Mint-Light = {
          label = "Mint Light";
          body = "#def0ed";
          primary = "#0a6e5a";
          watch = "#f3f6f6";
        };
        Seafoam-Light = {
          label = "Seafoam Light";
          body = "#dff1ee";
          primary = "#0b6b7a";
          watch = "#f3f6f6";
        };
        Teal-Light = {
          label = "Teal Light";
          body = "#d6efef";
          primary = "#036f6f";
          watch = "#f3f6f6";
        };
        Peach-Light = {
          label = "Peach Light";
          body = "#f3e4df";
          primary = "#b63405";
          watch = "#f6f4f3";
        };
        Apricot-Light = {
          label = "Apricot Light";
          body = "#f3e7e0";
          primary = "#ae4504";
          watch = "#f6f4f3";
        };
        Sunset-Light = {
          label = "Sunset Light";
          body = "#f3e7de";
          primary = "#a63a00";
          watch = "#f6f5f3";
        };
        Blush-Light = {
          label = "Blush Light";
          body = "#f3e2e0";
          primary = "#b81d05";
          watch = "#f6f4f3";
        };
        Salmon-Light = {
          label = "Salmon Light";
          body = "#f2e0de";
          primary = "#a0131c";
          watch = "#f6f4f3";
        };
        Pink-Pastel-Light = {
          label = "Pink Pastel Light";
          body = "#f3e0e6";
          primary = "#b90542";
          watch = "#f6f3f4";
        };
        Pink-Rose-Light = {
          label = "Pink Rose Light";
          body = "#f3e0ea";
          primary = "#ba0563";
          watch = "#f6f3f5";
        };
        Lilac-Light = {
          label = "Lilac Light";
          body = "#e4e0f3";
          primary = "#2c05bb";
          watch = "#f4f3f6";
        };
        Violet-Light = {
          label = "Violet Light";
          body = "#eee0f3";
          primary = "#8c05ba";
          watch = "#f6f3f6";
        };
        Sage-Light = {
          label = "Sage Light";
          body = "#e9f2df";
          primary = "#3d7606";
          watch = "#f5f6f3";
        };
        Lime-Light = {
          label = "Lime Light";
          body = "#eef3d9";
          primary = "#5a7500";
          watch = "#f5f6f3";
        };
        Moss-Light = {
          label = "Moss Light";
          body = "#efefd9";
          primary = "#676608";
          watch = "#f6f6f3";
        };
        Sand-Light = {
          label = "Sand Light";
          body = "#f0e8e1";
          primary = "#a05218";
          watch = "#f6f5f3";
        };
        Beige-Light = {
          label = "Beige Light";
          body = "#f2ece1";
          primary = "#8c5f0b";
          watch = "#f6f5f3";
        };
        Brown-Light = {
          label = "Brown Light";
          body = "#f0e5dd";
          primary = "#97490f";
          watch = "#f6f5f3";
        };
        Cloud-Light = {
          label = "Cloud Light";
          body = "#e1e6ef";
          primary = "#2f3a4d";
          watch = "#f3f4f6";
        };
        Grey-Light = {
          label = "Grey Light";
          body = "#e2e7f0";
          primary = "#40444a";
          watch = "#f3f4f6";
        };
        Slate-Light = {
          label = "Slate Light";
          body = "#dde6ee";
          primary = "#2e4052";
          watch = "#f3f5f6";
        };
        Noir-Light = {
          label = "Noir Light";
          body = "#ebebeb";
          primary = "#4c4c4c";
          watch = "#f7f7f7";
        };
        Midnight-Light = {
          label = "Midnight Light";
          body = "#e3eedc";
          primary = "#226d1e";
          watch = "#f4f6f3";
        };
        Charcoal-Light = {
          label = "Charcoal Light";
          body = "#dee8ee";
          primary = "#18608f";
          watch = "#f3f5f6";
        };
      };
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
      cursorPackage =
        let
          version = "1.5.0";
          base = "https://github.com/SakibShahariar/material-bibata-cursor/releases/download/v${version}";
        in
        pkgs.stdenvNoCC.mkDerivation {
          pname = "material-bibata-cursor";
          inherit version;

          srcs = [
            # 28 dark themes + the original Classic.
            (pkgs.fetchurl {
              name = "bibata-material-dark-${version}.tar.gz";
              url = "${base}/bibata-material-dark-v${version}.tar.gz";
              hash = "sha256-igz93WB4fGWgeM5JS1cIwdaPPldhGP3gcBlJ7bQMugQ=";
            })
            # 28 -Light themes.
            (pkgs.fetchurl {
              name = "bibata-material-light-${version}.tar.gz";
              url = "${base}/bibata-material-light-v${version}.tar.gz";
              hash = "sha256-245BAlvlKr0hHeZIXLErQRBY996BEha8D0lcewShNks=";
            })
          ];

          dontUnpack = true;

          installPhase = ''
            runHook preInstall

            mkdir -p $out/share/icons
            install -d "$out/share/doc/material-bibata-cursor"

            for archive in $srcs; do
              unpacked=$(mktemp -d)
              tar -xzf "$archive" -C "$unpacked"

              # Each archive carries one wrapper directory holding the theme folders.
              for theme in "$unpacked"/*/Bibata-Material-*; do
                if [ ! -d "$theme" ]; then
                  continue
                fi
                name=$(basename "$theme")
                cp -r "$theme" "$out/share/icons/$name"
                # niri has no Hyprcursor support and the `cursors_scalable` SVGs are a
                # third copy of the same artwork, so both are dropped.
                rm -rf "$out/share/icons/$name/hyprcursors" \
                       "$out/share/icons/$name/cursors_scalable"
              done

              # The compiled artwork is GPL-3.0-or-later, so ship the license and
              # upstream attribution that the archive documents.
              for doc in "$unpacked"/*/LICENSE "$unpacked"/*/CREDITS.txt; do
                if [ -f "$doc" ]; then
                  cp "$doc" "$out/share/doc/material-bibata-cursor/"
                fi
              done

              rm -rf "$unpacked"
            done

            runHook postInstall
          '';

          meta = {
            description = "Material Design 3 recolors of Bibata cursors, prebuilt (57 themes)";
            homepage = "https://github.com/SakibShahariar/material-bibata-cursor";
            # The compiled themes are derivative of Bibata, which is GPL-3.0-or-later;
            # upstream's build scripts and themes.json are MIT.
            license = lib.licenses.gpl3Plus;
            platforms = lib.platforms.linux;
          };
        };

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
