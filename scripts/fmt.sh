#!/usr/bin/env bash
# Format every tracked Nix file. npins/ is generated and skipped.
set -euo pipefail

cd "$(dirname "$0")/.."

nixfmt_bin="$(command -v nixfmt || true)"
if [[ -z "$nixfmt_bin" ]]; then
  nixfmt_bin="$(
    nix-build --no-out-link --expr \
      'with import (import ./npins).nixpkgs { }; nixfmt'
  )/bin/nixfmt"
fi

mapfile -d '' tracked < <(git ls-files -z -- '*.nix' ':!npins/*')
files=()
for f in "${tracked[@]}"; do
  [[ -f "$f" ]] && files+=("$f")
done
if (( ${#files[@]} > 0 )); then
  "$nixfmt_bin" -- "${files[@]}"
fi
