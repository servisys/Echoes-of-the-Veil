# Il gioco sul VPS

Una macchina Debian 13 ospita due ambienti separati, `prova` e `produzione`, ciascuno con il suo indirizzo, i suoi utenti, i suoi dati e le sue versioni.

| Pezzo | Dove | Chi lo esegue |
|---|---|---|
| Caddy: HTTPS, file del gioco, inoltro | porte 80 e 443, `/etc/caddy/siti/veil-*.caddy` | `caddy` |
| Accesso e personaggi | `/api/*`, solo su 127.0.0.1 | `veil-AMBIENTE` |
| Un gruppo online da quattro | `/gruppo`, solo su 127.0.0.1 | `veil-gruppo-AMBIENTE` |
| Dati | `/var/lib/veil/AMBIENTE`, `/var/lib/veil-gruppo/AMBIENTE` | solo il rispettivo utente |
| Versioni | `/srv/veil/AMBIENTE/releases`, `current` è quella in uso | root |
| Impostazioni | `/etc/veil` | root |

I servizi del gioco stanno insieme in `veil.slice`: al massimo 4 core e 6 GB. Altri siti possono avere un loro file in `/etc/caddy/siti`. Caddy, e quindi le porte 80 e 443, resta condiviso.

## Comandi

`bash install.sh AMBIENTE DOMINIO` prepara la macchina e si può ripetere. Non pubblica nulla. Si ferma se il firewall chiuderebbe un servizio già in ascolto.

| Comando | Cosa fa |
|---|---|
| `veil stato` | Servizi, spazio, ultima copia |
| `veil pubblica AMBIENTE FILE\|URL SHA256` | Controlla il pacchetto, copia i dati, installa. Se il servizio non risponde rimette la versione di prima |
| `veil torna AMBIENTE` | Versione precedente, con i dati di adesso |
| `veil copia AMBIENTE\|tutti` | Copia cifrata; parte da sola ogni notte alle 3:20 |
| `veil ripristina AMBIENTE COPIA CHIAVE` | Rimette i dati di una copia e mette da parte quelli presenti |
| `veil gruppo AMBIENTE accendi\|spegni` | Gruppo online e i suoi quattro inviti |
| `veil chiudi-ssh` | SSH solo con chiave. Si rifiuta se non ne trova una |

## Copie

Le copie sono cifrate con una chiave pubblica di [age](https://github.com/FiloSottile/age). La macchina non può riaprirle: la chiave privata sta altrove e, se si perde, le copie non servono più. Restano 14 giorni sul VPS e 30 fuori, se `REMOTE` è impostato, poi si cancellano: contengono email, e chi elimina l'account deve sparire anche da lì.

## Aggiornamenti

Debian, Caddy e Node si aggiornano da soli, con riavvio alle 4:30 solo quando serve. Un pacchetto si prepara con `scripts/vps-package.sh`. `tests/vps.sh` prova tutto il percorso in un Debian 13 con systemd, dove però `apt`, `ufw`, `sshd` e `rclone` sono finti.
