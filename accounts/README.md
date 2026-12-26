# Account di gioco

Si entra con **Layer3 Giochi**, il tenant Microsoft Entra External ID comune a tutti i giochi. Il gioco non vede password. Le regole di partenza sono in [docs/accesso](../docs/accesso/ISTRUZIONI-PER-CODE.md).

## Come funziona

1. La pagina `/accesso/` chiede al servizio un nonce e manda il giocatore su Entra, con codice di scambio e PKCE (libreria MSAL Browser di Microsoft).
2. Entra rimanda alla pagina, che consegna il gettone al servizio e lo dimentica.
3. Il servizio controlla firma RS256, `iss`, `aud`, `tid`, `exp`, età e `nonce`. Un gettone vale una volta sola e solo nel browser che lo ha chiesto.
4. Il servizio apre una sessione sua: cookie `__Host-veil`, `HttpOnly`, `Secure`, `SameSite=Lax`, 90 giorni, rinnovata giocando.
5. Il gioco tiene i personaggi sul dispositivo e li allinea con l'account. Senza rete si continua, e al ritorno parte tutto da solo.

Il gettone viaggia nel corpo della richiesta, mai in `Authorization`. Ogni chiamata deve avere l'origine del gioco, l'intestazione `X-Veil` e JSON: un altro sito non può farla.

## L'obbligo

Una parola sola, `ACCOUNT` in `scripts/public_web.py` o la variabile `VEIL_ACCOUNT` quando si prepara il sito: `off`, `free` (si può anche giocare senza) o `required`. È la pagina a far rispettare l'obbligo: i file del gioco restano scaricabili da chi conosce gli indirizzi, ma senza sessione non si legge e non si scrive niente nell'account.

## Che cosa si conserva

| Tabella | Contenuto | Fino a quando |
| --- | --- | --- |
| `giocatori` | un identificativo nostro, casuale | cancellazione dell'account |
| `accessi` | `tid`, `oid`, email in minuscolo, fornitore, data | cancellazione dell'account |
| `indirizzi` | quale giocatore ha quale email | cancellazione dell'account |
| `sessioni` | impronta del cookie, scadenze | uscita, o 90 giorni senza giocare |
| `personaggi` | i salvataggi, al massimo dieci | finché il giocatore li tiene |
| `riserva` | personaggi e versioni non scelti | trenta giorni |
| `unioni` | quando e quali accessi si sono uniti | cancellazione dell'account |
| `usati`, `attese` | nonce già usati, conferme in corso | pochi minuti; si puliscono al prossimo ingresso |

Mai gettoni, codici, password o nomi veri. CANCELLA IL MIO ACCOUNT svuota tutto subito dal database; nelle copie di sicurezza i dati restano finché quelle non scadono, e l'informativa lo deve dire.

## In Entra

Registrazione `Echoes of the Veil`, solo questa directory, tipo **Applicazione a pagina singola**, senza segreto. Indirizzi di ritorno, con la barra finale:

- `http://localhost:8080/accesso/`
- `https://echoes-prova.layertre.it/accesso/`
- `https://echoes.layertre.it/accesso/`

Poi consenso amministratore, e l'applicazione va aggiunta al flusso utente AccessoGiochi.

## Il servizio

Serve Node 22.13 o più recente, meglio il 24. In `accounts/`: `npm ci --omit=dev`, poi `node server.mjs`. Ascolta su 127.0.0.1, dietro un server web che fa HTTPS e inoltra `/api/`. Un solo processo per database. SIGTERM lo chiude senza perdere niente.

| Variabile | Valore |
| --- | --- |
| `SITE` | l'indirizzo pubblico, senza barra finale |
| `PORT` | la porta locale |
| `DATABASE` | percorso completo del file; lo schema si crea e si aggiorna da solo |
| `ENTRA_TENANT` | ID del tenant |
| `ENTRA_CLIENT` | ID dell'applicazione |
| `ENTRA_AUTHORITY` | `https://layer3giochi.ciamlogin.com/<ID del tenant>` |
| `ENTRA_ISSUER` | `issuer` della configurazione pubblicata |
| `ENTRA_KEYS` | `jwks_uri` della configurazione pubblicata |

Nessuna è segreta. Il file del database invece sì: contiene email. `GET /api/salute` dice se il servizio e il database stanno bene. `node server.mjs --copia <file nuovo>` fa una copia intera mentre si gioca; non copiare il file `.db` da solo.

## Il sito

`npm ci` in `accounts/`, poi `scripts/public_web.py` con `VEIL_ACCOUNT=required`. Senza informativa (`VEIL_PRIVACY`, il suo indirizzo) si ferma; per un ambiente di prova si dichiara `VEIL_TRIAL=1`.

## Prove

- `node --test accounts/test.mjs`: il servizio, con un Entra simulato che firma come quello vero;
- `node accounts/page.test.cjs`: le pagine, in Chromium;
- `node tests/cloud.mjs`: il gioco e il servizio, due dispositivi, senza rete, sessione scaduta;
- `node tests/account.cjs <sito>`: il giro intero con il gioco esportato.

`node accounts/local.mjs <cartella del sito>` apre tutto su `http://localhost:8080/`. Con le variabili `ENTRA_` usa quello vero.
