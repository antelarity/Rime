# Upstream resolves themes.json and color_match.py from its own
# directory and also sets the GTK (gsettings) and XCursor fallback
# (~/.icons/default) themes. Invoke the copy in XDG_CONFIG_HOME so
# those resolve to the vendored files, through bash because store
# files are not executable.
script="${XDG_CONFIG_HOME:-$HOME/.config}/matugen/post-hook-scripts/cursor_matugen.sh"
export BIBATA_MATUGEN_COLORS_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/colors.json"
output="$("@bash@" "$script")"
printf '%s\n' "$output"

theme=""
while IFS= read -r line; do
  case "$line" in
    "Matched cursor theme: "*) theme="${line#Matched cursor theme: }" ;;
  esac
done <<< "$output"

if [ -z "$theme" ]; then
  echo "cursor-matugen: upstream hook reported no matched theme" >&2
  exit 1
fi

size="${XCURSOR_SIZE:-24}"
case "$size" in
  "" | *[!0-9]*) size=24 ;;
esac

niri_dir="${XDG_CONFIG_HOME:-$HOME/.config}/niri"
target="$niri_dir/cursor-theme.kdl"
mkdir -p "$niri_dir"

tmp="$(mktemp "$target.XXXXXX")"
printf 'cursor {\n    xcursor-theme "%s"\n    xcursor-size %s\n}\n' \
  "$theme" "$size" > "$tmp"

# Nothing to do when the wallpaper keeps the same palette.
if [ -f "$target" ] && cmp -s "$tmp" "$target"; then
  rm -f "$tmp"
  exit 0
fi
mv -f "$tmp" "$target"

if command -v niri >/dev/null 2>&1; then
  niri msg action load-config-file >/dev/null 2>&1 ||
    echo "cursor-matugen: niri reload failed; theme applies on next config load" >&2
fi
