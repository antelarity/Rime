{ ... }:
let
  fontName = "Nerdwand Mono";
in
{
  den.aspects.desktop.fonts.nixos =
    { pkgs, ... }:
    let
      nordwandMono = pkgs.stdenvNoCC.mkDerivation rec {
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
      fonts.packages = [ nordwandMono ];

      stylix.fonts.monospace = {
        package = nordwandMono;
        name = fontName;
      };
    };
}
