#!/usr/bin/env bash
# Builds one version whole, from commits, and publishes nothing: the page
# for the Worker, the package of the VPS and the installers, all from the same
# exports, because two exports of Godot never give the same files.
# usage: build.sh REPOSITORY GAME-COMMIT APPS-COMMIT OUT [prova|produzione]
#   OUT   a new folder: receives app/, pagina/, the package and SHA256.txt
# VEIL_KEYSTORE and VEIL_KEYSTORE_PASS_FILE sign the Android package; without
# them only the Windows installers are made, and the page offers only those.
# "produzione" makes only the Android app, and has keys of its own under other
# names, so that the two can never be mistaken for one another:
# VEIL_PUBLIC_KEYSTORE, VEIL_PUBLIC_KEYSTORE_PASS_FILE, VEIL_PUBLIC_UPDATE_KEY.
set -euo pipefail
repo="$(cd "${1:?}" && pwd)" game="${2:?}" apps="${3:?}" out="${4:?}"
env="${5:-prova}"
case "$env" in
    prova) site=https://echoes-prova.layertre.it files=https://echoes-prova-vps.layertre.it; export VEIL_TRIAL=1 ;;
    produzione) site=https://echoes.layertre.it files=https://echoes-vps.layertre.it; unset VEIL_TRIAL
        for one in KEYSTORE KEYSTORE_PASS_FILE UPDATE_KEY; do
            public="VEIL_PUBLIC_$one"
            [ -s "${!public:-}" ] || { echo "$public is missing: the public app needs its own keys" >&2; exit 2; }
            export "VEIL_$one=${!public}"
        done
        export VEIL_PUBLIC=1 ;;
    *) echo 'prova or produzione' >&2; exit 2 ;;
esac
[ ! -e "$out" ] || { echo "$out exists already" >&2; exit 2; }
mkdir -p "$out/app" "$out/log"
out="$(cd "$out" && pwd)"
native() { if command -v cygpath >/dev/null; then cygpath -m "$1"; else echo "$1"; fi; }
work="$(mktemp -d)"
server=
clean() {
    # Windows does not remove a folder in use.
    cd "$repo"
    [ -z "$server" ] || kill "$server" 2>/dev/null || true
    git -C "$repo" worktree remove --force "$work/game" 2>/dev/null || true
    git -C "$repo" worktree remove --force "$work/apps" 2>/dev/null || true
    rm -rf -- "$work"
}
trap clean EXIT
say() { echo "== $(date +%H:%M:%S) $*"; }
# Long and noisy: only the end of a log matters, and only when it goes wrong.
run() { local log="$out/log/$1.txt"; shift; "$@" >"$log" 2>&1 || { tail -40 "$log" >&2; echo "Failed: $*" >&2; exit 1; }; }
git -C "$repo" worktree add -q --detach "$work/game" "$game"
git -C "$repo" worktree add -q --detach "$work/apps" "$apps"

VEIL_VERSION=$(cd "$work/game"; bash scripts/version.sh); export VEIL_VERSION
say 'Installers'
kinds=(windows)
if [ "$env" = produzione ]; then kinds=(android)
elif [ -n "${VEIL_KEYSTORE:-}" ]; then kinds+=(android); else echo 'No key: no Android package'; fi
(cd "$work/apps"; VEIL_SITE="$site" run apps bash scripts/apps.sh "$out/app" "${kinds[@]}")
rm -f "$out"/app/*.zip
offer=(VEIL_APPS="$(native "$out/app")" VEIL_APPS_AT="$files/app")

cd "$work/game"
say 'Game'
godot --headless --import >"$out/log/import.txt" 2>&1 || run import godot --headless --import
mkdir -p build "$work/copy" "$work/site" "$work/plain"
run steady godot --headless --script scripts/steady.gd
run web godot --headless --export-release Web
git archive HEAD | tar -x -C "$work/copy"
run phone bash scripts/phone_pack.sh "$work/copy" "$PWD/build/phone.pck"

say 'Checks of the exported game'
run plain python3 scripts/public_web.py "$work/plain"
port=8791
python3 -m http.server "$port" --bind 127.0.0.1 --directory "$(native "$work/plain")" >/dev/null 2>&1 & server=$!
sleep 2
run render node tests/render.cjs "http://127.0.0.1:$port/"
run parts node tests/parts.cjs "http://127.0.0.1:$port/"
[ ! -f tests/load.cjs ] || run load node tests/load.cjs "http://127.0.0.1:$port/"
kill "$server"; server=

say 'Page and package'
run npm npm ci --prefix accounts
run site env VEIL_ACCOUNT=required "${offer[@]}" python3 scripts/public_web.py "$work/site"
run package bash scripts/vps-package.sh "$env" "$work/site" "$out"

# The page must ask only for what this very build gives to the VPS. The pieces
# of an update are named only where the installed games look, in versione.json.
package="$(cd "$out"; ls veil-"$env"-*.tar.gz)"
(cd "$out"; tar -tzf "$package" | sed -n 's|^files/||p' | grep . | sort) >"$work/given"
grep -ohE "$files/(app/)?[A-Za-z0-9._-]+" "$out/pagina/index.html" "$out/pagina/accesso/index.html" "$out/pagina/versione.json" | sed "s|$files/||" | sort -u >"$work/asked"
(cat "$work/given"; cd "$out"; find app -type f) | sort >"$work/all"
diff "$work/asked" "$work/all" || { echo 'The page and the files do not match' >&2; exit 1; }
(cd "$out"; sha256sum "$package" $(find app pagina -type f | sort) >SHA256.txt)
say "Done: $package"
grep -v pagina/ "$out/SHA256.txt"
