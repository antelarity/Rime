# Input resolver: npins pins -> a flake-compatible input set (with inputs.self).
# Regenerate npins/sources.json with:
#   nix-shell . -A flake-file.sh --run write-npins
let
  sources = import ./npins;

  # npins resolves niri-stable to the annotated tag object, but niri-flake keys
  # stable versions by the commit it points at; inject the commit rev.
  sources' = sources // {
    niri-stable = sources.niri-stable // {
      rev = "8ed0da44d974c32c6877d2f4630c314da0717ecb";
      shortRev = "8ed0da44";
      lastModifiedDate = "20260101000000";
    };
  };
in
import sources'.with-inputs sources' { }
