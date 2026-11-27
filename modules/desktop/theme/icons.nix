{ ... }:
{
  # Tela ships 15 accent colors x 3 brightness flavours (plain/light/dark). The
  # stable "Tela-Matugen" name points at one of them; a Matugen hook repoints it
  # to the variant whose accent is nearest the palette's primary. GTK reads the
  # name from settings.ini and DMS probes that same file when its own icon-theme
  # setting is "System Default", so the shell and toolkits follow the wallpaper
  # without any per-app configuration.
  den.aspects.icons.homeManager =
    { config, lib, pkgs, ... }:
    let
      tela = pkgs.tela-icon-theme;
      telaIcons = "${tela}/share/icons";

      # Accents as tinted by upstream's install.sh; names match its directory
      # suffixes, with "standard" being the unsuffixed Tela.
      pickVariant = pkgs.writeText "tela-variant.py" ''
        import colorsys
        import json
        import sys

        ACCENTS = {
            "standard": "#5294e2",
            "black": "#4d4d4d",
            "blue": "#5677fc",
            "brown": "#795548",
            "green": "#66bb6a",
            "grey": "#bdbdbd",
            "orange": "#ff9800",
            "pink": "#f06292",
            "purple": "#7e57c2",
            "red": "#ef5350",
            "yellow": "#ffca28",
            "manjaro": "#16a085",
            "ubuntu": "#fb8441",
            "dracula": "#44475a",
            "nord": "#4d576a",
        }
        ACHROMATIC = {"black", "grey"}


        def hsv(value):
            value = value.lstrip("#")
            if len(value) != 6:
                raise ValueError(value)
            r, g, b = (int(value[i:i + 2], 16) / 255 for i in (0, 2, 4))
            h, s, v = colorsys.rgb_to_hsv(r, g, b)
            return h * 360.0, s, v


        def nearest(value):
            h, s, v = hsv(value)
            # A near-neutral primary has no meaningful hue; use the neutral pair.
            if s < 0.12:
                return "black" if v < 0.5 else "grey"
            best, score = "standard", None
            for name, accent in ACCENTS.items():
                if name in ACHROMATIC:
                    continue
                ah, asat, aval = hsv(accent)
                dh = abs(h - ah)
                dh = min(dh, 360.0 - dh) / 180.0
                candidate = dh + 0.5 * abs(s - asat) + 0.25 * abs(v - aval)
                if score is None or candidate < score:
                    best, score = name, candidate
            return best


        def main(path):
            with open(path, encoding="utf-8") as handle:
                palette = json.load(handle)
            mode = palette.get("mode") or "dark"
            modes = palette.get("colors") or {}
            primary = (modes.get(mode) or {}).get("primary")
            if not primary:
                primary = (modes.get("dark") or {}).get("primary")
            if not primary:
                return 1
            color = nearest(primary)
            base = "Tela" if color == "standard" else "Tela-" + color
            suffix = {"dark": "-dark", "light": "-light"}.get(mode, "")
            print(base + suffix)
            return 0


        if __name__ == "__main__":
            try:
                sys.exit(main(sys.argv[1]))
            except Exception:
                sys.exit(1)
      '';

      telaHook = pkgs.writeShellApplication {
        name = "tela-matugen";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.python3
        ];
        text = ''
          # DMS commits its palette before the template pass, so this hook always
          # sees the colours it was triggered for. Missing palette means DMS has
          # not run yet: stay a silent no-op and keep the seeded variant.
          colors="''${XDG_CACHE_HOME:-$HOME/.cache}/dms/dms-colors.json"
          [ -r "$colors" ] || exit 0

          variant="$(python3 "${pickVariant}" "$colors")" || exit 0
          [ -n "$variant" ] || exit 0

          target="${telaIcons}/$variant"
          [ -d "$target" ] || exit 0

          data_home="''${XDG_DATA_HOME:-$HOME/.local/share}"
          for root in "$data_home/icons" "$HOME/.icons"; do
            link="$root/Tela-Matugen"
            # Same artwork twice in a row: nothing to do.
            if [ -L "$link" ] && [ "$(readlink "$link")" = "$target" ]; then
              continue
            fi
            mkdir -p "$root"
            # Replace atomically: readers see either the old or the new variant.
            tmp="$link.tmp.$$"
            ln -sfn "$target" "$tmp"
            mv -Tf "$tmp" "$link"
          done
        '';
      };
    in
    {
      # The package provides every variant, so the shell's icon-theme picker can
      # still list them; only the stable name is used by default.
      # gsettings-desktop-schemas makes org.gnome.desktop.interface resolvable:
      # without it `gsettings` reports "No schemas installed" and any GNOME-aware
      # app falls back to its built-in default instead of Tela.
      home.packages = [
        tela
        pkgs.gsettings-desktop-schemas
      ];

      gtk.iconTheme.name = "Tela-Matugen";

      # Matugen has not run yet on a fresh install, and settings.ini must never
      # name a missing theme. Seed the link to the plain dark variant; the hook
      # replaces it with the matched one on the first palette.
      home.activation.telaIconSeed = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        for root in "${config.xdg.dataHome}/icons" "$HOME/.icons"; do
          link="$root/Tela-Matugen"
          if [[ -L "$link" && -e "$link" ]]; then
            continue
          fi
          run mkdir -p "$root"
          run ln -sfn "${telaIcons}/Tela-dark" "$link"
        done
      '';

      # Anchored on the cursor template like every other hook; order 30 keeps it
      # behind the browser (10) and cursor (20) steps so a failure there cannot
      # leave the icon link stale.
      theming.matugen.hooks = [
        {
          order = 30;
          package = telaHook;
        }
      ];
    };
}
