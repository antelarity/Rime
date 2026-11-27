import os
import re
import sys

# Folder/user colours Papirus ships. The coloured variants are real files named
# "<kind>-<colour>[-<suffix>].svg"; the base names (e.g. "folder.svg",
# "folder-documents.svg") are symlinks to the default blue variant. Retinting
# means repointing every base symlink at the variant for the wanted colour.
COLORS = {
    "adwaita", "black", "blue", "bluegrey", "breeze", "brown", "carmine",
    "cyan", "darkcyan", "deeporange", "green", "grey", "indigo", "magenta",
    "nordic", "orange", "palebrown", "paleorange", "pink", "red", "teal",
    "violet", "white", "yaru", "yellow",
}

PATTERN = re.compile(r"^(folder|user)-([a-z]+)(-.+)?\.svg$")


def repoint(link, store_places, color):
    # Resolve through the symlink chain to the coloured file it currently names.
    try:
        resolved = os.path.realpath(link)
    except OSError:
        return
    match = PATTERN.match(os.path.basename(resolved))
    if not match or match.group(2) not in COLORS:
        return
    kind, suffix = match.group(1), match.group(3) or ""
    target = os.path.join(store_places, f"{kind}-{color}{suffix}.svg")
    if not os.path.exists(target):
        return
    if os.path.realpath(link) == os.path.realpath(target):
        return
    tmp = link + ".tmp"
    try:
        os.unlink(tmp)
    except FileNotFoundError:
        pass
    os.symlink(target, tmp)
    # Replace atomically: readers see either the old or the new colour.
    os.replace(tmp, link)


def main(overlay, store_theme, color):
    for dirpath, _dirnames, _filenames in os.walk(overlay):
        if os.path.basename(dirpath) != "places":
            continue
        store_places = os.path.join(store_theme, os.path.relpath(dirpath, overlay))
        for name in os.listdir(dirpath):
            link = os.path.join(dirpath, name)
            if not os.path.islink(link):
                continue
            # Coloured variants are left as-is; only base names get retinted.
            match = PATTERN.match(name)
            if match and match.group(2) in COLORS:
                continue
            repoint(link, store_places, color)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1], sys.argv[2], sys.argv[3]))
