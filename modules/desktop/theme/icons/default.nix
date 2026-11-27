{ ... }:
{
  # Papirus ships one theme per brightness (Papirus-Dark / Papirus-Light) whose
  # folder and home icons are symlinks to a coloured variant, defaulting to blue.
  # The store theme is read-only, so a writeable symlink farm of each brightness
  # is laid down in the user's icon dirs during activation. A Matugen hook then
  # repoints the farm's base links at the folder colour nearest the palette's
  # primary, and the stable "Papirus-Matugen" name follows the chosen
  # brightness. GTK reads the name from settings.ini, and DMS and qt6ct are told
  # to use it too, so the whole desktop follows the wallpaper without per-app
  # configuration. Only folder/user icons are tinted; Papirus has no full-theme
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

      pickVariant = pkgs.writeText "papirus-variant.py" (builtins.readFile ./icons-pick-variant.py);
      retint = pkgs.writeText "papirus-retint.py" (builtins.readFile ./icons-retint.py);

      # Builds the writable symlink farm; used from activation, where the home
      # profile's PATH is not yet present, so it carries its own interpreter.
      farmBuilder = pkgs.writeShellApplication {
        name = "papirus-farm";
        runtimeInputs = [ pkgs.python3 ];
        text = ''python3 ${./icons-farm.py} "$1" "$2"'';
      };

      papirusHook = pkgs.writeShellApplication {
        name = "papirus-matugen";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.python3
        ];
        text =
          builtins.replaceStrings
            [ "@pickVariant@" "@retint@" "@papirusIcons@" ]
            [ "${pickVariant}" "${retint}" "${papirusIcons}" ]
            (builtins.readFile ./icons-hook.sh);
      };
    in
    {
      # gsettings-desktop-schemas makes org.gnome.desktop.interface resolvable:
      # without it `gsettings` reports "No schemas installed" and any GNOME-aware
      # app falls back to its built-in default instead of the Matugen theme.
      home.packages = [
        papirus
        pkgs.gsettings-desktop-schemas
      ];

      gtk.iconTheme.name = "Papirus-Matugen";

      # Build a symlink farm per brightness so the folder links can be rewritten
      # later. Matugen has not run yet on a fresh install, and settings.ini must
      # never name a missing theme, so seed the stable name to the dark farm; the
      # hook swaps it for the matched brightness on the first palette.
      home.activation.papirusIconSeed = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        for root in "${config.xdg.dataHome}/icons" "$HOME/.icons"; do
          for mode in dark light; do
            case "$mode" in
              dark) src="${papirusIcons}/Papirus-Dark" ;;
              *) src="${papirusIcons}/Papirus-Light" ;;
            esac
            ov="$root/Papirus-Matugen-$mode"
            # (Re)build only when missing or the source store path moved.
            if [ ! -f "$ov/.source" ] || [ "$(cat "$ov/.source")" != "$src" ]; then
              run ${farmBuilder}/bin/papirus-farm "$src" "$ov"
              printf '%s\n' "$src" > "$ov/.source"
            fi
          done
          link="$root/Papirus-Matugen"
          if [ ! -L "$link" ] || [ ! -e "$link" ]; then
            run ln -sfn "$root/Papirus-Matugen-dark" "$link"
          fi
        done
      '';

      # Anchored on the cursor template like every other hook; order 30 keeps it
      # behind the browser (10) and cursor (20) steps so a failure there cannot
      # leave the icon links stale.
      theming.matugen.hooks = [
        {
          order = 30;
          package = papirusHook;
        }
      ];
    };
}
