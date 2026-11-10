# Prebuilt Material Bibata themes. Building from source needs Python, librsvg and
# xcursorgen and only reproduces the same 19-size Xcursor ladder that the release
# archives already ship, so fetch those instead.
#
# Only the Xcursor trees are installed. niri has no Hyprcursor support, and the
# `cursors_scalable` SVGs are a third copy of the same artwork, so dropping both
# keeps the closure to roughly a third of the archives.
{ lib, stdenvNoCC, fetchurl }:

let
  version = "1.5.0";
  base = "https://github.com/SakibShahariar/material-bibata-cursor/releases/download/v${version}";
in
stdenvNoCC.mkDerivation {
  pname = "material-bibata-cursor";
  inherit version;

  srcs = [
    # 28 dark themes + the original Classic.
    (fetchurl {
      name = "bibata-material-dark-${version}.tar.gz";
      url = "${base}/bibata-material-dark-v${version}.tar.gz";
      hash = "sha256-igz93WB4fGWgeM5JS1cIwdaPPldhGP3gcBlJ7bQMugQ=";
    })
    # 28 -Light themes.
    (fetchurl {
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
}
