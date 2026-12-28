#!/usr/bin/env bash
# Build the pack for phones from a disposable copy of the project: pictures at
# half size, in the compressed form that phone graphics chips read directly.
# With the name Android it builds the whole unsigned package instead.
# usage: phone_pack.sh <project copy> <output> [Android]
set -euo pipefail
cd "$1"
[[ ! -e .git ]] || { echo 'Use a disposable copy, not the working tree' >&2; exit 2; }
rm -rf .godot
for file in $(find assets -name '*.webp.import' -o -name '*.png.import'); do
    # The map is read closely and one page at a time.
    # The eye is read again to colour the iris, see kin.gd stained().
    case "$file" in assets/atlas/*|*/mira_eyes.webp.import) continue ;; esac
    limit=512
    # Colour of characters keeps a little more than their relief.
    case "$file" in
        *_color.webp.import|*/garb_normal.webp.import|*/forged_normal.webp.import|*/thief_normal.webp.import|*/mage_normal.webp.import|*/cleric_normal.webp.import|*/warden_normal.webp.import|*/necro_normal.webp.import) limit=1024 ;;
        *hair*|*strands*|*brows*|*eye*|*icons*|*bough*) limit=0 ;;
    esac
    sed -i -e 's/^compress\/mode=1$/compress\/mode=2/' -e "s/^process\/size_limit=0$/process\/size_limit=$limit/" "$file"
done
# A crash of the engine while it reads the pictures is resumed, as in release-web.sh.
godot --headless --import || godot --headless --import
if [[ "${3:-}" == Android ]]; then
    godot --headless --export-release Android "$2"
else
    godot --headless --export-pack WebPhone "$2"
fi
