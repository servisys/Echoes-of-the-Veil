#!/bin/sh
# The first process of a container does not hear a request to stop unless it asks
# to: this one does, and passes it on. The game saves at each event, not on exit.
/srv/game.x86_64 --headless -- --host --private &
game=$!
trap 'kill -TERM "$game" 2>/dev/null' TERM INT
wait "$game"
code=$?
wait "$game" 2>/dev/null
echo "HOST STOPPED"
[ "$code" = 143 ] && exit 0
exit "$code"
