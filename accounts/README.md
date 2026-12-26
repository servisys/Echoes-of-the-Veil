# Account dei giocatori

Registrazione e accesso con username e password. L'e-mail viene chiesta e custodita, ma per ora non riceve nulla: servirà al recupero dell'accesso.

| File | Cosa fa |
|---|---|
| `server.mjs` | Il servizio: un processo Node, un file SQLite, nessuna dipendenza da installare |
| `page.html` | Le finestre Accedi, Crea un account e Account, sopra il gioco |
| `test.mjs`, `page.test.cjs` | Le prove del servizio e delle finestre |

Finché `ACCOUNTS` in `scripts/public_web.py` è vuoto, il gioco pubblicato non contiene nulla di tutto questo.

## Installazione

Serve Linux con Node 24 LTS o successivo, un nome DNS (sotto è `account.example.org`) e un reverse proxy con il certificato. Il servizio ascolta solo su `127.0.0.1`.

1. Copia `server.mjs` in `/opt/veil-accounts/`, di proprietà di root.
2. Crea `/etc/systemd/system/veil-accounts.service`:

   ```ini
   [Unit]
   Description=Echoes of the Veil, account
   After=network.target

   [Service]
   ExecStart=/usr/bin/node /opt/veil-accounts/server.mjs
   Environment=VEIL_ORIGINS=https://servisys.github.io VEIL_PROXY=1
   Environment=VEIL_DB=/var/lib/veil-accounts/accounts.db
   DynamicUser=yes
   StateDirectory=veil-accounts
   StateDirectoryMode=0700
   ProtectSystem=strict
   ProtectHome=yes
   PrivateDevices=yes
   NoNewPrivileges=yes
   CapabilityBoundingSet=
   RestrictAddressFamilies=AF_INET AF_INET6 AF_UNIX
   MemoryMax=768M
   Restart=on-failure

   [Install]
   WantedBy=multi-user.target
   ```

3. `systemctl enable --now veil-accounts`
4. Metti davanti il proxy. Con Caddy, che si procura da solo il certificato:

   ```
   account.example.org {
       reverse_proxy 127.0.0.1:8787
   }
   ```

   Con nginx servono `proxy_pass http://127.0.0.1:8787;` e `proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;`.
5. Controlla: `curl https://account.example.org/health` risponde `{"ok":true}`.
6. Scrivi l'indirizzo in `ACCOUNTS`, in `scripts/public_web.py`, e pubblica una nuova versione del gioco.

| Variabile | Predefinito | Significato |
|---|---|---|
| `VEIL_ORIGINS` | `https://servisys.github.io` | Siti che possono chiamare il servizio dal browser, separati da virgole |
| `VEIL_DB` | `accounts.db` | Il file dei dati |
| `VEIL_HOST`, `VEIL_PORT` | `127.0.0.1`, `8787` | Dove ascolta |
| `VEIL_PROXY` | spento | `1` prende l'indirizzo del client dall'ultimo valore di `X-Forwarded-For`. Va acceso solo dietro un proxy, altrimenti chiunque può falsificarlo; senza, dietro un proxy, tutti i giocatori condividono gli stessi limiti |

**Copia di sicurezza:** `sqlite3 accounts.db ".backup copia.db"`. Copiare il solo file mentre il servizio gira può perdere le ultime scritture. La copia contiene e-mail e hash: va cifrata.

## Sicurezza

- **Password:** scrypt con N=2^17, r=8, p=1 e sale di 16 byte, la prima scelta OWASP per scrypt. I parametri sono scritti accanto a ogni hash, quindi si possono alzare senza azzerare le password. Ogni calcolo occupa 128 MB: ne girano al massimo due insieme, gli altri aspettano.
- **Regole:** almeno 15 caratteri, il minimo di NIST SP 800-63B-4 quando la password è l'unico fattore, e nessun obbligo di maiuscole o simboli. Sono rifiutate ripetizioni, sequenze, poche password comuni, username ed e-mail. Non c'è il confronto con le password già trapelate, che NIST chiede.
- **Sessioni:** token casuale di 256 bit, nel database solo il suo SHA-256. Scade dopo 30 giorni senza uso, al massimo dieci per account. Cambiare password chiude tutte le altre.
- **Tentativi:** 8 errori per username e indirizzo in 15 minuti, 30 per indirizzo in 15 minuti, 100 per username in un'ora, 5 registrazioni per indirizzo in un'ora. Gli indirizzi IPv6 contano per /64. I contatori stanno in memoria e si azzerano al riavvio. Chi sbaglia apposta 100 volte da molti indirizzi può bloccare per un'ora l'ingresso di uno username; chi è già dentro continua.
- **Che cosa trapela:** uno username sbagliato riceve la stessa risposta, nello stesso tempo, di una password sbagliata. La registrazione rivela invece se uno username è preso. Un'e-mail già usata non viene segnalata: più account possono averla.
- **Registro:** una riga `wrong-password <indirizzo>` per ogni errore, adatta a fail2ban. Mai username, e-mail o password.
- **Il token sta nella memoria del browser**, non in un cookie HttpOnly, perché gioco e servizio sono su domini diversi e Safari blocca i cookie di terze parti. Ogni altro sito pubblicato sotto `servisys.github.io` può leggere quella memoria. Si risolve portando gioco e servizio su due sottodomini dello stesso dominio.

## Prima di aprirlo a tutti

- L'e-mail non è verificata: chi scrive il recupero deve farla confermare (`email_checked`) prima di usarla.
- Servono l'informativa sulla privacy e un indirizzo di contatto. Si conservano username, e-mail, hash della password, data di registrazione e della dichiarazione di maggiore età. «Elimina account» cancella tutto dal database, non dalle copie di sicurezza.
- I personaggi restano sul dispositivo: l'account non li porta ancora con sé.

## Prove

```
node --test accounts/test.mjs
CHROMIUM=/percorso/di/chromium node accounts/page.test.cjs [cartella per le immagini]
```

Per provarlo nel gioco: `VEIL_ORIGINS=http://127.0.0.1:8000 node accounts/server.mjs`, poi `VEIL_ACCOUNTS=http://127.0.0.1:8787 python3 scripts/public_web.py <cartella>` e un server Web su quella cartella, porta 8000.
