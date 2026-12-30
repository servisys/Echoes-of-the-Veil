# Il gioco sul VPS

Il gioco sta in due posti. La pagina, le musiche e l'accesso sono sul Worker di Cloudflare, a `echoes.layertre.it`. Questa macchina, Debian 13, dà i file pesanti e il gruppo online a `echoes-vps.layertre.it`, un nome che **non** passa dal proxy di Cloudflare: le loro condizioni non ammettono molti file grandi. Per la prova i nomi sono `echoes-prova` ed `echoes-prova-vps`.

| Pezzo | Dove | Chi lo esegue |
|---|---|---|
| Caddy: HTTPS, file pesanti, inoltro | porte 80 e 443, `/etc/caddy/siti/veil-*.caddy` | `caddy` |
| Un gruppo online da quattro | `/gruppo`, solo su 127.0.0.1 | `veil-gruppo-AMBIENTE` |
| Progressi del gruppo | `/var/lib/veil-gruppo/AMBIENTE` | solo il suo utente |
| Versioni | `/srv/veil/AMBIENTE/releases`, `current` è quella in uso | root |
| File serviti, delle ultime versioni | `/srv/veil/AMBIENTE/files` | root |
| Installatori e pezzi degli aggiornamenti | `/srv/veil/AMBIENTE/app` | root |
| Impostazioni | `/etc/veil` | root |

Account e personaggi non passano da qui.

I servizi del gioco stanno insieme in `veil.slice`: al massimo 4 core e 6 GB. Altri siti possono avere un loro file in `/etc/caddy/siti`. Caddy, e quindi le porte 80 e 443, resta condiviso.

## Comandi

`bash install.sh AMBIENTE NOME-DEL-VPS NOME-DEL-GIOCO` prepara la macchina e si può ripetere. Non pubblica nulla. Si ferma se il firewall chiuderebbe un servizio già in ascolto.

| Comando | Cosa fa |
|---|---|
| `veil stato` | Servizi, spazio, ultima copia |
| `veil pubblica AMBIENTE FILE\|URL SHA256` | Controlla il pacchetto, copia i progressi, installa, rilegge ogni file. Se qualcosa non va rimette la versione di prima |
| `veil app AMBIENTE FILE\|URL SHA256` | Mette in linea a `/app/NOME`, a parte dal gioco, un installatore o i pezzi (`.pezzi`) da cui il gioco installato prende solo ciò che è cambiato. Tiene gli ultimi due per tipo. Un nome già in linea non cambia contenuto |
| `veil torna AMBIENTE` | Versione precedente, con i dati di adesso. La pagina sul Worker si riporta indietro a parte |
| `veil copia AMBIENTE\|tutti` | Copia cifrata; parte da sola ogni notte alle 3:20 |
| `veil ripristina AMBIENTE COPIA CHIAVE` | Rimette i dati di una copia e mette da parte quelli presenti |
| `veil gruppo AMBIENTE accendi\|spegni` | Gruppo online e i suoi quattro inviti |
| `veil chiudi-ssh` | SSH solo con chiave. Si rifiuta se non ne trova una |

## Copie

Le copie sono cifrate con una chiave pubblica di [age](https://github.com/FiloSottile/age). La macchina non può riaprirle: la chiave privata sta altrove e, se si perde, le copie non servono più. Restano 14 giorni sul VPS e 30 fuori, se `REMOTE` è impostato, poi si cancellano. Contengono i progressi e gli inviti del gruppo; account e personaggi hanno le loro copie su Cloudflare.

## Aggiornamenti

Debian e Caddy si aggiornano da soli, con riavvio alle 4:30 solo quando serve. `scripts/vps-package.sh` prepara insieme la pagina e il pacchetto: si pubblica prima il pacchetto qui, poi la pagina. `tests/vps.sh` prova tutto il percorso in un Debian 13 con systemd, dove però `apt`, `ufw`, `sshd` e `rclone` sono finti.
