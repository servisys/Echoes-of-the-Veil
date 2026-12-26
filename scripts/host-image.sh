#!/usr/bin/env bash
# Builds the container of a group host: scripts/host-image.sh [image name]
set -euo pipefail
cd "$(dirname "$0")/.."
image="${1:-veil-host}"
folder=build/host
rm -rf "$folder"
mkdir -p "$folder"
godot --headless --export-release Host
test -s "$folder/game.x86_64"
test -s "$folder/game.pck"
cp server/start.sh "$folder/"
docker build -q -t "$image" -f server/Dockerfile "$folder"
