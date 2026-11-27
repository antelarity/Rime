# DMS commits its palette before the template pass, so this hook always
# sees the colours it was triggered for. Missing palette means DMS has
# not run yet: stay a silent no-op and keep the seeded variant.
colors="${XDG_CACHE_HOME:-$HOME/.cache}/dms/dms-colors.json"
[ -r "$colors" ] || exit 0

variant="$(python3 "@pickVariant@" "$colors")" || exit 0
[ -n "$variant" ] || exit 0

target="@telaIcons@/$variant"
[ -d "$target" ] || exit 0

data_home="${XDG_DATA_HOME:-$HOME/.local/share}"
for root in "$data_home/icons" "$HOME/.icons"; do
  link="$root/Tela-Matugen"
  # Same artwork twice in a row: nothing to do.
  if [ -L "$link" ] && [ "$(readlink "$link")" = "$target" ]; then
    continue
  fi
  mkdir -p "$root"
  # Replace atomically: readers see either the old or the new variant.
  tmp="$link.tmp.$$"
  ln -sfn "$target" "$tmp"
  mv -Tf "$tmp" "$link"
done
