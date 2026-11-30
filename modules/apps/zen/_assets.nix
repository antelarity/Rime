{ pkgs, config }:
let
  configHome = config.xdg.configHome;
  cacheHome = config.xdg.cacheHome;

  # Where the installed shell keeps its wallpaper palette. Null when no shell
  # provides one: the import line disappears and Zen keeps its own colours.
  palette = config.shell.palette.zen;
  paletteImport = if palette == null then "" else ''@import url("file://${palette}");'';

  substitutePalette =
    builtins.replaceStrings
      [ "@configHome@" "@shellPaletteImport@" ]
      [
        configHome
        paletteImport
      ];

  # Zen tints pages itself: a Boost carries HSL knobs (dotAngleDeg/saturation/
  # brightness) that its own colour-boost engine applies per domain. The script
  # only keeps those knobs in sync with Matugen's primary — no CSS, no actors.
  # Its source is a real .js file; the XDG paths it needs are substituted in.
  matugenBoosts = pkgs.writeText "matugen-boosts.uc.js" (
    builtins.replaceStrings
      [ "@configHome@" "@cacheHome@" "@shellZenCss@" ]
      [
        configHome
        cacheHome
        (if palette == null then "" else palette)
      ]
      (builtins.readFile ./matugen-boosts.js)
  );

  # Zen parses its chrome sheet only at startup, so nudge the matugen-boosts
  # bridge (which owns this socket) to re-read the palette. No socket means Zen
  # is not running: stay a silent no-op, never fail Matugen.
  reloadPalette = pkgs.writeShellApplication {
    name = "matugen-zen";
    runtimeInputs = [ pkgs.netcat ];
    text = ''
      sock="${cacheHome}/matugen-boosts-zen.sock"
      [ -S "$sock" ] || exit 0
      printf x | nc -U "$sock" >/dev/null 2>&1 || true
    '';
  };

  # Zen theming entrypoint. The colours live in the shell's palette CSS, which
  # it regenerates with Matugen on every wallpaper/theme change; this file only
  # imports it, so no colour is ever duplicated here.
  userChrome = pkgs.writeText "zen-userChrome.css" (
    substitutePalette (builtins.readFile ./userChrome.css)
  );

  # userChrome.css never reaches web content, so this sheet imports the same
  # shell colours for pages: the new-tab background and a selection highlight
  # that matches the wallpaper instead of the stock blue.
  userContent = pkgs.writeText "zen-userContent.css" (
    substitutePalette (builtins.readFile ./userContent.css)
  );

  userJs = pkgs.writeText "zen-user.js" (builtins.readFile ./user.js);
in
{
  inherit
    matugenBoosts
    reloadPalette
    userChrome
    userContent
    userJs
    ;
}
