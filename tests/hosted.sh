#!/usr/bin/env bash
# A private group behind a proxy that ends TLS, asleep when the first one knocks.
# With HOSTED_IMAGE=name it runs that container, within the limits of the smallest
# hosted size, in place of the local host.
set -euo pipefail
umask 077
export XDG_DATA_HOME="$(mktemp -d)"
export XDG_CONFIG_HOME="$XDG_DATA_HOME/config" XDG_CACHE_HOME="$XDG_DATA_HOME/cache"
logs="$XDG_DATA_HOME"
echo "Hosted test logs in $logs"
box="veil-hosted-$$"
finish() {
    kill $(jobs -p) 2>/dev/null || true
    if [ -n "${HOSTED_IMAGE:-}" ]; then docker rm -f "$box" >/dev/null 2>&1 || true; fi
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
if [ -n "${HOSTED_IMAGE:-}" ]; then
    mkdir "$logs/roster"
    cp "$logs/session/roster.cfg" "$logs/roster/roster"
    chmod 711 "$logs"
    chmod -R a+rX "$logs/roster"
    docker run -d --name "$box" -p 127.0.0.1:19347:19347 --memory 512m --memory-swap 512m --cpus 0.25 \
        -v "$logs/roster:/roster:ro" "$HOSTED_IMAGE" >/dev/null
else
    ECHOES_TLS=proxy ECHOES_ROSTER="$logs/session/roster.cfg" timeout 200 godot --headless -- --host --private >"$logs/host" 2>&1 &
fi
for pid in "${jobs[@]}"; do wait "$pid" || { grep -h STAY "$logs"/{1,2}; exit 1; }; done
grep -h STAY "$logs/1"
for seat in 1 2; do grep -q 'PASS stay' "$logs/$seat"; done
if grep ERROR "$logs"/{1,2}; then exit 1; fi
if [ -n "${HOSTED_IMAGE:-}" ]; then
    docker stats --no-stream --format 'memory {{.MemUsage}}' "$box"
    docker stop -t 10 "$box" >/dev/null
    docker logs "$box" >"$logs/host" 2>&1
    grep 'HOST STOPPED' "$logs/host"
    test "$(docker inspect -f '{{.State.ExitCode}}' "$box")" = 0
fi
grep -q 'HOST READY' "$logs/host"
if grep ERROR "$logs/host"; then exit 1; fi
echo 'PASS hosted'
