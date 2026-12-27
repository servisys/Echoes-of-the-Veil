#!/usr/bin/env bash
# Prepares a Debian 13 machine for the game. Run as root; may be run again, and
# then it only puts back what is missing or old. It publishes nothing.
#   bash install.sh prova echoes-prova-vps.layertre.it echoes-prova.layertre.it
#   bash install.sh produzione echoes-vps.layertre.it echoes.layertre.it
# The first name is of this machine, the second of the page of the game.
set -euo pipefail
cd "$(dirname "$0")"
stop() { echo "Mi fermo: $*" >&2; exit 1; }
say() { echo "== $*"; }

env="${1:-}" domain="${2:-}" game="${3:-}"
case "$env" in
    prova) group=19348 ;;
    produzione) group=19347 ;;
    *) stop "uso: install.sh prova|produzione NOME-DEL-VPS NOME-DEL-GIOCO" ;;
esac
for name in "$domain" "$game"; do
    [[ "$name" =~ ^([a-z0-9-]+\.)+[a-z]+$ ]] || stop "il nome «$name» non è valido"
done
[ "$domain" != "$game" ] || stop "il VPS e il gioco vogliono due nomi diversi"
[ "$(id -u)" = 0 ] || stop "serve root"
. /etc/os-release
[ "$ID $VERSION_ID" = "debian 13" ] || stop "è pensato per Debian 13, qui c'è $PRETTY_NAME"

# A firewall set up blindly could cut off something that is already in use here.
ssh_ports="$(sshd -T 2>/dev/null | sed -n 's/^port //p' | sort -u)"
[ -n "$ssh_ports" ] || stop "non trovo la porta di SSH: il firewall potrebbe chiuderti fuori"
if ! ufw status 2>/dev/null | grep -q '^Status: active'; then
    # Port 5355 of systemd-resolved finds names on a local network: closed is better.
    others="$(ss -Hltnp | awk '$4 !~ /^(127\.|\[::1\])/ && !($4 ~ /:5355$/ && $6 ~ /"systemd-resolve"/) {print $4, $6}' | while read -r where who; do
        grep -qx "${where##*:}" <<<"$ssh_ports"$'\n80\n443' || echo "  $where $who"
    done)"
    [ -z "$others" ] || stop "il firewall chiuderebbe questi servizi. Aprili prima con «ufw allow PORTA», attiva ufw e riprova:
$others"
fi
if ! command -v caddy >/dev/null && ss -Hltn | awk '{print $4}' | grep -qE ':(80|443)$'; then
    stop "le porte 80 o 443 sono già di un altro programma"
fi

say "Programmi"
export DEBIAN_FRONTEND=noninteractive
apt-get update -q
apt-get install -qy ca-certificates curl gnupg python3 ufw age rclone unattended-upgrades
source_of() { # name, key, line
    if [ ! -s "/etc/apt/keyrings/$1.gpg" ]; then
        install -d -m 755 /etc/apt/keyrings
        curl -fsSL "$2" | gpg --dearmor --yes -o "/etc/apt/keyrings/$1.gpg"
        chmod 644 "/etc/apt/keyrings/$1.gpg"
    fi
    echo "deb [signed-by=/etc/apt/keyrings/$1.gpg] $3" >"/etc/apt/sources.list.d/$1.list"
}
source_of caddy https://dl.cloudsmith.io/public/caddy/stable/gpg.key \
    "https://dl.cloudsmith.io/public/caddy/stable/deb/debian any-version main"
apt-get update -q
apt-get install -qy caddy

say "Aggiornamenti automatici, con riavvio notturno solo quando serve"
cat >/etc/apt/apt.conf.d/52veil <<'APT'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
Unattended-Upgrade::Origins-Pattern { "site=dl.cloudsmith.io"; };
Unattended-Upgrade::Automatic-Reboot "true";
Unattended-Upgrade::Automatic-Reboot-Time "04:30";
APT

say "Utenti e cartelle di «$env»"
user="veil-gruppo-$env"
id "$user" >/dev/null 2>&1 || useradd --system --user-group --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin "$user"
install -d -m 755 /srv/veil "/srv/veil/$env" "/srv/veil/$env/releases" "/srv/veil/$env/files"
install -d -m 755 /etc/veil /var/lib/veil-gruppo
install -d -m 700 /var/backups/veil
install -d -m 700 -o "$user" -g "$user" "/var/lib/veil-gruppo/$env"
if [ ! -e "/etc/veil/$env.env" ]; then
    cat >"/etc/veil/$env.env" <<ENV
HOST=$domain
ECHOES_PORT=$group
ENV
elif ! grep -qx "HOST=$domain" "/etc/veil/$env.env"; then
    stop "/etc/veil/$env.env parla di un altro indirizzo: correggilo a mano se è voluto"
fi
if [ ! -e /etc/veil/backup.conf ]; then
    cat >/etc/veil/backup.conf <<'CONF'
# La chiave pubblica di age, che comincia con age1. Quella privata NON va qui.
RECIPIENT=
# Dove mandare le copie fuori da questa macchina, nella forma di rclone: nome:cartella
REMOTE=
CONF
    chmod 600 /etc/veil/backup.conf
fi

say "Servizi"
install -m 755 veil /usr/local/sbin/veil
install -m 644 veil.slice 'veil-group@.service' veil-backup.service veil-backup.timer /etc/systemd/system/
systemctl daemon-reload
systemctl enable -q --now veil-backup.timer

say "HTTPS"
install -d -m 755 /etc/caddy/siti
# Other sites of this machine keep their own files beside ours.
if ! grep -qx 'import /etc/caddy/siti/\*.caddy' /etc/caddy/Caddyfile 2>/dev/null; then
    [ ! -e /etc/caddy/Caddyfile ] || cp -n /etc/caddy/Caddyfile /etc/caddy/Caddyfile.prima
    if [ ! -e /etc/caddy/Caddyfile ] || grep -q 'root \* /usr/share/caddy' /etc/caddy/Caddyfile; then : >/etc/caddy/Caddyfile; fi
    echo 'import /etc/caddy/siti/*.caddy' >>/etc/caddy/Caddyfile
fi
sed "s/@ENV@/$env/g; s/@DOMAIN@/$domain/; s/@GAME@/$game/; s/@GROUP@/$group/" sito.caddy >"/etc/caddy/siti/veil-$env.caddy"
runuser -u caddy -- caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile >/dev/null 2>&1 ||
    { runuser -u caddy -- caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile || true; stop "la configurazione di Caddy non è valida"; }
systemctl enable -q caddy
systemctl reload-or-restart caddy

say "Firewall"
for p in $ssh_ports; do ufw allow "$p/tcp" >/dev/null; done
ufw allow 80/tcp >/dev/null
ufw allow 443 >/dev/null
ufw default deny incoming >/dev/null
ufw --force enable >/dev/null

say "Fatto. Stato:"
veil stato || true
