#!/usr/bin/env bash
# Build the pack for phones from a disposable copy of the project: pictures at
# half size, in the compressed form that phone graphics chips read directly.
# With the name Android it builds the whole unsigned package instead, with the
# name iOS the project for Xcode.
# usage: phone_pack.sh <project copy> <output> [Android|iOS]
set -euo pipefail
steady=$(cd "$(dirname "$0")" && pwd)/steady.gd
if command -v cygpath >/dev/null; then steady=$(cygpath -m "$steady"); fi
cd "$1"
[[ ! -e .git ]] || { echo 'Use a disposable copy, not the working tree' >&2; exit 2; }
rm -rf .godot
for file in $(find assets -name '*.webp.import' -o -name '*.png.import'); do
    # The map is read closely and one page at a time.
    # The eye is read again to colour the iris, see kin.gd stained().
    case "$file" in assets/atlas/*|*/mira_eyes.webp.import) continue ;; esac
    # One picture is the whole sky: chip compression would show its squares.
    case "$file" in */bounce.webp.import) continue ;; */clouds.webp.import) sed -i.old 's/^process\/size_limit=0$/process\/size_limit=2048/' "$file"; continue ;; esac
    limit=512
    # Colour of characters keeps a little more than their relief.
    case "$file" in
        *_color.webp.import|*/garb_normal.webp.import) limit=1024 ;;
        *hair*|*strands*|*brows*|*eye*|*icons*|*bough*) limit=0 ;;
    esac
    sed -i.old -e 's/^compress\/mode=1$/compress\/mode=2/' -e "s/^process\/size_limit=0$/process\/size_limit=$limit/" "$file"
done
# The sed of a Mac cannot change a file without leaving the old one.
find assets -name '*.import.old' -delete
# A crash of the engine while it reads the pictures is resumed, as in release-web.sh.
godot --headless --import || godot --headless --import
# What did not change keeps its content, and in the page its name (stores.py).
godot --headless --script "$steady"
if [[ -n "${3:-}" ]]; then
    godot --headless --export-release "$3" "$2"
else
    godot --headless --export-pack WebPhone "$2"
fi
