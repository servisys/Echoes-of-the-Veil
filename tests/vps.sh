#!/usr/bin/env bash
# The installation of the VPS, from an empty Debian 13 to a restored copy, in a
# container with systemd. Needs docker, godot, node with
# playwright, and age with age-keygen in the PATH.
set -euo pipefail
cd "$(dirname "$0")/.."
work="$(mktemp -d)"
box="veil-vps-$$"
trap 'docker rm -f "$box" >/dev/null 2>&1 || true; rm -rf "$work"' EXIT
cp -r tests/vps "$work/image"
cp "$(command -v age)" "$(command -v age-keygen)" "$work/image/"
docker build -q -t veil-vps "$work/image" >/dev/null
[ -s build/host/game.pck ] || { mkdir -p build/host; godot --headless --export-release Host >"$work/export" 2>&1; }

# Three versions of a tiny site, divided as a real one: a good one, one whose
# group does not start, and another good.
name() { sha256sum "$1" | cut -c1-16; }
for v in uno rotto due; do
    p="$work/$v" s="$work/$v-site"
    mkdir -p "$p/host" "$s/music"
    echo "<html><head></head><body>$v</body></html>" >"$s/index.html"; echo canto >"$s/music/valle.mp3"
    printf '\0asm\1\0\0\0' >"$s/index.wasm"; head -c 3000000 /dev/urandom >"$s/pack"
    split -b 2000000 -d -a 1 "$s/pack" "$s/veil-$(name "$s/pack").pck."; rm "$s/pack"
    python3 scripts/vps_split.py "$s" https://echoes-prova-vps.layertre.it "$p" >/dev/null
    echo prova >"$p/AMBIENTE"; echo "$v" >"$p/VERSIONE"
    cp build/host/game.x86_64 build/host/game.pck scripts/invitations.py "$p/host/"
    [ $v = rotto ] && printf '#!/bin/sh\nexit 1\n' >"$p/host/game.x86_64"
    tar -C "$p" -czf "$work/$v.tar.gz" AMBIENTE VERSIONE files host
    sha256sum "$work/$v.tar.gz" | cut -d' ' -f1 >"$work/$v.sum"
done
pack() { basename "$(ls "$work/$1"/files/veil-*.0)"; }
docker run -d --name "$box" --privileged --cgroupns=host -v /sys/fs/cgroup:/sys/fs/cgroup:rw --add-host echoes-prova-vps.layertre.it:127.0.0.1 \
    -v "$PWD:/game:ro" -v "$work:/pacchi:ro" -v "$(readlink -f "$(command -v godot)"):/usr/bin/godot:ro" veil-vps >/dev/null
at() { docker exec "$box" bash -c "$1"; }
no() { if at "$1" >"$work/no" 2>&1; then echo "Should have refused: $1"; exit 1; fi; grep -q "$2" "$work/no" || { cat "$work/no"; exit 1; }; }
is() { local got; got="$(at "$1")"; [[ "$got" == *"$2"* ]] || { echo "Expected «$2» from: $1"; echo "$got"; exit 1; }; }
site=https://echoes-prova-vps.layertre.it game=https://echoes-prova.layertre.it
sleep 4

at 'python3 -m http.server 5432 >/dev/null 2>&1 & echo $! >/run/other; sleep 1'
no 'bash /game/vps/install.sh prova echoes-prova-vps.layertre.it echoes-prova.layertre.it' 'chiuderebbe questi servizi'
at 'kill $(cat /run/other)'; sleep 1
no 'bash /game/vps/install.sh prova "x; y" echoes.layertre.it' 'non è valido'
at 'bash /game/vps/install.sh prova echoes-prova-vps.layertre.it echoes-prova.layertre.it' >"$work/install" 2>&1 || { cat "$work/install"; exit 1; }
at 'bash /game/vps/install.sh prova echoes-prova-vps.layertre.it echoes-prova.layertre.it && bash /game/vps/install.sh produzione echoes-vps.layertre.it echoes.layertre.it' >"$work/install" 2>&1 || { cat "$work/install"; exit 1; }
is 'grep -c "import /etc/caddy/siti" /etc/caddy/Caddyfile; grep local_certs /etc/caddy/Caddyfile' $'1\n\tlocal_certs'
echo 'PASS install'

sum() { cat "$work/$1.sum"; }
no "veil pubblica prova /pacchi/uno.tar.gz $(sum due)" 'non corrisponde'
no "veil pubblica produzione /pacchi/uno.tar.gz $(sum uno)" 'questo pacchetto è per'
at "veil pubblica prova /pacchi/uno.tar.gz $(sum uno)"
is "curl -skI $site/$(pack uno)" 'immutable'
is "curl -skI $site/$(pack uno)" "access-control-allow-origin: $game"
is "curl -skI $site/" "location: $game/"
is "curl -sk -o /dev/null -w '%{http_code}' $site/host/game.pck" '404'
is "curl -skI $site/veil-0123456789abcdef.pck.0 | tr -d '\\r'; echo fine" 'HTTP/2 404'
is "curl -skI $site/veil-0123456789abcdef.pck.0 | grep -ci immutable || true" '0'
is "curl -sI http://echoes-prova-vps.layertre.it/" 'Location: https://'
is "curl -sk -o /dev/null -w '%{http_code}' -H 'Origin: https://altro.example' $site/gruppo" '403'
address="$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$box")"
node tests/vps.cjs "$work/uno/pagina" "$address"
app=Echoes-of-the-Veil
mkdir "$work/app"
for v in 0.9 0.10 0.11; do head -c 200000 /dev/urandom >"$work/app/$app-$v-android.apk"; done
echo altro >"$work/app/gioco.exe"
of() { sha256sum "$1" | cut -d' ' -f1; }
no "veil app prova /pacchi/app/gioco.exe $(of "$work/app/gioco.exe")" 'non è di un installatore'
no "veil app prova /pacchi/app/$app-0.9-android.apk $(sum uno)" 'non corrisponde'
for v in 0.9 0.10 0.11; do at "veil app prova /pacchi/app/$app-$v-android.apk $(of "$work/app/$app-$v-android.apk")" >/dev/null; done
is 'ls /srv/veil/prova/app' "$app-0.10-android.apk"$'\n'"$app-0.11-android.apk"
is "curl -skI $site/app/$app-0.11-android.apk" 'content-disposition: attachment'
is "curl -skI $site/app/$app-0.11-android.apk" 'content-type: application/vnd.android.package-archive'
is "curl -skI $site/app/$app-0.11-android.apk | grep -ci access-control || true" '0'
is "curl -skI $site/app/$app-0.9-android.apk | tr -d '\\r'" 'HTTP/2 404'
is "curl -skI $site/app/$app-0.9-android.apk | grep -ci disposition || true" '0'
# The pieces of an update: taken in ranges, and as many as the installers.
for v in 0.9 0.10 0.11; do
    for kind in windows android; do
        head -c 300000 /dev/urandom >"$work/app/$app-$v-$kind.pezzi"
        at "veil app prova /pacchi/app/$app-$v-$kind.pezzi $(of "$work/app/$app-$v-$kind.pezzi")" >/dev/null
    done
done
is 'ls /srv/veil/prova/app | tr "\n" " "' "$app-0.10-android.apk $app-0.10-android.pezzi $app-0.10-windows.pezzi $app-0.11-android.apk $app-0.11-android.pezzi $app-0.11-windows.pezzi "
is "curl -sk -r 1000-1999 -o /tmp/piece -w '%{http_code} %{size_download} ' $site/app/$app-0.11-windows.pezzi; cmp /tmp/piece <(tail -c +1001 /pacchi/app/$app-0.11-windows.pezzi | head -c 1000) && echo uguali" '206 1000 uguali'
is "curl -skI -H 'Accept-Encoding: gzip, zstd' $site/app/$app-0.11-windows.pezzi | grep -ci content-encoding || true" '0'
is "curl -sk -o /dev/null -w '%{http_code}' $site/app/$app-0.9-windows.pezzi" '404'
is "curl -sk -o /dev/null -w '%{http_code}' $site/app/; curl -sk -o /dev/null -w '%{http_code}' $site/app/gioco.exe" '404404'
echo 'PASS publish'

at 'age-keygen -o /root/chiave 2>/dev/null; mkdir -p /tmp/fuori'
at 'veil gruppo prova accendi' >/dev/null
saved='/var/lib/veil-gruppo/prova/godot/app_userdata/Echoes of the Veil/private-party.cfg'
sleep 5
at "echo '[social]' | runuser -u veil-gruppo-prova -- tee '$saved'" >/dev/null
no "veil pubblica prova /pacchi/due.tar.gz $(sum due)" 'manca la chiave pubblica'
at 'sed -i "s/^RECIPIENT=.*/RECIPIENT=$(age-keygen -y /root/chiave)/; s/^REMOTE=.*/REMOTE=lontano:fuori/" /etc/veil/backup.conf'
no "veil pubblica prova /pacchi/rotto.tar.gz $(sum rotto)" 'È tornata quella di prima'
is 'veil stato' 'uno'
at "veil pubblica prova /pacchi/due.tar.gz $(sum due)" >/dev/null
# A page opened before the change still finds its files.
is "curl -sk -o /dev/null -w '%{http_code}' $site/$(pack uno); curl -sk -o /dev/null -w '%{http_code}' $site/$(pack due)" '200200'
at 'veil torna prova' >/dev/null
is 'veil stato' 'uno'
no 'veil torna prova' 'non c.è una versione precedente'
echo 'PASS back'

# A person in the online group, through Caddy, with the real game.
at 'cp -r /var/lib/caddy/.local/share/caddy/pki/authorities/local/root.crt /tmp/ca.crt; chmod 644 /tmp/ca.crt; cp -r /game /tmp/game'
at 'cd /tmp/game && ECHOES_CA=/tmp/ca.crt ECHOES_STAY=10 ECHOES_INVITE="$(cat /etc/veil/prova-inviti/invite-1.txt)" XDG_DATA_HOME=/tmp/player \
    timeout 160 godot --headless --script res://tests/stay.gd -- --join --private' >"$work/stay" 2>&1 || { tail -20 "$work/stay"; at 'journalctl -u veil-group@prova -n 20 --no-pager'; exit 1; }
grep -h STAY "$work/stay"
echo 'PASS group'

at 'veil copia tutti' >/dev/null
at "echo rovinato >'$saved'"
is 'ls /tmp/fuori' 'prova-'
at 'grep -rqa "social" /tmp/fuori && exit 1 || exit 0'
at "cp \$(ls /tmp/fuori/prova-* | tail -1) /root/copia.age; age-keygen -o /root/altra 2>/dev/null"
no 'veil ripristina prova /root/copia.age /root/altra' 'la chiave non apre'
is "cat '$saved'" 'rovinato'
at 'veil ripristina prova /root/copia.age /root/chiave' >/dev/null
is "systemctl is-active veil-group@prova; stat -c %U '$saved'; cat '$saved'" $'active\nveil-gruppo-prova\n[social]'
echo 'PASS restore'

no 'veil chiudi-ssh' 'resteresti fuori'
at 'mkdir -p -m 700 /root/.ssh; echo "ssh-ed25519 AAAA prova" >/root/.ssh/authorized_keys
    printf "[Service]\nType=oneshot\nRemainAfterExit=yes\nExecStart=/bin/true\nExecReload=/bin/true\n" >/etc/systemd/system/ssh.service
    systemctl daemon-reload; systemctl start ssh; veil chiudi-ssh' >/dev/null
is 'cat /etc/ssh/sshd_config.d/00-veil.conf' 'PasswordAuthentication no'
# The two environments cannot read each other, nor can the web server read them.
no 'runuser -u veil-gruppo-produzione -- ls /var/lib/veil-gruppo/prova' 'denied'
no 'runuser -u caddy -- ls /etc/veil/prova-inviti' 'denied'
no 'runuser -u caddy -- ls /var/backups/veil' 'denied'
is 'ss -Hltn | grep -E ":19348 " | grep -vc 127.0.0.1 || true' '0'
at 'veil stato; systemd-analyze security --no-pager veil-group@prova | tail -2'
docker restart -t 20 "$box" >/dev/null; sleep 12
is "curl -sk -o /dev/null -w '%{http_code}' $site/$(pack uno); systemctl is-active veil-group@prova" '200active'
echo 'PASS vps'
