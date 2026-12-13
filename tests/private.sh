#!/usr/bin/env bash
set -eu
umask 077
export XDG_DATA_HOME="$(mktemp -d)"
export XDG_CONFIG_HOME="$XDG_DATA_HOME/config"
export XDG_CACHE_HOME="$XDG_DATA_HOME/cache"
echo "Test logs in $XDG_DATA_HOME"
export ECHOES_CERT="$XDG_DATA_HOME/cert.pem"
export ECHOES_KEY="$XDG_DATA_HOME/key.pem"
export ECHOES_ROSTER="$XDG_DATA_HOME/session/roster.cfg"
export ECHOES_BIND=127.0.0.1
openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj '/CN=localhost' -addext 'subjectAltName=DNS:localhost,IP:127.0.0.1' -keyout "$ECHOES_KEY" -out "$ECHOES_CERT" 2>/dev/null
python3 scripts/invitations.py wss://127.0.0.1:19347 "$XDG_DATA_HOME/session"
timeout 70 godot --headless -- --host --private > "$XDG_DATA_HOME/host" 2>&1 &
host=$!
trap 'kill "$host" 2>/dev/null || true' EXIT
for i in {1..100}; do
    if grep -qs 'HOST READY' "$XDG_DATA_HOME/host"; then break; fi
    sleep 0.1
done
grep 'HOST READY' "$XDG_DATA_HOME/host"
unset ECHOES_KEY ECHOES_ROSTER
run_client() {
    timeout 18 godot --headless --script res://tests/private.gd -- --join --private "$@"
}
export ECHOES_INVITE="$(cat "$XDG_DATA_HOME/session/invite-1.txt")"
unset ECHOES_CA
run_client --deny > "$XDG_DATA_HOME/untrusted" 2>&1
grep 'PASS denied' "$XDG_DATA_HOME/untrusted"
export ECHOES_CA="$ECHOES_CERT"
export ECHOES_INVITE="wss://127.0.0.1:19347#2-${ECHOES_INVITE##*-}"
run_client --deny > "$XDG_DATA_HOME/mismatch" 2>&1
grep 'PASS denied' "$XDG_DATA_HOME/mismatch"
jobs=()
for seat in 1 2; do
    export ECHOES_INVITE="$(cat "$XDG_DATA_HOME/session/invite-$seat.txt")"
    run_client > "$XDG_DATA_HOME/$seat" 2>&1 &
    jobs+=("$!")
done
for pid in "${jobs[@]}"; do wait "$pid"; done
for seat in 1 2; do grep "PASS private $seat" "$XDG_DATA_HOME/$seat"; done
if grep ERROR "$XDG_DATA_HOME"/{1,2}; then exit 1; fi
export ECHOES_INVITE="$(cat "$XDG_DATA_HOME/session/invite-3.txt")"
timeout 14 godot --headless --script res://tests/private_menu.gd > "$XDG_DATA_HOME/menu" 2>&1
grep 'PASS private menu' "$XDG_DATA_HOME/menu"
if grep ERROR "$XDG_DATA_HOME/menu"; then exit 1; fi
