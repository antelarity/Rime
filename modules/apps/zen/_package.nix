{
  pkgs,
  lib,
  zenPackage,
}:
let
  # fx-autoconfig is only a loader here: config.js (installed as mozilla.cfg
  # next to the binary) bootstraps chrome/utils, which loads every
  # chrome/JS/*.uc.js.
  fxAutoconfig = pkgs.fetchFromGitHub {
    owner = "MrOtherGuy";
    repo = "fx-autoconfig";
    rev = "dfdab5684faffc112b76ccb1d8cab7f75da0102c";
    hash = "sha256-bpOt/fD8zZiKbb2sRQHl7eobuGklY9c2QI/jmYi9WE4=";
  };

  # Autoconfig only reads mozilla.cfg from the install directory, and the
  # zen-browser wrapper keeps the real binary in lib/. Copy the package so the
  # cfg and its pref file can sit next to that binary, then retarget the
  # wrapper and restore the lib/ path for XPCOM.
  patchedZen =
    pkgs.stdenv.mkDerivation {
      name = "zen-browser-autoconfig";
      src = zenPackage;
      nativeBuildInputs = [ pkgs.copyDesktopItems ];

      buildCommand = ''
        mkdir -p $out
        cp -rL $src/* $out/
        chmod -R u+w $out

        LIB_DIR=$(echo $out/lib/zen-bin-*)
        cp ${fxAutoconfig}/program/config.js $LIB_DIR/mozilla.cfg
        mkdir -p $LIB_DIR/defaults/pref
        cat > $LIB_DIR/defaults/pref/config-prefs.js <<'EOF'
        pref("general.config.obscure_value", 0);
        pref("general.config.filename", "mozilla.cfg");
        pref("general.config.sandbox_enabled", false);
        EOF

        sed -i "s|$src|$out|g" $out/bin/zen-twilight
        ZEN_BIN_DIR=$(basename $out/lib/zen-bin-*)
        rm -f $out/bin/.zen-twilight-wrapped
        ln -s ../lib/$ZEN_BIN_DIR/zen $out/bin/.zen-twilight-wrapped
      '';
    }
    // {
      # The HM module may ask for overrides; keep the patched package.
      override = lib.setFunctionArgs (_: patchedZen) { cfg = true; };
    };
in
{
  inherit fxAutoconfig patchedZen;
}
