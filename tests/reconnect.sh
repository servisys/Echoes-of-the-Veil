#!/usr/bin/env bash
set -eu
export XDG_DATA_HOME="$(mktemp -d)"
export XDG_CONFIG_HOME="$XDG_DATA_HOME/config"
export XDG_CACHE_HOME="$XDG_DATA_HOME/cache"
echo "Test logs in $XDG_DATA_HOME"
await_line() {
    for attempt in {1..150}; do
        if grep -q "$2" "$XDG_DATA_HOME/$1"; then return; fi
        sleep 0.1
    done
    cat "$XDG_DATA_HOME/$1"
    exit 1
}
start_host() {
    timeout 45 godot --headless -- --host > "$XDG_DATA_HOME/$1" 2>&1 &
    host=$!
    trap 'kill "$host" 2>/dev/null || true' EXIT
    await_line "$1" "HOST READY"
}
stop_host() {
    kill "$host"
    wait "$host" || true
    trap - EXIT
}
start_host first
timeout 35 godot --headless --script res://tests/reconnect.gd -- --join > "$XDG_DATA_HOME/client" 2>&1 &
client=$!
await_line client PAUSED
timeout 9 godot --headless --script res://tests/reconnect.gd -- --join --duplicate > "$XDG_DATA_HOME/duplicate" 2>&1
await_line duplicate "PASS duplicate"
await_line client "PASS resumed"
stop_host
start_host second
wait "$client"
stop_host
await_line client "PASS restarted"
cat "$XDG_DATA_HOME"/{duplicate,client}
if grep ERROR "$XDG_DATA_HOME"/{first,second,duplicate,client}; then exit 1; fi
