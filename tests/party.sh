#!/usr/bin/env bash
set -eu
export XDG_DATA_HOME="$(mktemp -d)"
export XDG_CONFIG_HOME="$XDG_DATA_HOME/config"
export XDG_CACHE_HOME="$XDG_DATA_HOME/cache"
echo "Test logs in $XDG_DATA_HOME"
run_test() {
    local phase=$1
    timeout 80 godot --headless -- --host > "$XDG_DATA_HOME/$phase-host" 2>&1 &
    host=$!
    trap 'kill "$host" 2>/dev/null || true' EXIT
    for attempt in {1..100}; do
        if grep -q 'HOST READY' "$XDG_DATA_HOME/$phase-host"; then break; fi
        sleep 0.1
    done
    grep -q 'HOST READY' "$XDG_DATA_HOME/$phase-host"
    local clients=()
    for slot in 1 2; do
        timeout 70 godot --headless --script res://tests/client.gd -- --join "--slot=$slot" "--$phase" > "$XDG_DATA_HOME/$phase-$slot" 2>&1 &
        clients+=("$!")
    done
    for pid in "${clients[@]}"; do wait "$pid"; done
    kill "$host"
    wait "$host" || true
    trap - EXIT
    for slot in 1 2; do grep "PASS $phase $slot" "$XDG_DATA_HOME/$phase-$slot"; done
    if grep ERROR "$XDG_DATA_HOME/$phase-"*; then exit 1; fi
}
run_test battle
run_test restore
run_test sigils
