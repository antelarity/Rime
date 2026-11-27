#!/usr/bin/env bash
# Fast pre-gate: parse changed Nix files and format-check when nixfmt is
# available. The full gate is still `colmena build -f hive.nix`.
set -euo pipefail

cd "$(dirname "$0")/.."

if (( $# > 0 )); then
  files=("$@")
else
  mapfile -d '' files < <(
    {
      git diff --name-only -z --diff-filter=ACMR HEAD -- '*.nix' ':!npins/*' || true
      git ls-files -z --others --exclude-standard -- '*.nix' ':!npins/*'
    } | sort -zu
  )
  if (( ${#files[@]} == 0 )); then
    mapfile -d '' files < <(git ls-files -z -- '*.nix' ':!npins/*')
  fi
fi

if (( ${#files[@]} == 0 )); then
  echo "check: no Nix files to check"
  exit 0
fi

status=0
for f in "${files[@]}"; do
  [[ -f $f ]] || continue
  if ! nix-instantiate --parse "$f" >/dev/null; then
    echo "check: parse failed: $f" >&2
    status=1
  fi
done

if command -v nixfmt >/dev/null 2>&1; then
  for f in "${files[@]}"; do
    [[ -f $f ]] || continue
    if ! nixfmt - < "$f" | diff -q "$f" - >/dev/null; then
      echo "check: nixfmt would reformat: $f" >&2
      status=1
    fi
  done
else
  echo "check: nixfmt not on PATH; skipping format check" >&2
fi

exit "$status"
