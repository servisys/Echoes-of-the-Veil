#!/usr/bin/env bash
# Build the project for Xcode of the iPhone and iPad game from a commit. It runs
# on Linux too: only scripts/ios-mac.sh, which compiles and signs, needs a Mac.
# Nothing is published, and nothing secret goes in.
# usage: ios.sh <new output folder> [prova|produzione]
# VEIL_SITE takes the place of the address of the accounts, for a try elsewhere.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
out=$(python3 -c 'import os,sys; print(os.path.abspath(sys.argv[1]))' "${1:?output folder}")
[[ ! -e "$out" ]] || { echo "$out is already there" >&2; exit 2; }
[[ -z "$(git status --porcelain)" ]] || { echo 'Commit first: the build starts from the commit' >&2; exit 2; }
case "${2:-prova}" in
    prova) id=it.layertre.echoes.prova name='Echoes (prova)' site=${VEIL_SITE:-https://echoes-prova.layertre.it} ;;
    produzione) id=it.layertre.echoes name='Echoes of the Veil' site=${VEIL_SITE:-https://echoes.layertre.it} ;;
    *) echo "Unknown: $2" >&2; exit 2 ;;
esac
# The same numbers as apps.sh. Apple takes three for the version and wants the
# build to grow: 0.1.364 and the minutes since 2026.
commit=$(git rev-parse --short=10 HEAD)
minutes=$(( ($(git show -s --format=%ct HEAD)-1767225600)/60 ))
base=$(sed -n 's/^config\/version="\(.*\)"$/\1/p' project.godot)
version="$base.$((minutes/1440)).$((minutes%1440))"
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
git archive HEAD | tar -x -C "$scratch"
# The settings of iPhone and iPad are written here and not in project.godot:
# whatever changes there costs every Windows and Android player a full download.
python3 scripts/ios-project.py before "$scratch" "$id" "$name" "$site" "$version ($commit)" "$base.$((minutes/1440))" "$minutes"
mkdir -p "$scratch/build/ios"
bash scripts/phone_pack.sh "$scratch" build/ios/Echoes.ipa iOS
python3 scripts/ios-project.py after "$scratch/build/ios" "$id"
# The store refuses an icon with an alpha channel, even a full one.
godot --headless --path "$scratch" --script "$PWD/scripts/ios-icons.gd" -- "$scratch/build/ios/Echoes/Images.xcassets/AppIcon.appiconset" | grep '^PASS'
cp scripts/ios-mac.sh "$scratch/build/ios/"
mkdir -p "$(dirname "$out")"
mv "$scratch/build/ios" "$out"
echo "PASS ios $version, build $minutes, $id"
