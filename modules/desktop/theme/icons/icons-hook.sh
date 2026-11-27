# Papirus-Matugen is a minimal overlay theme: it inherits Papirus-Dark/Light and
# only overrides the folder/home icons, which Papirus ships in one real file per
# colour. Copying the whole theme (300k+ entries, no icon-theme.cache) is what
# made every icon lookup scan for ~15s; inheriting keeps Papirus's cache valid.
#
# Seeding happens once during activation ("seed"). Matugen then calls the tool
# with no arguments ("apply") after each wallpaper, repointing the folder links
# at the colour nearest the palette's primary, exactly like the cursor aspect.

papirusIcons="@papirusIcons@"
iconName="@iconName@"

# Chromatic colours with a representative hex, for the hue matcher. Near-neutral
# primaries pick black/grey/white by brightness instead.
chromatic='adwaita:3584e4 blue:5294e2 bluegrey:607d8b breeze:3daee9 brown:8d6e63 carmine:c2185b cyan:00acc1 darkcyan:00838f deeporange:ff5722 green:43a047 indigo:3f51b5 magenta:e91e63 nordic:5e81ac orange:fb8c00 palebrown:a1887f paleorange:f0a47a pink:ec407a red:e53935 teal:00897b violet:8e24aa yaru:e95420 yellow:fdd835'

# Nearest Papirus colour to a #rrggbb primary. Hue dominates; saturation and
# value only break ties. Ported from the HSV matcher the cursor palette uses.
nearest_color() {
  gawk -v hex="$1" -v table="$chromatic" '
    function abs(x) { return x < 0 ? -x : x }
    function hsv(h,   r, g, b, mx, mn, d) {
      if (substr(h, 1, 1) == "#") h = substr(h, 2)
      r = strtonum("0x" substr(h, 1, 2)) / 255
      g = strtonum("0x" substr(h, 3, 2)) / 255
      b = strtonum("0x" substr(h, 5, 2)) / 255
      mx = r; if (g > mx) mx = g; if (b > mx) mx = b
      mn = r; if (g < mn) mn = g; if (b < mn) mn = b
      d = mx - mn
      VV = mx; SS = (mx == 0 ? 0 : d / mx)
      if (d == 0) HH = 0
      else if (mx == r) HH = 60 * (((g - b) / d) % 6)
      else if (mx == g) HH = 60 * (((b - r) / d) + 2)
      else HH = 60 * (((r - g) / d) + 4)
      if (HH < 0) HH += 360
    }
    BEGIN {
      hsv(hex); h = HH; s = SS; v = VV
      if (s < 0.12) {
        if (v < 0.35) print "black"
        else if (v > 0.82) print "white"
        else print "grey"
        exit
      }
      n = split(table, P, " ")
      best = "blue"; score = 1e9
      for (i = 1; i <= n; i++) {
        split(P[i], kv, ":")
        hsv(kv[2])
        dh = abs(h - HH); if (dh > 180) dh = 360 - dh
        c = dh / 180 + 0.5 * abs(s - SS) + 0.25 * abs(v - VV)
        if (c < score) { score = c; best = kv[1] }
      }
      print best
    }
  '
}

# Build the writable overlay from the read-only store: link every base symlink
# that Papirus resolves to a blue variant, and record in .links how to recolour
# it. apply then only has to fork `ln`, not resolve paths per file.
seed() {
  local ov="${1:?usage: papirus-matugen seed <dir>}"
  local src="$papirusIcons/Papirus"
  [ -d "$src" ] || { echo "papirus-matugen: missing $src" >&2; exit 1; }

  rm -rf "${ov:?}"
  mkdir -p "$ov"
  local dirs=() scaled=() manifest=()
  local d rel entry tgt bn size
  for d in "$src"/*/places; do
    [ -d "$d" ] || continue
    rel="${d#"$src"/}"
    case "$rel" in *symbolic*) continue ;; esac
    mkdir -p "$ov/$rel"
    for entry in "$d"/*; do
      [ -L "$entry" ] || continue
      tgt="$(readlink -f "$entry")" || continue
      bn="${tgt##*/}"
      case "$bn" in
        folder-blue.svg | folder-blue-*.svg | user-blue-*.svg) ;;
        *) continue ;;
      esac
      # The entry name can be an alias (folder-downloads); the canonical blue
      # basename is what tells apply which coloured variant to point at.
      ln -sfn "$tgt" "$ov/$rel/${entry##*/}"
      manifest+=("$rel/${entry##*/}"$'\t'"${bn/-blue/-@C@}")
    done
    size="${rel%%/*}"
    if [[ "$size" == *@2x ]]; then scaled+=("$rel"); else dirs+=("$rel"); fi
  done

  if [ "${#manifest[@]}" -gt 0 ]; then
    printf '%s\n' "${manifest[@]}" > "$ov/.links"
  fi

  {
    echo "[Icon Theme]"
    echo "Name=$iconName"
    echo "Comment=Papirus overlay tinted by Matugen"
    echo "Inherits=Papirus-Dark"
    echo "Example=folder"
    local IFS=,
    if [ "${#dirs[@]}" -gt 0 ]; then echo "Directories=${dirs[*]}"; fi
    if [ "${#scaled[@]}" -gt 0 ]; then echo "ScaledDirectories=${scaled[*]}"; fi
    echo
    for rel in "${dirs[@]}" "${scaled[@]}"; do
      size="${rel%%/*}"
      if [[ "$size" == *@2x ]]; then
        printf '[%s]\nContext=Places\nSize=%s\nScale=2\nType=Fixed\n\n' "$rel" "${size%%x*}"
      else
        printf '[%s]\nContext=Places\nSize=%s\nType=Fixed\n\n' "$rel" "${size%%x*}"
      fi
    done
  } > "$ov/index.theme"

  # Record the store path this overlay was built from, so activation can skip a
  # rebuild unless Papirus changes. Written here (not by the caller) so a seed
  # is all-or-nothing.
  printf '%s\n' "$src" > "$ov/.source"
}

# Repoint the overlay's folder/user links at the palette colour and switch the
# inherited brightness to match the wallpaper.
apply() {
  local colors_file="${XDG_CONFIG_HOME:-$HOME/.config}/colors.json"
  [ -r "$colors_file" ] || exit 0

  local hex mode theme color
  hex="$(jq -r '.colors.color13 // empty' "$colors_file")" || exit 0
  [ -n "$hex" ] || exit 0
  mode="$(jq -r '.mode // "dark"' "$colors_file")"
  case "$mode" in
    light) theme=Papirus-Light ;;
    *) theme=Papirus-Dark ;;
  esac
  color="$(nearest_color "$hex")"
  [ -n "$color" ] || exit 0

  local ov="${XDG_DATA_HOME:-$HOME/.local/share}/icons/$iconName"
  [ -f "$ov/.links" ] || exit 0

  # The wallpaper often maps to the same Papirus colour: the links already match.
  local want="$theme:$color"
  if [ -f "$ov/.state" ] && [ "$(cat "$ov/.state")" = "$want" ]; then
    exit 0
  fi

  local path template link target
  while IFS=$'\t' read -r path template; do
    [ -n "$path" ] || continue
    link="$ov/$path"
    target="$papirusIcons/$theme/${path%/*}/${template//@C@/$color}"
    [ -e "$target" ] || continue
    ln -sfn "$target" "$link"
  done < "$ov/.links"

  # Folder icons are identical across brightness; only app icons inherit it.
  sed -i "s/^Inherits=.*/Inherits=$theme/" "$ov/index.theme"
  printf '%s\n' "$want" > "$ov/.state"
}

case "${1:-apply}" in
  seed) seed "${2:-}" ;;
  apply) apply ;;
  *)
    echo "usage: papirus-matugen [seed <dir> | apply]" >&2
    exit 2
    ;;
esac
