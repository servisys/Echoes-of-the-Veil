#!/usr/bin/env bash
# Build the installable games from a commit: an installer and a zip for
# Windows, a signed package for Android. Nothing is published.
# usage: apps.sh <output folder> [windows|android ...]
# VEIL_SITE is the address of the accounts, like https://echoes.example.org:
# with it one plays only with an account, without it there is none.
# The Android key comes from VEIL_KEYSTORE and VEIL_KEYSTORE_PASS_FILE and must
# stay outside the repository: a phone accepts an update only with the same key.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
out=$(realpath -m "${1:?output folder}"); shift
wanted=("${@:-windows}"); [[ $# -gt 0 ]] || wanted=(windows android)
[[ -z "$(git status --porcelain)" ]] || { echo 'Commit first: the build starts from the commit' >&2; exit 2; }
commit=$(git rev-parse --short=10 HEAD)
# Android asks for a number that grows. The commits cannot be counted in a clone
# without the whole history, so it is the time of the commit: days since 2026
# and minute of the day, which also fits the four fields of Windows.
site=${VEIL_SITE:-}
minutes=$(( ($(git show -s --format=%ct HEAD)-1767225600)/60 ))
base=$(sed -n 's/^config\/version="\(.*\)"$/\1/p' project.godot)
version="$base.$((minutes/1440)).$((minutes%1440))"
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
mkdir -p "$out"

copy() {
    mkdir -p "$1/build"
    git archive HEAD | tar -x -C "$1"
    sed -i -e "s/^config\/version=.*/config\/version=\"$version ($commit)\"/" \
        -e "s|^config/account_site=.*|config/account_site=\"$site\"|" "$1/project.godot"
    grep -qxF "config/account_site=\"$site\"" "$1/project.godot"
    sed -i -e "s/^version\/code=.*/version\/code=$minutes/" -e "s/^version\/name=.*/version\/name=\"$version\"/" \
        -e "s/^application\/export_d3d12=2$/&\napplication\/file_version=\"$version\"\napplication\/product_version=\"$version\"/" "$1/export_presets.cfg"
}

windows() {
    local at="$scratch/windows" name="Echoes-of-the-Veil-$version-windows"
    copy "$at"
    # Finer models and pictures, only here: see rich_pack.sh.
    bash scripts/rich_pack.sh "$at" rich
    mkdir -p "$at/build/windows"
    (cd "$at"; godot --headless --import || godot --headless --import; godot --headless --export-release Windows)
    [[ -s "$at/build/windows/Echoes.exe" && -s "$at/build/windows/Echoes.pck" ]]
    for file in LICENSE COPYRIGHT; do
        git show "origin/gh-pages:Godot-$file.txt" > "$at/build/windows/Godot-$file.txt"
    done
    rm -f "$out/$name.zip"
    (cd "$at/build"; mv windows "Echoes of the Veil"; python3 -m zipfile -c "$out/$name.zip" "Echoes of the Veil"; mv "Echoes of the Veil" windows)
    makensis -V2 "-DVERSION=$version" "-DSOURCE=$at/build/windows" "-DICON=$at/app/icon.ico" "-DOUTPUT=$out/$name.exe" scripts/windows.nsi
}

android() {
    local at="$scratch/android" file="$out/Echoes-of-the-Veil-$version-android.apk"
    : "${VEIL_KEYSTORE:?}" "${VEIL_KEYSTORE_PASS_FILE:?}"
    copy "$at"
    # The same light pictures as the page gives to phones.
    bash scripts/phone_pack.sh "$at" "$at/build/Echoes.apk" Android
    "${APKSIGNER:-apksigner}" sign --ks "$VEIL_KEYSTORE" --ks-pass "file:$VEIL_KEYSTORE_PASS_FILE" --out "$file" "$at/build/Echoes.apk"
    rm -f "$file.idsig"
    "${APKSIGNER:-apksigner}" verify --verbose "$file" | head -5
    python3 - "$file" <<'PY'
import sys
from pathlib import Path
from zipfile import ZipFile
with ZipFile(sys.argv[1]) as apk:
    names = set(apk.namelist())
    needed = {'assets/project.binary','assets/world.tscn.remap','AndroidManifest.xml'}
    needed.update('assets/'+script.name+'c' for script in Path('.').glob('*.gd'))
    needed.update(f'lib/{abi}/libgodot_android.so' for abi in ('arm64-v8a','x86_64'))
    assert not needed-names, needed-names
    assert apk.testzip() is None
    assert not any(name.startswith(('assets/tests/','assets/docs/')) for name in names)
print('PASS package')
PY
}

for one in "${wanted[@]}"; do
    case "$one" in windows|android) "$one" ;; *) echo "Unknown: $one" >&2; exit 2 ;; esac
done
(cd "$out"; sha256sum Echoes-of-the-Veil-"$version"-*)
