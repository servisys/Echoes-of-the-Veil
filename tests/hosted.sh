#!/usr/bin/env bash
# A private group behind a proxy that ends TLS, asleep when the first one knocks.
set -euo pipefail
umask 077
export XDG_DATA_HOME="$(mktemp -d)"
export XDG_CONFIG_HOME="$XDG_DATA_HOME/config" XDG_CACHE_HOME="$XDG_DATA_HOME/cache"
logs="$XDG_DATA_HOME"
echo "Hosted test logs in $logs"
finish() {
    kill $(jobs -p) 2>/dev/null || true
}
trap finish EXIT
openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj '/CN=localhost' -addext 'subjectAltName=IP:127.0.0.2' -keyout "$logs/key.pem" -out "$logs/cert.pem" 2>/dev/null
python3 scripts/invitations.py wss://127.0.0.2:19347 "$logs/session"

# Without a certificate, and without a word about a proxy, it must not start.
# Nor with both: one of the two would be ignored.
refused() {
    if env "$@" ECHOES_ROSTER="$logs/session/roster.cfg" timeout 40 godot --headless -- --host --private >"$logs/refused" 2>&1; then exit 1; fi
    grep -q 'Private session configuration invalid' "$logs/refused"
    if grep -q 'HOST READY' "$logs/refused"; then exit 1; fi
}
refused ECHOES_BIND=127.0.0.1
refused ECHOES_TLS=off
refused ECHOES_TLS=proxy ECHOES_KEY="$logs/key.pem" ECHOES_CERT="$logs/cert.pem"
echo 'PASS refusals'

python3 tests/front.py "$logs/cert.pem" "$logs/key.pem" 127.0.0.2 &
export ECHOES_CA="$logs/cert.pem" ECHOES_STAY="${HOSTED_STAY:-20}"
jobs=()
for seat in 1 2; do
    ECHOES_INVITE="$(cat "$logs/session/invite-$seat.txt")" timeout "$((ECHOES_STAY + 150))" \
        godot --headless --script res://tests/stay.gd -- --join --private >"$logs/$seat" 2>&1 &
    jobs+=("$!")
done
sleep 25 # Longer than the five attempts of a local group: they must still be knocking.
ECHOES_TLS=proxy ECHOES_ROSTER="$logs/session/roster.cfg" timeout 200 godot --headless -- --host --private >"$logs/host" 2>&1 &
for pid in "${jobs[@]}"; do wait "$pid" || { grep -h STAY "$logs"/{1,2}; exit 1; }; done
grep -h STAY "$logs/1"
for seat in 1 2; do grep -q 'PASS stay' "$logs/$seat"; done
if grep ERROR "$logs"/{1,2}; then exit 1; fi
grep -q 'HOST READY' "$logs/host"
if grep ERROR "$logs/host"; then exit 1; fi
echo 'PASS hosted'
