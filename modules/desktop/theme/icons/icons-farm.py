import os
import shutil
import sys

# Materialise a read-only icon theme as a writable tree: real directories and
# one absolute symlink per file. This lets the folder base links inside the
# "places" directories be repointed later without ever touching the store. The
# shipped icon-theme.cache is skipped so it cannot pin the pre-retint artwork.
#
# Papirus-Dark/Light are mostly directory symlinks into "Papirus" (and @2x
# aliases point at their base size). Each such symlink is expanded into a real
# writable directory so the same icon name can exist under several sizes. The
# `ancestors` set only guards against genuine directory cycles along the
# current branch, so aliases that resolve to one realpath are all materialised.
def build(src, dst, ancestors):
    real = os.path.realpath(src)
    if real in ancestors:
        return
    ancestors = ancestors | {real}
    os.makedirs(dst, exist_ok=True)
    with os.scandir(src) as entries:
        for entry in entries:
            if entry.name == "icon-theme.cache":
                continue
            target = os.path.join(dst, entry.name)
            # Follow directory symlinks (including @2x aliases and the shared
            # "Papirus" size dirs) so every directory in the farm is writable.
            if entry.is_dir():
                build(entry.path, target, ancestors)
                continue
            if os.path.lexists(target):
                os.unlink(target)
            os.symlink(entry.path, target)


def main(src, dst):
    # Remove a previous farm (its links are absolute, so rmtree never escapes).
    if os.path.islink(dst) or os.path.isfile(dst):
        os.unlink(dst)
    elif os.path.isdir(dst):
        shutil.rmtree(dst)
    build(src, dst, frozenset())
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1], sys.argv[2]))
