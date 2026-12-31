#!/usr/bin/env bash
# Build the installable games from a commit: an installer and a zip for
# Windows, a signed package for Android. Nothing is published.
# usage: apps.sh <output folder> [windows|android ...]
# VEIL_SITE is the address of the accounts, like https://echoes.example.org:
# with it one plays only with an account, without it there is none.
# The Android key comes from VEIL_KEYSTORE and VEIL_KEYSTORE_PASS_FILE and must
# stay outside the repository: a phone accepts an update only with the same key.
# VEIL_UPDATE_KEY is the private RSA key that signs the updates, in a file of
# its own that never goes to a server or into the repository. The games built
# here accept only updates signed with it. A new one:
#   openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out FILE
# VEIL_PUBLIC=1 makes the public app: another name for Android than the trial,
# so that both live on one phone, each with its own keys. Its name in the system
# never changes again, or nobody's app would update any more.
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
id=org.servisys.echoesoftheveil.dev label='Echoes (prova)'
if [[ "${VEIL_PUBLIC:-}" == 1 ]]; then
    id=it.layertre.echoes label='Echoes of the Veil'
    [[ "$site" == https://* && "$site" != *prova* ]] || { echo 'The public app needs the public address' >&2; exit 2; }
    [[ " ${wanted[*]} " != *' windows '* ]] || { echo 'There is no public app for Windows yet: it would take the place of the trial' >&2; exit 2; }
fi
minutes=$(( ($(git show -s --format=%ct HEAD)-1767225600)/60 ))
base=$(sed -n 's/^config\/version="\(.*\)"$/\1/p' project.godot)
version="$base.$((minutes/1440)).$((minutes%1440))"
public=
if [[ -n "$site" ]]; then
    : "${VEIL_UPDATE_KEY:?The key that signs the updates}"
    # On one line: the settings of the project are written line by line.
    public=$(openssl pkey -in "$VEIL_UPDATE_KEY" -pubout | tr -d '\r' | paste -sd '|')
    [[ "$public" == '-----BEGIN PUBLIC KEY-----|'* ]]
fi
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
mkdir -p "$out"
steady=$(realpath scripts/steady.gd)
if command -v cygpath >/dev/null; then steady=$(cygpath -m "$steady"); fi

copy() {
    mkdir -p "$1/build"
    git archive HEAD | tar -x -C "$1"
    sed -i -e "s/^config\/version=.*/config\/version=\"$version ($commit)\"/" \
        -e "s|^config/account_site=.*|config/account_site=\"$site\"|" \
        -e "s#^config/update_key=.*#config/update_key=\"$public\"#" "$1/project.godot"
    # What an update in pieces cannot change. When it is not the same, the whole
    # installer is needed: engine, settings, icons, and what runs before the pieces.
    shell=$( (cd "$1"; godot --version; grep -v '^config/version=' project.godot; cat export_presets.cfg boot.gd boot.tscn ota.gd veil.svg $(ls app/* | LC_ALL=C sort)
        [[ "$2" != windows ]] || cat scripts/windows.nsi) | tr -d '\r' | sha256sum | cut -c1-16)
    sed -i "s/^config\/shell=.*/config\/shell=\"$shell\"/" "$1/project.godot"
    grep -qxF "config/shell=\"$shell\"" "$1/project.godot"
    grep -qxF "config/account_site=\"$site\"" "$1/project.godot"
    grep -qxF "config/update_key=\"$public\"" "$1/project.godot"
    sed -i -e "s/^version\/code=.*/version\/code=$minutes/" -e "s/^version\/name=.*/version\/name=\"$version\"/" \
        -e "/^name=\"Android\"/,/^\[preset.2\]/{s/^package\/unique_name=.*/package\/unique_name=\"$id\"/;s/^package\/name=.*/package\/name=\"$label\"/}" \
        -e "s/^application\/export_d3d12=2$/&\napplication\/file_version=\"$version\"\napplication\/product_version=\"$version\"/" "$1/export_presets.cfg"
    grep -qxF "package/unique_name=\"$id\"" "$1/export_presets.cfg"
    grep -qxF "package/name=\"$label\"" "$1/export_presets.cfg"
}

pieces() {
    [[ -n "$site" ]] || return 0
    python3 scripts/pieces.py "$1" "$version" "$version ($commit)" "$shell" "$VEIL_UPDATE_KEY" "$2" "$3" "$out/Echoes-of-the-Veil-$version-$1.pezzi"
}

windows() {
    local at="$scratch/windows" name="Echoes-of-the-Veil-$version-windows"
    copy "$at" windows
    # Finer models and pictures, only here: see rich_pack.sh.
    bash scripts/rich_pack.sh "$at" rich
    mkdir -p "$at/build/windows"
    (cd "$at"; godot --headless --import || godot --headless --import; godot --headless --script "$steady"; godot --headless --export-release Windows)
    [[ -s "$at/build/windows/Echoes.exe" && -s "$at/build/windows/Echoes.pck" ]]
    for file in LICENSE COPYRIGHT; do
        git show "origin/gh-pages:Godot-$file.txt" > "$at/build/windows/Godot-$file.txt"
    done
    rm -f "$out/$name.zip"
    (cd "$at/build"; mv windows "Echoes of the Veil"; python3 -m zipfile -c "$out/$name.zip" "Echoes of the Veil"; mv "Echoes of the Veil" windows)
    makensis -V2 "-DVERSION=$version" "-DSOURCE=$at/build/windows" "-DICON=$at/app/icon.ico" "-DOUTPUT=$out/$name.exe" scripts/windows.nsi
    pieces windows "$out/$name.exe" "$at/build/windows/Echoes.pck"
}

android() {
    local at="$scratch/android" file="$out/Echoes-of-the-Veil-$version-android.apk"
    : "${VEIL_KEYSTORE:?}" "${VEIL_KEYSTORE_PASS_FILE:?}"
    copy "$at" android
    # The same light pictures as the page gives to phones.
    bash scripts/phone_pack.sh "$at" "$at/build/Echoes.apk" Android
    "${APKSIGNER:-apksigner}" sign --ks "$VEIL_KEYSTORE" --ks-pass "file:$VEIL_KEYSTORE_PASS_FILE" --out "$file" "$at/build/Echoes.apk"
    rm -f "$file.idsig"
    "${APKSIGNER:-apksigner}" verify --verbose "$file" | head -5
    python3 - "$file" "$id" <<'PY'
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
    # The name in the system, as the package holds it.
    assert sys.argv[2].encode('utf-16le') in apk.read('AndroidManifest.xml') or sys.argv[2].encode() in apk.read('AndroidManifest.xml'), sys.argv[2]
print('PASS package')
PY
    pieces android "$file" "$file"
}

for one in "${wanted[@]}"; do
    case "$one" in windows|android) "$one" ;; *) echo "Unknown: $one" >&2; exit 2 ;; esac
done
(cd "$out"; sha256sum Echoes-of-the-Veil-"$version"-*)
