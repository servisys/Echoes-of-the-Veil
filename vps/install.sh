#!/usr/bin/env bash
# Prepares a Debian 13 machine for the game. Run as root; may be run again, and
# then it only puts back what is missing or old. It publishes nothing.
#   bash install.sh prova echoes-prova.layertre.it
#   bash install.sh produzione echoes.layertre.it
set -euo pipefail
cd "$(dirname "$0")"
stop() { echo "Mi fermo: $*" >&2; exit 1; }
say() { echo "== $*"; }

env="${1:-}" domain="${2:-}"
case "$env" in
    prova) port=8101 group=19348 ;;
    produzione) port=8100 group=19347 ;;
    *) stop "uso: install.sh prova|produzione DOMINIO" ;;
esac
[[ "$domain" =~ ^([a-z0-9-]+\.)+[a-z]+$ ]] || stop "il dominio «$domain» non è valido"
[ "$(id -u)" = 0 ] || stop "serve root"
. /etc/os-release
[ "$ID $VERSION_ID" = "debian 13" ] || stop "è pensato per Debian 13, qui c'è $PRETTY_NAME"

# A firewall set up blindly could cut off something that is already in use here.
ssh_ports="$(sshd -T 2>/dev/null | sed -n 's/^port //p' | sort -u)"
[ -n "$ssh_ports" ] || stop "non trovo la porta di SSH: il firewall potrebbe chiuderti fuori"
if ! ufw status 2>/dev/null | grep -q '^Status: active'; then
    others="$(ss -Hltnp | awk '$4 !~ /^(127\.|\[::1\])/ {print $4, $6}' | while read -r where who; do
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
source_of nodesource https://deb.nodesource.com/gpgkey/nodesource.gpg.key \
    "https://deb.nodesource.com/node_24.x nodistro main"
apt-get update -q
apt-get install -qy caddy nodejs
[ "$(node -p 'process.versions.node.split(".")[0]')" -ge 24 ] || stop "Node è troppo vecchio: $(node -v)"

say "Aggiornamenti automatici, con riavvio notturno solo quando serve"
cat >/etc/apt/apt.conf.d/52veil <<'APT'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
Unattended-Upgrade::Origins-Pattern { "site=dl.cloudsmith.io"; "site=deb.nodesource.com"; };
Unattended-Upgrade::Automatic-Reboot "true";
Unattended-Upgrade::Automatic-Reboot-Time "04:30";
APT

say "Utenti e cartelle di «$env»"
for user in "veil-$env" "veil-gruppo-$env"; do
    id "$user" >/dev/null 2>&1 || useradd --system --user-group --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin "$user"
done
install -d -m 755 /srv/veil "/srv/veil/$env" "/srv/veil/$env/releases"
install -d -m 755 /etc/veil /var/lib/veil /var/lib/veil-gruppo
install -d -m 700 /var/backups/veil
install -d -m 700 -o "veil-$env" -g "veil-$env" "/var/lib/veil/$env"
install -d -m 700 -o "veil-gruppo-$env" -g "veil-gruppo-$env" "/var/lib/veil-gruppo/$env"
if [ ! -e "/etc/veil/$env.env" ]; then
    cat >"/etc/veil/$env.env" <<ENV
SITE=https://$domain
PORT=$port
ECHOES_PORT=$group
# Dalla registrazione dell'applicazione in Entra. Non sono segreti.
ENTRA_TENANT=
ENTRA_CLIENT=
ENTRA_AUTHORITY=
ENTRA_ISSUER=
ENTRA_KEYS=
ENV
elif ! grep -qx "SITE=https://$domain" "/etc/veil/$env.env"; then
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
install -m 644 veil.slice 'veil-accounts@.service' 'veil-group@.service' veil-backup.service veil-backup.timer /etc/systemd/system/
systemctl daemon-reload
systemctl enable -q --now veil-backup.timer
systemctl enable -q "veil-accounts@$env"

say "HTTPS"
install -d -m 755 /etc/caddy/siti
# Other sites of this machine keep their own files beside ours.
if ! grep -qx 'import /etc/caddy/siti/\*.caddy' /etc/caddy/Caddyfile 2>/dev/null; then
    [ ! -e /etc/caddy/Caddyfile ] || cp -n /etc/caddy/Caddyfile /etc/caddy/Caddyfile.prima
    if [ ! -e /etc/caddy/Caddyfile ] || grep -q 'root \* /usr/share/caddy' /etc/caddy/Caddyfile; then : >/etc/caddy/Caddyfile; fi
    echo 'import /etc/caddy/siti/*.caddy' >>/etc/caddy/Caddyfile
fi
robots='X-Robots-Tag noindex'
[ "$env" = prova ] || robots='-X-Robots-Tag'
sed "s/@ENV@/$env/g; s/@DOMAIN@/$domain/; s/@PORT@/$port/; s/@GROUP@/$group/; s/@ROBOTS@/$robots/" sito.caddy >"/etc/caddy/siti/veil-$env.caddy"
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
