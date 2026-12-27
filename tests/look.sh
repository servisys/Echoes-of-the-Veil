#!/usr/bin/env bash
# The same pictures from the real Web export, in Chromium, with the numbers of
# each: calls and triangles, memory, weight of the download.
# usage: tests/look.sh <folder> [low]     needs godot, node and playwright
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
out=$(realpath -m "$1"); mkdir -p "$out"
scratch=$(mktemp -d)
trap 'kill "${server:-}" 2>/dev/null || true; rm -rf -- "$scratch"' EXIT
mkdir -p "$scratch/game"
git ls-files -co --exclude-standard | tar -c -T - | tar -x -C "$scratch/game"
# The export takes back in the one scene that sets up the pictures.
sed -i 's/exclude_filter="tests\/\*,docs/exclude_filter="docs/' "$scratch/game/export_presets.cfg"
sed -i 's/res:\/\/world.tscn/res:\/\/tests\/look.tscn/' "$scratch/game/project.godot"
cp -r .godot "$scratch/game/" 2>/dev/null || true
mkdir -p "$scratch/game/build"
(cd "$scratch/game"; find tests -type f ! -name 'look.*' -delete; godot --headless --import && godot --headless --export-release Web) > "$scratch/export.log" 2>&1 || { tail -20 "$scratch/export.log"; exit 1; }
(cd "$scratch/game/build"; exec python3 -I -m http.server 3199 --bind 127.0.0.1) >/dev/null 2>&1 &
server=$!
sleep 1
for f in index.pck index.wasm; do printf '%s %s bytes, %s compressed\n' "$f" "$(stat -c%s "$scratch/game/build/$f")" "$(gzip -6 -c "$scratch/game/build/$f" | wc -c)"; done | tee "$out/weight.txt"
node tests/look.cjs http://127.0.0.1:3199/ "$out" "${2:-}" | tee "$out/numbers.txt"
