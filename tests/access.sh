#!/usr/bin/env bash
set -euo pipefail
umask 077
export XDG_DATA_HOME="$(mktemp -d)"
export XDG_CONFIG_HOME="$XDG_DATA_HOME/config" XDG_CACHE_HOME="$XDG_DATA_HOME/cache"
echo "Access test logs in $XDG_DATA_HOME"
folder="$XDG_DATA_HOME/session"
url=wss://127.0.0.1:19347
export ECHOES_CERT="$XDG_DATA_HOME/cert.pem" ECHOES_KEY="$XDG_DATA_HOME/key.pem"
export ECHOES_ROSTER="$folder/roster.cfg" ECHOES_BIND=127.0.0.1
openssl req -x509 -newkey rsa:2048 -nodes -days 1 -subj '/CN=localhost' -addext 'subjectAltName=IP:127.0.0.1' -keyout "$ECHOES_KEY" -out "$ECHOES_CERT" 2>/dev/null
python3 scripts/invitations.py "$url" "$folder"
timeout 70 godot --headless -- --host --private >"$XDG_DATA_HOME/host" 2>&1 &
host=$!
trap 'kill "$host" 2>/dev/null || true' EXIT
await_log() {
    for attempt in {1..120}; do
        if grep -qs "$2" "$XDG_DATA_HOME/$1"; then return; fi
        sleep .1
    done
    echo "Missing $2 in $1"
    exit 1
}
await_log host 'HOST READY'
unset ECHOES_KEY ECHOES_ROSTER
export ECHOES_CA="$ECHOES_CERT"
old="$(cat "$folder/invite-1.txt")"
second="$(cat "$folder/invite-2.txt")"
client() {
    timeout 42 godot --headless --script res://tests/access.gd -- --join --private "$@"
}
export ECHOES_INVITE="$old"
client >"$XDG_DATA_HOME/first" 2>&1 &
first=$!
await_log first 'FIRST READY'
export ECHOES_INVITE="$second"
client --observer >"$XDG_DATA_HOME/observer" 2>&1 &
observer=$!
await_log observer 'PAIR READY'
# During an incomplete roster update, no new player may join.
mv "$folder/roster.cfg" "$folder/pending.cfg"
await_log host 'New admissions suspended'
ECHOES_INVITE="$(cat "$folder/invite-4.txt")" timeout 12 godot --headless --script res://tests/private.gd -- --join --private --deny >"$XDG_DATA_HOME/incomplete" 2>&1
grep 'PASS denied' "$XDG_DATA_HOME/incomplete"
mv "$folder/pending.cfg" "$folder/roster.cfg"
python3 scripts/invitations.py --revoke 1 "$folder"
await_log observer 'REVOKED PEER LEFT'
wait "$first"
check_denied() {
    ECHOES_INVITE="$old" timeout 12 godot --headless --script res://tests/private.gd -- --join --private --deny >"$XDG_DATA_HOME/$1" 2>&1
    grep 'PASS denied' "$XDG_DATA_HOME/$1"
}
check_denied disabled
python3 scripts/invitations.py --renew 1 "$url" "$folder"
[[ "$second" == "$(cat "$folder/invite-2.txt")" ]]
for attempt in {1..60}; do
    if [[ $(grep -c 'ACCESS UPDATED 1' "$XDG_DATA_HOME/host") -ge 2 ]]; then break; fi
    sleep .1
done
check_denied stale
export ECHOES_INVITE="$(cat "$folder/invite-1.txt")"
client --renewed >"$XDG_DATA_HOME/renewed" 2>&1
wait "$observer"
for name in first observer renewed; do grep PASS "$XDG_DATA_HOME/$name"; done
if grep ERROR "$XDG_DATA_HOME"/{first,observer,renewed,host}; then exit 1; fi
# A fresh identity must not inherit the previous resident's role or guild.
python3 scripts/invitations.py --assign 1 5 "$url" "$folder"
for attempt in {1..60}; do
    if [[ $(grep -c 'ACCESS UPDATED 1' "$XDG_DATA_HOME/host") -ge 3 ]]; then break; fi
    sleep .1
done
export ECHOES_INVITE="$(cat "$folder/invite-1.txt")"
client --newcomer >"$XDG_DATA_HOME/newcomer" 2>&1
grep 'PASS newcomer' "$XDG_DATA_HOME/newcomer"
if python3 scripts/invitations.py --assign 3 5 "$url" "$folder" 2>/dev/null; then exit 1; fi
python3 scripts/invitations.py --assign 3 1 "$url" "$folder"
await_log host 'ACCESS UPDATED 3'
export ECHOES_INVITE="$(cat "$folder/invite-3.txt")"
client --moved >"$XDG_DATA_HOME/moved" 2>&1
grep 'PASS moved' "$XDG_DATA_HOME/moved"
if grep ERROR "$XDG_DATA_HOME"/{newcomer,moved,host}; then exit 1; fi
