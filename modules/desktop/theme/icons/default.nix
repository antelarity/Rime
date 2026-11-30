{ ... }:
{
  # Papirus ships one theme per brightness (Papirus-Dark / Papirus-Light) and
  # one real file per folder/user colour. Instead of copying the whole theme
  # into a writable farm (300k+ entries, no icon-theme.cache, ~15s per icon
  # lookup), this lays down a tiny overlay theme that inherits Papirus and only
  # overrides the folder links. GTK, the shell, and qt6ct all read the stable
  # name (theming.iconTheme.name); a Matugen hook repoints the links at the
  # colour nearest the palette's primary each wallpaper, exactly like the
  # cursor aspect. Only folder/home icons are tinted; Papirus has no full-theme
  # recolour.
  den.aspects.icons.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      papirus = pkgs.papirus-icon-theme;
      papirusIcons = "${papirus}/share/icons";

      # One tool owns both phases: `seed` builds the overlay during activation,
      # and the bare invocation (what Matugen runs each wallpaper) repoints it.
      papirusHook = pkgs.writeShellApplication {
        name = "papirus-matugen";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.gnused
          pkgs.jq
          pkgs.gawk
        ];
        text =
          builtins.replaceStrings
            [ "@papirusIcons@" "@iconName@" "@paletteFile@" ]
            [ papirusIcons config.theming.iconTheme.name config.theming.matugen.paletteFile ]
            (builtins.readFile ./icons-hook.sh);
      };
    in
    {
      options.theming.iconTheme.name = lib.mkOption {
        type = lib.types.str;
        default = "Papirus-Matugen";
        description = ''
          Stable icon-theme name the Matugen hook recolours per wallpaper. GTK,
          the shell, and qt6ct all read this instead of a literal.
        '';
      };

      config = {
        # gsettings-desktop-schemas makes org.gnome.desktop.interface resolvable:
        # without it `gsettings` reports "No schemas installed" and any GNOME-aware
        # app falls back to its built-in default instead of the Matugen theme.
        home.packages = [
          papirus
          pkgs.gsettings-desktop-schemas
        ];

        gtk.iconTheme.name = config.theming.iconTheme.name;

        # The overlay is a real directory (not a link) so its index.theme can be
        # rewritten in place. It inherits Papirus, keeping Papirus's
        # icon-theme.cache valid, and only the folder links are ours to repoint.
        # Matugen has not run yet on a fresh install, so seed it to dark/blue;
        # rebuild only when the Papirus store path moves. `-L` re-seeds over the
        # old implementation's symlink (a 300k-file farm, the 15s regression).
        home.activation.papirusIconSeed = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          ov="${config.xdg.dataHome}/icons/${config.theming.iconTheme.name}"
          src="${papirusIcons}/Papirus"
          if [ -L "$ov" ] || [ ! -f "$ov/.source" ] || [ "$(cat "$ov/.source")" != "$src" ]; then
            run ${papirusHook}/bin/papirus-matugen seed "$ov"
          fi
          # Farms left behind by the old implementation; safe, known names.
          run rm -rf \
            "${config.xdg.dataHome}/icons/${config.theming.iconTheme.name}-dark" \
            "${config.xdg.dataHome}/icons/${config.theming.iconTheme.name}-light" \
            "$HOME/.icons/${config.theming.iconTheme.name}" \
            "$HOME/.icons/${config.theming.iconTheme.name}-dark" \
            "$HOME/.icons/${config.theming.iconTheme.name}-light"
        '';

        # Order 30 keeps it behind the cursor (20) step whose template writes the
        # colors.json this hook reads.
        theming.matugen.hooks = [
          {
            order = 30;
            package = papirusHook;
          }
        ];
      };
    };
}
