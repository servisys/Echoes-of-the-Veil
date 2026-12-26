#!/usr/bin/env bash
# Run from the committed game version. --check exercises staging without writing refs.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
case "${1:-}" in --check|--publish) ;; *) echo 'Use --check or --publish' >&2; exit 2;; esac
repo=servisys/Echoes-of-the-Veil
source_sha=$(git rev-parse HEAD)
scratch=$(mktemp -d)
trap 'if [[ -n "${server:-}" ]]; then kill "$server" 2>/dev/null || true; fi; rm -rf -- "$scratch"' EXIT
git fetch origin gh-pages:refs/remotes/origin/gh-pages
base=$(git rev-parse origin/gh-pages)
mkdir -p "$scratch/game/build" "$scratch/site"
git archive "$source_sha" | tar -x -C "$scratch/game"
for file in Godot-LICENSE.txt Godot-COPYRIGHT.txt; do
    git show "$base:$file" > "$scratch/site/$file"
done
(
    cd "$scratch/game"
    # The parallel import of a fresh copy can crash inside the engine. A second
    # run resumes it; the export and every check below stay strict.
    godot --headless --import || godot --headless --import
    godot --headless --export-release Web
    for test in art touch guardians journey traversal salt salt_route residents sigils profiles chorus scenery stride ridge cloister wake archive impact vesper guide party_guide guided_walk resonance paths brina relics treasure sightline collector combat_guide movement satchel descent test_ui_layout camera_keys outfit loot road senzavolto corte torre quality breakage menus gore forms passage bane isola mare secca stiva score factions heroes arts atlas ride lande cenere sale tale duel slow afar craft callings rise party_classes party_fight duel_classes glass visage auras champions champions_fight raid alba; do
        # Only a guard against a hang: the slowest check takes 47 s on a slow machine.
        timeout 150 godot --headless --script "res://tests/$test.gd" 2>&1 | tee "$scratch/test.log"
        grep -q "^PASS $test" "$scratch/test.log"
        if grep -Eq "^(SCRIPT )?ERROR:" "$scratch/test.log"; then exit 1; fi
    done
    mkdir "$scratch/phone"
    git -C "$OLDPWD" archive "$source_sha" | tar -x -C "$scratch/phone"
    bash scripts/phone_pack.sh "$scratch/phone" "$scratch/game/build/phone.pck"
    python3 scripts/public_web.py "$scratch/site"
)
python3 - "$scratch" <<'PY' &
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
from pathlib import Path
import os, sys
root = Path(sys.argv[1])
os.chdir(root/'site')
with ThreadingHTTPServer(('127.0.0.1', 0), SimpleHTTPRequestHandler) as server:
    (root/'port').write_text(str(server.server_port))
    server.serve_forever()
PY
server=$!
for i in {1..100}; do [[ -s "$scratch/port" ]] && break; sleep .1; done
node "$scratch/game/tests/render.cjs" "http://127.0.0.1:$(cat "$scratch/port")/"
node "$scratch/game/tests/parts.cjs" "http://127.0.0.1:$(cat "$scratch/port")/"
# The accounts: the service, the entrance and the characters that travel. The
# published site has none while ACCOUNT in public_web.py is off.
(
    cd "$scratch/game"
    npm ci --prefix accounts --no-audit --no-fund
    node --test accounts/test.mjs
    node accounts/page.test.cjs
    XDG_DATA_HOME="$scratch/data" node tests/cloud.mjs
    VEIL_ACCOUNT=required VEIL_TRIAL=1 VEIL_ENTRA=https://veil-pretended.ciamlogin.com python3 scripts/public_web.py "$scratch/door"
    node tests/account.cjs "$scratch/door"
)
kill "$server"
server=
tree=$(
    export GIT_INDEX_FILE="$scratch/index" GIT_WORK_TREE="$scratch/site" GIT_DIR="$(git rev-parse --absolute-git-dir)"
    cd "$scratch/site"
    git add -f -- .
    git write-tree
)
if [[ "$1" == --check ]]; then echo "Verified $source_sha ($tree)"; exit 0; fi
[[ "$(git ls-remote origin refs/heads/main | cut -f1)" == "$source_sha" ]] || {
    echo 'Only publish the current remote main revision' >&2; exit 1;
}
release=$base
if [[ "$tree" != "$(git rev-parse "$base^{tree}")" ]]; then
    release=$(git commit-tree "$tree" -p "$base" -m "Publish tested Web playtest from $source_sha")
    git push origin "$release:refs/heads/gh-pages"
fi
for i in {1..40}; do
    result=$(gh api "repos/$repo/pages/builds/latest" --jq '.commit+" "+.status')
    if [[ "$result" == "$release built" ]]; then
        echo "Published $release at https://servisys.github.io/Echoes-of-the-Veil/"
        exit 0
    fi
    [[ "$result" == "$release errored" ]] && break
    sleep 5
done
echo "Check GitHub Pages build for $release" >&2
exit 1
