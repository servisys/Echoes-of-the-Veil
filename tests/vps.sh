#!/usr/bin/env bash
# The installation of the VPS, from an empty Debian 13 to a restored copy, in a
# container with systemd. Needs docker, godot, and age with age-keygen in the PATH.
set -euo pipefail
cd "$(dirname "$0")/.."
work="$(mktemp -d)"
box="veil-vps-$$"
trap 'docker rm -f "$box" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
cp -r tests/vps "$work/image"
cp "$(command -v age)" "$(command -v age-keygen)" "$work/image/"
docker build -q -t veil-vps "$work/image" >/dev/null
[ -s build/host/game.pck ] || { mkdir -p build/host; godot --headless --export-release Host >"$work/export" 2>&1; }

# Three packages: a good one, one whose service does not start, and another good.
for v in uno rotto due; do
    p="$work/$v"
    mkdir -p "$p/site/accesso" "$p/accounts" "$p/host"
    echo prova >"$p/AMBIENTE"; echo "$v" >"$p/VERSIONE"
    echo "pagina $v" >"$p/site/index.html"; echo ingresso >"$p/site/accesso/index.html"
    echo pacco >"$p/site/veil-0123456789abcdef.pck.0"
    sed "s/VERSION_IS_BROKEN/$([ $v = rotto ] && echo true || echo false)/" tests/vps/server.mjs >"$p/accounts/server.mjs"
    cp build/host/game.x86_64 build/host/game.pck scripts/invitations.py "$p/host/"
    tar -C "$p" -czf "$work/$v.tar.gz" .
    sha256sum "$work/$v.tar.gz" | cut -d' ' -f1 >"$work/$v.sum"
done
docker run -d --name "$box" --privileged --cgroupns=host -v /sys/fs/cgroup:/sys/fs/cgroup:rw --add-host echoes-prova.layertre.it:127.0.0.1 \
    -v "$PWD:/game:ro" -v "$work:/pacchi:ro" -v "$(readlink -f "$(command -v godot)"):/usr/bin/godot:ro" veil-vps >/dev/null
at() { docker exec "$box" bash -c "$1"; }
no() { if at "$1" >"$work/no" 2>&1; then echo "Should have refused: $1"; exit 1; fi; grep -q "$2" "$work/no" || { cat "$work/no"; exit 1; }; }
is() { local got; got="$(at "$1")"; [[ "$got" == *"$2"* ]] || { echo "Expected «$2» from: $1"; echo "$got"; exit 1; }; }
site=https://echoes-prova.layertre.it
sleep 4

at 'python3 -m http.server 5432 >/dev/null 2>&1 & echo $! >/run/other; sleep 1'
no 'bash /game/vps/install.sh prova echoes-prova.layertre.it' 'chiuderebbe questi servizi'
at 'kill $(cat /run/other)'; sleep 1
no 'bash /game/vps/install.sh prova "x; y"' 'non è valido'
at 'bash /game/vps/install.sh prova echoes-prova.layertre.it' >"$work/install" 2>&1 || { cat "$work/install"; exit 1; }
at 'bash /game/vps/install.sh prova echoes-prova.layertre.it && bash /game/vps/install.sh produzione echoes.layertre.it' >"$work/install" 2>&1 || { cat "$work/install"; exit 1; }
is 'grep -c "import /etc/caddy/siti" /etc/caddy/Caddyfile; grep local_certs /etc/caddy/Caddyfile' $'1\n\tlocal_certs'
echo 'PASS install'

sum() { cat "$work/$1.sum"; }
no "veil pubblica prova /pacchi/uno.tar.gz $(sum uno)" 'manca ENTRA_TENANT'
at 'sed -i "s/^\\(ENTRA_[A-Z]*\\)=.*/\\1=https:\\/\\/entra.example/" /etc/veil/prova.env /etc/veil/produzione.env'
no "veil pubblica prova /pacchi/uno.tar.gz $(sum due)" 'non corrisponde'
no "veil pubblica produzione /pacchi/uno.tar.gz $(sum uno)" 'questo pacchetto è per'
at "veil pubblica prova /pacchi/uno.tar.gz $(sum uno)"
is "curl -sk $site/" 'pagina uno'
is "curl -skI $site/" 'x-robots-tag: noindex'
is "curl -skI $site/veil-0123456789abcdef.pck.0" 'immutable'
is "curl -skI $site/accesso/" 'x-frame-options: DENY'
is "curl -sk -X POST -H 'Origin: $site' -H 'Cookie: __Host-veil=a' $site/api/prima" '"cookie":"__Host-veil=a","path":"/api/prima"'
is "head -c 4000000 /dev/zero | curl -sk -o /dev/null -w '%{http_code}' --data-binary @- $site/api/peso" '413'
is "curl -sI http://echoes-prova.layertre.it/" 'Location: https://'
echo 'PASS publish'

no "veil pubblica prova /pacchi/due.tar.gz $(sum due)" 'manca la chiave pubblica'
at 'age-keygen -o /root/chiave 2>/dev/null; mkdir -p /tmp/fuori
    sed -i "s/^RECIPIENT=.*/RECIPIENT=$(age-keygen -y /root/chiave)/; s/^REMOTE=.*/REMOTE=lontano:fuori/" /etc/veil/backup.conf'
no "veil pubblica prova /pacchi/rotto.tar.gz $(sum rotto)" 'È tornata quella di prima'
is "curl -sk $site/ && curl -sk $site/api/x" 'pagina uno'
at "veil pubblica prova /pacchi/due.tar.gz $(sum due)" >/dev/null
is "curl -sk $site/" 'pagina due'
at 'veil torna prova' >/dev/null
is "curl -sk $site/ && curl -sk $site/api/x" '/api/prima'
no 'veil torna prova' 'non c.è una versione precedente'
echo 'PASS back'

# A person in the online group, through Caddy, with the real game.
at 'veil gruppo prova accendi' >/dev/null
at 'cp -r /var/lib/caddy/.local/share/caddy/pki/authorities/local/root.crt /tmp/ca.crt; chmod 644 /tmp/ca.crt; cp -r /game /tmp/game'
at 'cd /tmp/game && ECHOES_CA=/tmp/ca.crt ECHOES_STAY=10 ECHOES_INVITE="$(cat /etc/veil/prova-inviti/invite-1.txt)" XDG_DATA_HOME=/tmp/player \
    timeout 160 godot --headless --script res://tests/stay.gd -- --join --private' >"$work/stay" 2>&1 || { tail -20 "$work/stay"; at 'journalctl -u veil-group@prova -n 20 --no-pager'; exit 1; }
grep -h STAY "$work/stay"
echo 'PASS group'

saved='/var/lib/veil-gruppo/prova/godot/app_userdata/Echoes of the Veil/private-party.cfg'
at "echo '[social]' | runuser -u veil-gruppo-prova -- tee '$saved'" >/dev/null
at 'veil copia tutti' >/dev/null
at "echo rovinato >'$saved'"
is 'ls /tmp/fuori' 'prova-'
at 'grep -rqa "api/prima" /tmp/fuori && exit 1 || exit 0'
at "curl -sk -X POST $site/api/dopo >/dev/null; cp \$(ls /tmp/fuori/prova-* | tail -1) /root/copia.age; age-keygen -o /root/altra 2>/dev/null"
no 'veil ripristina prova /root/copia.age /root/altra' 'la chiave non apre'
is "curl -sk $site/api/x" '/api/dopo'
at 'veil ripristina prova /root/copia.age /root/chiave' >/dev/null
is "curl -sk $site/api/x" '"notes":["/api/prima"]'
is "systemctl is-active veil-group@prova; stat -c %U '$saved'; cat '$saved'" $'active\nveil-gruppo-prova\n[social]'
echo 'PASS restore'

no 'veil chiudi-ssh' 'resteresti fuori'
at 'mkdir -p -m 700 /root/.ssh; echo "ssh-ed25519 AAAA prova" >/root/.ssh/authorized_keys
    printf "[Service]\nType=oneshot\nRemainAfterExit=yes\nExecStart=/bin/true\nExecReload=/bin/true\n" >/etc/systemd/system/ssh.service
    systemctl daemon-reload; systemctl start ssh; veil chiudi-ssh' >/dev/null
is 'cat /etc/ssh/sshd_config.d/00-veil.conf' 'PasswordAuthentication no'
# Neither of the two can read what belongs to the other, nor the invites.
no 'runuser -u veil-gruppo-prova -- ls /var/lib/veil/prova' 'denied'
no 'runuser -u veil-prova -- ls /etc/veil/prova-inviti' 'denied'
no 'runuser -u caddy -- ls /var/backups/veil' 'denied'
is 'ss -Hltn | grep -E ":(8101|19348) " | grep -vc 127.0.0.1 || true' '0'
at 'veil stato; systemd-analyze security --no-pager veil-accounts@prova veil-group@prova | tail -3'
docker restart -t 20 "$box" >/dev/null; sleep 12
is "curl -sk $site/api/x" '/api/prima'
echo 'PASS vps'
