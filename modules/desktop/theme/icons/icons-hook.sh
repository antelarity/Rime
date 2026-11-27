# Matugen renders the cursor template's colors.json before the post-hook chain
# runs, so this hook always sees the palette it was triggered for. A missing
# palette means Matugen has not run yet: stay a silent no-op and keep the seeded
# variant.
colors="${XDG_CONFIG_HOME:-$HOME/.config}/colors.json"
[ -r "$colors" ] || exit 0

selection="$(python3 "@pickVariant@" "$colors")" || exit 0
[ -n "$selection" ] || exit 0
mode="${selection%% *}"
color="${selection##* }"

case "$mode" in
  light) theme="Papirus-Light" ;;
  *) mode="dark"; theme="Papirus-Dark" ;;
esac

# Repoint the farm's folder/user base links at the matched colour, then point
# the stable name at that brightness. The farm is built during activation.
data_home="${XDG_DATA_HOME:-$HOME/.local/share}"
for root in "$data_home/icons" "$HOME/.icons"; do
  overlay="$root/Papirus-Matugen-$mode"
  [ -d "$overlay" ] || continue
  python3 "@retint@" "$overlay" "@papirusIcons@/$theme" "$color" || continue

  link="$root/Papirus-Matugen"
  # Same farm twice in a row: nothing to do.
  if [ -L "$link" ] && [ "$(readlink "$link")" = "$overlay" ]; then
    continue
  fi
  tmp="$link.tmp.$$"
  # Replace atomically: readers see either the old or the new brightness.
  ln -sfn "$overlay" "$tmp"
  mv -Tf "$tmp" "$link"
done
