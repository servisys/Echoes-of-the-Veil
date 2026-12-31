# Account di gioco

Si entra con **Layer3 Giochi**, il tenant Microsoft Entra External ID comune a tutti i giochi. Il gioco non vede password. Le regole di partenza sono in [docs/accesso](../docs/accesso/ISTRUZIONI-PER-CODE.md).

## Come funziona

Un Worker di Cloudflare con un database D1, allo stesso indirizzo della pagina.

1. `/accesso/` chiede `GET /auth/nonce`. Il nonce va in D1 con il motivo del viaggio, vale 30 minuti e una volta sola, e in un cookie di quel browser.
2. La pagina manda il giocatore su Entra con MSAL Browser, in redirezione, con PKCE e quel nonce.
3. Al ritorno `POST /auth/entra` porta l'`id_token`. Il Worker, con la libreria `jose`, controlla firma con le chiavi pubblicate, RS256, `iss`, `aud`, `exp`, età, `tid` e nonce. Poi il gettone si dimentica.
4. Il Worker apre una sessione sua: valore casuale nel cookie `__Host-veil`, `HttpOnly`, `Secure`, `SameSite=Lax`. In D1 sta solo l'impronta SHA-256. Dura 30 giorni, si rinnova giocando, al massimo 180.
5. Il gioco tiene i personaggi sul dispositivo e li allinea con l'account. Senza rete si continua, e al ritorno parte tutto da solo.

## Le app installate

L'app non incontra mai Entra e non ha cookie: la fa entrare la persona, dalla pagina dell'account. È lo schema dei dispositivi di RFC 8628.

1. L'app genera un segreto, 32 byte casuali in base64url (43 caratteri), e manda `POST /auth/app/ask` con `{"app": "windows" | "android" | "ios", "key": <SHA-256 del segreto, in base64url senza =>}`. Riceve `code`, `page`, `seconds` (600) ed `every` (5).
2. Mostra il codice come `BCDF-GHJK` e apre `page` nel browser del sistema.
3. La persona entra come sempre, confronta il codice e conferma. La pagina non conferma mai da sola. Il codice arriva nell'indirizzo e la pagina lo toglie subito; se il collegamento non si apre, si scrive a mano da COLLEGA UN'APP, nella pagina dell'account.
4. L'app chiede `POST /auth/app/ready` ogni `every` secondi: `{"result": "wait"}`, poi `{"result": "in", "player": …, "email": …}`. Un 401 dice che il codice è scaduto o rifiutato: si ricomincia con un segreto nuovo.
5. Da allora il segreto è la sessione dell'app: 30 giorni, rinnovata giocando, al massimo 180. Si chiude con `POST /auth/leave`, o dalla pagina dell'account con SCOLLEGA.

Ogni richiesta dell'app è un POST con JSON, `X-Veil: app` e, dopo la prima, `Authorization: Bearer <segreto>`. Non deve avere `Origin`: una pagina web ne ha sempre uno, e così nessun sito può fingersi un'app. L'app arriva solo a `/auth/app/ask`, `/auth/app/ready`, `/api/sync` e `/auth/leave`: non può unire né cancellare account. Dell'account conosce i personaggi e l'email (`null` se non c'è), che `/api/sync` ripete e il gioco mostra a chi gioca; nell'app sta nello stesso file cifrato del segreto. Il segreto non va nei registri né nei file che si esportano.

## Un dispositivo alla volta

Con un account si gioca da un posto solo, e vince l'ultimo che comincia. Il gioco che si apre manda `"start": true` nel primo `/api/sync`; un'app comincia anche quando la persona conferma il suo codice. Le altre sessioni che giocavano finiscono: alla prima richiesta ricevono 401 `moved`, il gioco salva, si chiude e dice perché. Un gioco aperto senza niente da mandare chiede ogni minuto. Ciò che non era ancora arrivato resta sul dispositivo e parte quando si rientra da lì; se intanto lo stesso personaggio è andato avanti altrove, sceglie la persona.

Stare nella pagina dell'account non è giocare e non scollega nessuno. Il browser che conferma un'app resta dentro la pagina, ma se vi si apre il gioco è l'app a uscire. Senza rete un dispositivo continua a giocare e lo scopre quando la rete torna.

## Regole


- Sotto `/api`, `/auth` e `/riservato` tutto risponde 401 a chi non è entrato, salvo le rotte con `open` in `service.mjs`: `GET /auth/nonce`, `POST /auth/entra`, `POST /auth/leave`, `GET /api/salute`, `POST /auth/app/ask`, `POST /auth/app/ready`.
- Ogni scrittura della pagina vuole l'`Origin` del gioco, l'intestazione `X-Veil` e JSON: un altro sito non può farla.
- `/auth` accetta 120 richieste al minuto per linea. Cloudflare conta per ciascuna sua sede e in modo approssimato.
- Le risposte hanno `Cache-Control: private, no-store`.
- La chiave della persona è `tid` con `oid`, mai l'email o `sub`.
- Un'email già usata da un altro accesso è un errore: niente si unisce da solo. Chi vuole due strade per lo stesso account le unisce da dentro, con COLLEGA UN ALTRO ACCESSO, provandole tutte e due.
- D1 non ha transazioni che leggono e poi scrivono: ogni modifica controlla il `giro` della persona e, se nel frattempo è cambiato, ricomincia (`store.mjs`).

## L'obbligo

Una parola sola, `ACCOUNT` in `scripts/public_web.py` o la variabile `VEIL_ACCOUNT` quando si prepara il sito: `off`, `free` (si può anche giocare senza) o `required`. È la pagina a far rispettare l'obbligo: i file del gioco restano scaricabili da chi conosce gli indirizzi, ma senza sessione non si legge e non si scrive niente nell'account.

## Che cosa si conserva

| Tabella | Contenuto | Fino a quando |
| --- | --- | --- |
| `utenti` | un identificativo nostro, casuale; se è bloccato | cancellazione dell'account |
| `accessi` | `tid`, `oid`, email in minuscolo, fornitore, data | cancellazione dell'account |
| `indirizzi` | quale utente ha quale email | cancellazione dell'account |
| `sessioni` | impronta del cookie o del segreto dell'app, scadenze, quale app, se gioca | uscita, o 30 giorni senza giocare |
| `nonce` | i viaggi verso Entra in corso | mezz'ora |
| `richieste` | impronte del codice e del segreto di un'app che chiede di entrare | dieci minuti |
| `personaggi` | i salvataggi, al massimo dieci | finché il giocatore li tiene |
| `riserva` | personaggi e versioni non scelti | trenta giorni |
| `attese` | due account che aspettano una scelta | dieci minuti |
| `unioni` | quando e quali accessi sono stati collegati | cancellazione dell'account |

Ciò che è scaduto non vale più subito, e si toglie dal database al prossimo ingresso di qualcuno. Mai gettoni, codici, password o nomi veri. CANCELLA IL MIO ACCOUNT svuota tutto subito. D1 però può tornare indietro nel tempo, di 7 giorni con il piano gratuito e 30 con quello a pagamento: fino ad allora i dati si possono ancora recuperare, e l'informativa lo deve dire.

## In Entra

Registrazione `Echoes of the Veil`, solo questa directory, tipo **Applicazione a pagina singola**, senza segreto. Indirizzi di ritorno, con la barra finale:

- `http://localhost:8080/accesso/`
- `https://echoes-prova.layertre.it/accesso/`
- `https://echoes.layertre.it/accesso/`

Poi consenso amministratore, e l'applicazione va aggiunta al flusso utente AccessoGiochi.

Provato il 26 dicembre 2026, con la stessa email per due strade: prima codice e poi Google, Entra chiede un codice ed entra nello stesso account; prima Google e poi codice, Entra dice che l'account esiste già e rimanda a Google. In nessuno dei due casi arriva al gioco un `oid` nuovo. Con Apple e Microsoft non è ancora provato.

## Gli account aziendali Microsoft

Un tenant External ID accetta le aziende solo una per una: per ognuna vuole un'app, un segreto e un consenso nel suo tenant. Per farle entrare tutte c'è una seconda porta, che non passa da Layer3 Giochi. ENTRA mostra tutti i modi insieme e manda ognuno alla sua porta: per Google, Apple e Microsoft personale con `domain_hint`, che salta la pagina di Layer3 Giochi. Provato sul tenant il 30 dicembre 2026: vale solo con `prompt=login` e con i valori `Google`, `apple` e `login.live.com` scritti così; `google`, come dice la documentazione, dà AADSTS90023.

1. Nel tenant aziendale di Layer3 si registra un'app per account di più tenant (Multiple Entra ID tenants), con lo stesso indirizzo di ritorno qui sopra, di tipo Single-page application. Niente segreti e niente permessi in più.
2. Il suo ID va in `WORK_CLIENT` di `wrangler.jsonc`. Finché è vuoto la porta non esiste e la pagina non mostra Microsoft aziendale. Se l'indirizzo di ritorno è registrato come Web invece che Single-page application, la pagina di Microsoft si apre ma al ritorno l'accesso fallisce.

`workplace` in `entra.mjs` accetta il token di ogni azienda, se `iss` nomina proprio il suo `tid` e se la chiave della firma vale per quell'azienda. Rifiuta gli account personali, che hanno l'altra porta. La persona è `tid` con `oid`, come sempre.

L'email la scrive l'amministratore dell'azienda e può essere falsa. Quindi si mostra, ma non prenota l'indirizzo: chi lo possiede davvero può ancora entrare da Layer3 Giochi, con un account suo. Se l'indirizzo è già di un altro account, la porta aziendale risponde che è già usato. Le due strade si uniscono solo con COLLEGA UN ALTRO ACCESSO.

Un'azienda può vietare ai suoi di autorizzare app esterne. Il suo amministratore approva il gioco per tutti da `https://login.microsoftonline.com/organizations/adminconsent?client_id=<WORK_CLIENT>`.

## Su Cloudflare

Serve Node 22.19 o più recente. In `accounts/`, una volta sola per ambiente:

```
npm ci
npx wrangler login
npx wrangler d1 create echoes-prova --jurisdiction=eu
```

La giurisdizione europea si sceglie solo alla creazione. L'ID che esce va in `wrangler.jsonc`, insieme all'ID dell'applicazione di Entra. Nessuno dei due è segreto. Poi, a ogni versione, prima le tabelle e dopo il Worker:

```
npx wrangler d1 migrations apply echoes-prova --env prova --remote
npx wrangler deploy --env prova --assets <cartella della pagina>
```

Il nome `echoes-prova.layertre.it` lo crea il Worker, perché la zona è su Cloudflare. La cartella della pagina è la parte leggera del sito: una risorsa del Worker non può superare 25 MiB, quindi i pacchetti del gioco e `index.wasm` stanno altrove. L'ambiente di produzione è aperto dal 31 dicembre 2026: vedi [Il giorno della produzione](#il-giorno-della-produzione).

`GET /api/salute` dice se il Worker e il database stanno bene. `npx wrangler rollback --env prova` torna alla versione precedente del Worker, e `npx wrangler d1 time-travel` a un momento precedente del database.

Per bloccare una persona, e sbloccarla con 0:

```
npx wrangler d1 execute echoes-prova --env prova --remote --command "UPDATE utenti SET bloccato = 1 WHERE id IN (SELECT utente FROM accessi WHERE email = 'nome@esempio.it')"
```

Limiti del piano gratuito: 100.000 richieste al giorno in tutto l'account e 10 ms di calcolo per richiesta. Oltre, il gioco continua sul dispositivo e si allinea quando il servizio torna.

## Il sito

`npm ci` in `accounts/`, poi `scripts/public_web.py` con `VEIL_ACCOUNT=required`. L'informativa è `page/privacy.html` e va online a `/privacy/`: titolare ed email sono `OWNER` e `CONTACT` in `public_web.py`. Senza tutti e due si ferma, salvo con `VEIL_TRIAL=1`. Se cambia ciò che si conserva, chi lo tratta o per quanto, cambiano insieme la tabella qui sopra, l'informativa e la sua data, `NOTICE` in `public_web.py`.

La schermata d'avvio offre anche le app da installare. `VEIL_APPS` è la cartella con i file di `scripts/apps.sh`, `VEIL_APPS_AT` l'indirizzo da cui si scaricheranno: la pagina prende da lì nome, versione e peso dell'ultima, e non copia niente. Serve anche il file `.pezzi` accanto a ogni installatore, che va pubblicato con lui: da lì le app già installate prendono solo ciò che è cambiato. Senza, restano le istruzioni per installare dal browser su iPhone e Mac.

## Il giorno della produzione

Aperta il 31 dicembre 2026 con la 0.1.364.202, con il sì del proprietario; i passi da fare una volta sola sono fatti, salvo l'accordo con Contabo, rimandato da lui, e il rimando dal vecchio indirizzo. La produzione ha indirizzo, database e limiti suoi; con la prova condivide soltanto le due app di Entra. I personaggi della prova non passano da soli: si portano con Esporta e Importa.

Prima, una volta sola:

1. L'informativa è approvata (30 dicembre 2026). Con Contabo l'accordo sui dati personali va concluso a mano: nel suo pannello, Data Processing Agreement.
2. In Entra `https://echoes.layertre.it/accesso/` è tra gli indirizzi di ritorno, di tipo Single-page application, in tutte e due le app: Layer3 Giochi e quella aziendale.
3. Su Cloudflare un record A `echoes-vps`, solo DNS, verso il VPS. Sul VPS `bash install.sh produzione echoes-vps.layertre.it echoes.layertre.it`.
4. `npx wrangler d1 create echoes-produzione --jurisdiction=eu`; il suo ID è in `wrangler.jsonc`.

Poi, a ogni versione:

1. `bash scripts/pc/build.sh … produzione`. Fa anche l'app Android pubblica, con le sue chiavi (`scripts/pc/README.md`); quella per Windows non c'è ancora.
2. Sul VPS, prima della pagina, l'`.apk` e il suo `.pezzi` con `veil app produzione` e il pacchetto con `veil pubblica produzione`.
3. `npx wrangler d1 migrations apply echoes-produzione --env produzione --remote`, poi `npx wrangler deploy --env produzione --assets <cartella della pagina>`.
4. Si prova `https://echoes.layertre.it/api/salute`, un ingresso vero per ogni modo e un personaggio che arriva su un secondo dispositivo.

Per ultimo, quando tutto questo va bene, il vecchio indirizzo di GitHub: su una copia di `gh-pages`, `python3 scripts/moved.py <copia> https://echoes.layertre.it/` e un commit. Chi non ha personaggi lì passa subito al nuovo indirizzo; chi ne ha li scarica prima. Il gioco vecchio resta a `gioco.html`. Si torna indietro annullando quel commit. Da allora `release-web.sh --publish` si ferma, per non cancellare il rimando.

## Prove

- `node --test accounts/test.mjs`: il servizio sul motore di D1 e il Worker intero, con un Entra simulato che firma come quello vero;
- `node accounts/page.test.cjs`: le pagine, in Chromium;
- `node tests/moved.cjs`: il rimando dal vecchio indirizzo;
- `node tests/cloud.mjs`: il gioco e il servizio, due dispositivi, senza rete, sessione scaduta;
- `node tests/account.cjs <sito>`: il giro intero con il gioco esportato.

`node accounts/local.mjs <cartella del sito>` apre tutto su `http://localhost:8080/`. Con `ENTRA_CLIENT`, l'ID dell'applicazione, usa quello vero.
