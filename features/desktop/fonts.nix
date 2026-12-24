{ den, ... }:
let
  fontName = "Nordwand Mono";
  nerdFontName = "Nerdwand Mono";
in
{
  den.aspects.desktop.fonts = {
    includes = [ den.aspects.desktop.stylix ];

    nixos =
      { pkgs, ... }:
      let
        nordwandMono = pkgs.stdenvNoCC.mkDerivation rec {
          pname = "nordwand-mono";
          version = "2.0.0";

          src = pkgs.fetchzip {
            url = "https://github.com/tywr/Nordwand-Mono/releases/download/${version}/NordwandMono-TTF.zip";
            hash = "sha256-Vm1Ifk/FmiaMge8sRgg/peUFKIfFUtRBRX8PQfyiLV0=";
            # The release archive stores the TTF files at its root.
            stripRoot = false;
          };

          dontBuild = true;

          installPhase = ''
            runHook preInstall
            install -Dm644 *.ttf -t "$out/share/fonts/truetype"
            runHook postInstall
          '';

          meta = {
            description = "Nordwand Mono, a compact neo-grotesk monospaced typeface";
            license = pkgs.lib.licenses.ofl;
            platforms = pkgs.lib.platforms.all;
          };
        };

        nerdwandMono = pkgs.stdenvNoCC.mkDerivation rec {
          pname = "nerdwand-mono";
          version = "2.0.0";

          src = pkgs.fetchzip {
            url = "https://github.com/tywr/Nordwand-Mono/releases/download/${version}/NerdwandMono-TTF.zip";
            hash = "sha256-l+k2UU3Q5/D3O7vzVbNGs6qxhnA3mVF4zgXWJMo1oGM=";
            # The release archive stores the TTF files at its root.
            stripRoot = false;
          };

          dontBuild = true;

          installPhase = ''
            runHook preInstall
            install -Dm644 *.ttf -t "$out/share/fonts/truetype"
            runHook postInstall
          '';

          meta = {
            description = "Nerdwand Mono, the Nerd Font build of Nordwand Mono";
            license = pkgs.lib.licenses.ofl;
            platforms = pkgs.lib.platforms.all;
          };
        };
      in
      {
        fonts.packages = [
          nordwandMono
          nerdwandMono
        ];

        stylix.fonts.sansSerif = {
          package = nordwandMono;
          name = fontName;
        };

        stylix.fonts.serif = {
          package = nordwandMono;
          name = fontName;
        };

        # Keep the Nerd Font variant for terminal and editor icon glyphs.
        stylix.fonts.monospace = {
          package = nerdwandMono;
          name = nerdFontName;
        };

        # Match kitty's 7 pt terminal text in Qt, GTK, and Zed.
        stylix.fonts.sizes = {
          terminal = 7;
          applications = 7;
          desktop = 7;
          popups = 7;
        };
      };
  };
}
