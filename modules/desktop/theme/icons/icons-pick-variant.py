import colorsys
import json
import sys

ACCENTS = {
    "standard": "#5294e2",
    "black": "#4d4d4d",
    "blue": "#5677fc",
    "brown": "#795548",
    "green": "#66bb6a",
    "grey": "#bdbdbd",
    "orange": "#ff9800",
    "pink": "#f06292",
    "purple": "#7e57c2",
    "red": "#ef5350",
    "yellow": "#ffca28",
    "manjaro": "#16a085",
    "ubuntu": "#fb8441",
    "dracula": "#44475a",
    "nord": "#4d576a",
}
ACHROMATIC = {"black", "grey"}


def hsv(value):
    value = value.lstrip("#")
    if len(value) != 6:
        raise ValueError(value)
    r, g, b = (int(value[i:i + 2], 16) / 255 for i in (0, 2, 4))
    h, s, v = colorsys.rgb_to_hsv(r, g, b)
    return h * 360.0, s, v


def nearest(value):
    h, s, v = hsv(value)
    # A near-neutral primary has no meaningful hue; use the neutral pair.
    if s < 0.12:
        return "black" if v < 0.5 else "grey"
    best, score = "standard", None
    for name, accent in ACCENTS.items():
        if name in ACHROMATIC:
            continue
        ah, asat, aval = hsv(accent)
        dh = abs(h - ah)
        dh = min(dh, 360.0 - dh) / 180.0
        candidate = dh + 0.5 * abs(s - asat) + 0.25 * abs(v - aval)
        if score is None or candidate < score:
            best, score = name, candidate
    return best


def main(path):
    with open(path, encoding="utf-8") as handle:
        palette = json.load(handle)
    mode = palette.get("mode") or "dark"
    modes = palette.get("colors") or {}
    primary = (modes.get(mode) or {}).get("primary")
    if not primary:
        primary = (modes.get("dark") or {}).get("primary")
    if not primary:
        return 1
    color = nearest(primary)
    base = "Tela" if color == "standard" else "Tela-" + color
    suffix = {"dark": "-dark", "light": "-light"}.get(mode, "")
    print(base + suffix)
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1]))
    except Exception:
        sys.exit(1)
