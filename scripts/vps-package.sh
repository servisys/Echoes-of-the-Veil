#!/usr/bin/env bash
# Packs one version for the VPS: scripts/vps-package.sh prova|produzione SITE OUT
#   SITE  the folder prepared by scripts/public_web.py for that environment
#   OUT   the folder that receives the package; prints its name and its SHA256
# On the machine it is installed by "veil pubblica". See vps/README.md.
set -euo pipefail
cd "$(dirname "$0")/.."
env="${1:?}" site="$(cd "${2:?}" && pwd)" out="$(cd "${3:?}" && pwd)"
[[ "$env" = prova || "$env" = produzione ]] || { echo 'prova or produzione' >&2; exit 2; }
test -s "$site/index.html"
test -s accounts/server.mjs
[ -z "$(git status --porcelain --untracked-files=no)" ] || { echo 'Commit first: a package carries the name of its commit' >&2; exit 1; }
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
version="$(git rev-parse --short=10 HEAD)"
mkdir "$work/host" "$work/accounts"
echo "$env" >"$work/AMBIENTE"
echo "$version" >"$work/VERSIONE"
cp -r "$site" "$work/site"
git archive HEAD accounts | tar -x -C "$work"
rm -f "$work"/accounts/*test*
(cd "$work/accounts" && npm ci --omit=dev --ignore-scripts --no-audit --no-fund >&2)
mkdir -p build/host
rm -f build/host/*
godot --headless --export-release Host >&2
test -s build/host/game.pck
cp build/host/game.x86_64 build/host/game.pck "$work/host/"
# invitations.py refuses to write inside the folder above its own.
cp scripts/invitations.py "$work/host/"
chmod 755 "$work/host/game.x86_64"
file="$out/veil-$env-$version.tar.gz"
tar -C "$work" --owner=0 --group=0 -czf "$file" AMBIENTE VERSIONE site accounts host
echo "$file $(du -m "$file" | cut -f1) MB"
sha256sum "$file" | cut -d' ' -f1
