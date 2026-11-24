# Input resolver: npins pins -> a flake-compatible `inputs` attrset.
#
# Regenerate npins/sources.json with:
#   nix-shell . -A flake-file.sh --run write-npins
#
# Do not hand-edit npins/sources.json; that command is the only supported writer.
# The returned function, applied to `outputs`, gives `outputs inputs` where
# `inputs` includes `inputs.self` (this repo) plus every pinned input.
let
  sources = import ./npins;

  # npins resolves `niri-stable` to the annotated tag object (rev 6a0a862...),
  # while niri-flake's refs.nix keys stable versions by the *commit* the tag
  # points at (8ed0da44...). Without the commit rev, niri-flake falls through
  # to `lastModifiedDate`, which npins does not record -> eval failure.
  # with-inputs keeps `rev`/`lastModifiedDate` from a source entry, so a plain
  # attribute overlay is enough. The outPath/narHash are unchanged: same tree.
  sources' = sources // {
    niri-stable = sources.niri-stable // {
      rev = "8ed0da44d974c32c6877d2f4630c314da0717ecb";
      shortRev = "8ed0da44";
      lastModifiedDate = "20260101000000";
    };
  };
in
import sources'.with-inputs sources' { }
