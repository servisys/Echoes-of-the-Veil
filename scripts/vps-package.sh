#!/usr/bin/env bash
# Divides one version between its two places:
#   scripts/vps-package.sh prova|produzione SITE OUT
#   SITE  the folder prepared by scripts/public_web.py for that environment
#   OUT   an empty folder: receives "pagina", for the Worker, and the package of
#         the VPS; prints the name of the package and its SHA256
# Publish the VPS first, with "veil pubblica", and the page after. See vps/README.md.
set -euo pipefail
cd "$(dirname "$0")/.."
env="${1:?}" site="$(cd "${2:?}" && pwd)" out="$(cd "${3:?}" && pwd)"
case "$env" in
    prova) host=echoes-prova-vps.layertre.it ;;
    produzione) host=echoes-vps.layertre.it ;;
    *) echo 'prova or produzione' >&2; exit 2 ;;
esac
[ -z "$(git status --porcelain --untracked-files=no)" ] || { echo 'Commit first: a package carries the name of its commit' >&2; exit 1; }
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
version="$(git rev-parse --short=10 HEAD)"
python3 scripts/vps_split.py "$site" "https://$host" "$work" >&2
mkdir "$work/host"
echo "$env" >"$work/AMBIENTE"
echo "$version" >"$work/VERSIONE"
mkdir -p build/host
rm -f build/host/*
godot --headless --export-release Host >&2
test -s build/host/game.pck
cp build/host/game.x86_64 build/host/game.pck "$work/host/"
# invitations.py refuses to write inside the folder above its own.
cp scripts/invitations.py "$work/host/"
chmod 755 "$work/host/game.x86_64"
mv "$work/pagina" "$out/pagina"
file="$out/veil-$env-$version.tar.gz"
tar -C "$work" --owner=0 --group=0 -czf "$file" AMBIENTE VERSIONE files host
echo "$file $(du -m "$file" | cut -f1) MB"
sha256sum "$file" | cut -d' ' -f1
