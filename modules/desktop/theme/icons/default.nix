{ ... }:
{
  # Tela ships 15 accent colors x 3 brightness flavours (plain/light/dark). The
  # stable "Tela-Matugen" name points at one of them; a Matugen hook repoints it
  # to the variant whose accent is nearest the palette's primary. GTK reads the
  # name from settings.ini and DMS probes that same file when its own icon-theme
  # setting is "System Default", so the shell and toolkits follow the wallpaper
  # without any per-app configuration.
  den.aspects.icons.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      tela = pkgs.tela-icon-theme;
      telaIcons = "${tela}/share/icons";

      # Accents as tinted by upstream's install.sh; names match its directory
      # suffixes, with "standard" being the unsuffixed Tela.
      pickVariant = pkgs.writeText "tela-variant.py" (builtins.readFile ./icons-pick-variant.py);

      telaHook = pkgs.writeShellApplication {
        name = "tela-matugen";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.python3
        ];
        text =
          builtins.replaceStrings [ "@pickVariant@" "@telaIcons@" ] [ "${pickVariant}" "${telaIcons}" ]
            (builtins.readFile ./icons-hook.sh);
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
