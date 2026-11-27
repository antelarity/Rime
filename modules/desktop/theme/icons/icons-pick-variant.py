import colorsys
import json
import sys

# Representative hues for Papirus folder colours (the chromatic ones). Near-
# neutrals have no useful hue, so a greyish primary picks one of NEUTRALS by
# brightness instead.
COLORS = {
    "adwaita": "#3584e4",
    "blue": "#5294e2",
    "bluegrey": "#607d8b",
    "breeze": "#3daee9",
    "brown": "#8d6e63",
    "carmine": "#c2185b",
    "cyan": "#00acc1",
    "darkcyan": "#00838f",
    "deeporange": "#ff5722",
    "green": "#43a047",
    "indigo": "#3f51b5",
    "magenta": "#e91e63",
    "nordic": "#5e81ac",
    "orange": "#fb8c00",
    "palebrown": "#a1887f",
    "paleorange": "#f0a47a",
    "pink": "#ec407a",
    "red": "#e53935",
    "teal": "#00897b",
    "violet": "#8e24aa",
    "yaru": "#e95420",
    "yellow": "#fdd835",
}
NEUTRALS = {
    "black": "#1a1a1a",
    "grey": "#9e9e9e",
    "white": "#f2f2f2",
}


def hsv(value):
    value = value.lstrip("#")
    if len(value) != 6:
        raise ValueError(value)
    r, g, b = (int(value[i:i + 2], 16) / 255 for i in (0, 2, 4))
    h, s, v = colorsys.rgb_to_hsv(r, g, b)
    return h * 360.0, s, v


def nearest(value):
    h, s, v = hsv(value)
    # A near-neutral primary has no meaningful hue; use the neutral triple.
    if s < 0.12:
        if v < 0.35:
            return "black"
        if v > 0.82:
            return "white"
        return "grey"
    best, score = "blue", None
    for name, accent in COLORS.items():
        ah, asat, aval = hsv(accent)
        dh = abs(h - ah)
        dh = min(dh, 360.0 - dh) / 180.0
        candidate = dh + 0.5 * abs(s - asat) + 0.25 * abs(v - aval)
        if score is None or candidate < score:
            best, score = name, candidate
    return best


# colors.json is rendered from the cursor template (desktop/theme/cursor):
# Matugen's primary is stored as color13, next to the light/dark mode.
def main(path):
    with open(path, encoding="utf-8") as handle:
        palette = json.load(handle)
    mode = palette.get("mode") or "dark"
    if mode not in ("dark", "light"):
        mode = "dark"
    primary = (palette.get("colors") or {}).get("color13")
    if not primary:
        return 1
    print(mode, nearest(primary))
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1]))
    except Exception:
        sys.exit(1)
