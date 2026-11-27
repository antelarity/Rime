images="@configHome@/fastfetch/images"
primary=$(jq -r '.colors.color13 // "#cba6f7"' "@configHome@/colors.json" 2>/dev/null || echo "#cba6f7")
mkdir -p "$images"
magick "$images/nixos-logo.webp" -colorspace gray -fill "$primary" -tint 100 -modulate 100,150 "$images/nixos-colored.png"
