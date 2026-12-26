# Account dei giocatori

Si entra con un account Google, Microsoft o GitHub che si ha già. Il gioco non vede la password e il servizio non conserva nome, e-mail o altro che riporti alla persona.

| File | Cosa fa |
|---|---|
| `service.mjs` | Il servizio, uguale ovunque |
| `store-sql.mjs`, `schema.sql` | La memoria in SQL: D1 di Cloudflare o SQLite |
| `store-cosmos.mjs` | La stessa memoria in Cosmos DB |
| `wrangler.jsonc` | La configurazione per Cloudflare |
| `azure.mjs`, `host.json`, `package.json` | L'ingresso e le dipendenze per Azure Functions |
| `page.html` | Le finestre Accedi e Il tuo account, sopra il gioco |
| `local.mjs`, `test.mjs`, `page.test.cjs` | Le prove, con fornitori finti, su questo computer |

Finché `ACCOUNTS` in `scripts/public_web.py` è vuoto, il gioco pubblicato non contiene nulla di tutto questo.

## Cosa si conserva

I nomi sono quelli delle tabelle SQL. In Cosmos DB gli stessi dati stanno in documenti `u-…` e `s-…`.

| Dato | Dove | Perché |
|---|---|---|
| Codice del giocatore | `users.id` | Riconoscerlo quando torna. È un HMAC-SHA-256 del codice dato dal fornitore, con la chiave `SECRET`: senza la chiave non si risale all'account |
| Fornitore e data del primo accesso | `users` | Mostrare «Sei entrato con Google» |
| SHA-256 del token di sessione e scadenza | `sessions` | Restare dentro per 30 giorni dall'ultimo uso |

Il codice resta un dato personale anche se pseudonimo: l'informativa sulla privacy serve comunque, ma è molto più corta. Cloudflare tratta gli indirizzi IP per far funzionare il servizio.

| Fornitore | Cosa gli chiediamo | Cosa ci manda |
|---|---|---|
| Google | `openid` | Il codice utente |
| Microsoft | `openid` | Il codice utente, diverso per ogni applicazione, e quello dell'organizzazione |
| GitHub | Nessun permesso | Il profilo pubblico intero, perché non si può chiedere meno. Si legge solo il numero utente, il resto si scarta |

La documentazione di Google mostra `openid` sempre insieme a `profile` o `email`. Che basti da solo va confermato al primo accesso vero.

## Cosa registrare

Sotto, `INDIRIZZO` è quello del servizio, senza barra finale: `https://veil-accounts.NOME.workers.dev` su Cloudflare, quello mostrato dal portale su Azure, oppure un dominio proprio, che permette di cambiare fornitore senza rifare le registrazioni. Si può partire con un solo fornitore di accesso.

1. **Dove gira il servizio:** Cloudflare o Azure, vedi sotto.
2. **Google:** su [console.cloud.google.com](https://console.cloud.google.com), un progetto, la schermata di consenso per utenti esterni e un client OAuth di tipo «Applicazione web». URI di reindirizzamento: `INDIRIZZO/callback/google`. Con il solo `openid` non serve la verifica, tranne che per mostrare nome e logo del gioco.
3. **Microsoft:** su [entra.microsoft.com](https://entra.microsoft.com), una registrazione per «account in qualsiasi directory organizzativa e account Microsoft personali». Piattaforma Web, URI `INDIRIZZO/callback/microsoft`. Il segreto dura al massimo 24 mesi: segna la scadenza, perché quel giorno l'accesso con Microsoft smette di funzionare.
4. **GitHub:** in [Settings, Developer settings, OAuth Apps](https://github.com/settings/developers), una OAuth App. Callback `INDIRIZZO/callback/github`, senza corrispondenza con caratteri jolly.

## Installazione su Cloudflare

Serve un account gratuito. Dalla cartella `accounts`:

```
npx wrangler login
npx wrangler d1 create veil-accounts --jurisdiction=eu     # solo qui si può scegliere l'UE
# scrivi il database_id ricevuto in wrangler.jsonc
npx wrangler d1 execute veil-accounts --remote --file schema.sql
npx wrangler deploy
openssl rand -hex 32 | npx wrangler secret put SECRET
npx wrangler secret put GOOGLE_ID                          # e GOOGLE_SECRET
npx wrangler secret put MICROSOFT_ID                       # e MICROSOFT_SECRET
npx wrangler secret put GITHUB_ID                          # e GITHUB_SECRET
```

## Installazione su Azure

I comandi vengono dalla documentazione e non sono ancora stati eseguiti su Azure. `GRUPPO` è un gruppo di risorse dedicato, `REGIONE` una di quelle elencate da `az functionapp list-flexconsumption-locations`.

```
# Database. La quota gratuita si attiva solo qui, su un account per sottoscrizione.
az cosmosdb create -g GRUPPO -n COSMOS --enable-free-tier true --default-consistency-level Session
az cosmosdb sql database create -g GRUPPO -a COSMOS -n veil --throughput 400
az cosmosdb sql container create -g GRUPPO -a COSMOS -d veil -n accounts --partition-key-path /id --ttl -1

# Servizio, con un'identità propria.
az storage account create -g GRUPPO -n ARCHIVIO --sku Standard_LRS --allow-blob-public-access false
az functionapp create -g GRUPPO -n FUNZIONE --storage-account ARCHIVIO --flexconsumption-location REGIONE --runtime node --runtime-version 22 --instance-memory 512
az functionapp identity assign -g GRUPPO -n FUNZIONE      # restituisce principalId

# L'identità può leggere e scrivere i dati. Dopo, le chiavi del database si spengono.
az cosmosdb sql role assignment create -g GRUPPO -a COSMOS --role-definition-id 00000000-0000-0000-0000-000000000002 --principal-id PRINCIPALID --scope /
az resource update -g GRUPPO -n COSMOS --resource-type Microsoft.DocumentDB/databaseAccounts --set properties.disableLocalAuth=true

# Codice, dalla cartella accounts.
zip -r /tmp/accounts.zip azure.mjs service.mjs store-sql.mjs store-cosmos.mjs host.json package.json package-lock.json
az functionapp deployment source config-zip -g GRUPPO -n FUNZIONE --src /tmp/accounts.zip --build-remote true
```

Nelle impostazioni dell'applicazione vanno poi scritti:

| Nome | Valore |
|---|---|
| `SITE` | `INDIRIZZO`. È obbligatorio: dietro il proxy di Azure il servizio non può ricavarlo da sé |
| `GAME` | `https://servisys.github.io/Echoes-of-the-Veil/` |
| `COSMOS_ENDPOINT` | `https://COSMOS.documents.azure.com:443/` |
| `SECRET` | Il risultato di `openssl rand -hex 32` |
| `GOOGLE_ID`, `GOOGLE_SECRET` e gli altri | Le chiavi dei fornitori |

- **La sezione CORS del portale deve restare vuota.** Se contiene qualcosa risponde Azure al posto del servizio.
- **Limita il numero massimo di istanze e imposta un avviso di spesa.** Su Cloudflare, finita la quota, il servizio si ferma; su Azure continua e si paga. Il piano Flex Consumption regala 250.000 chiamate e 100.000 GB-secondi al mese, l'archivio richiesto da Functions costa a parte.
- **Primo accesso lento:** dopo una pausa Azure deve riaccendere il servizio.

## Dopo l'installazione, ovunque

Un fornitore senza le sue due chiavi resta spento. Scrivi `INDIRIZZO` in `ACCOUNTS` e i fornitori attivi in `PROVIDERS`, in `scripts/public_web.py`, e pubblica una nuova versione del gioco.

**`SECRET` va conservato in un gestore di password.** Se si perde o si cambia, nessun giocatore viene più riconosciuto e tutti ripartono come nuovi.

## Sicurezza

- **Il giro:** authorization code con PKCE, `state` e `nonce`. Le chiavi dei fornitori stanno solo nel servizio.
- **Ritorno al gioco:** un codice firmato, valido 2 minuti e solo per il browser che ha iniziato l'accesso. L'indirizzo di ritorno è fisso in `GAME`, quindi non si può deviare.
- **Firma del token di identità:** non viene verificata, perché il token arriva direttamente dal fornitore via TLS con la nostra chiave. OpenID Connect Core 3.1.3.7 lo ammette. Si controllano emittente, destinatario, scadenza e nonce.
- **Sessioni:** token casuale di 256 bit, nel database solo il suo SHA-256. Al massimo dieci per account.
- **Il token sta nella memoria del browser**, non in un cookie HttpOnly, perché gioco e servizio sono su domini diversi e Safari blocca i cookie di terze parti. Ogni altro sito pubblicato sotto `servisys.github.io` può leggere quella memoria. Si risolve portando gioco e servizio su due sottodomini dello stesso dominio.
- **Limiti gratuiti di Cloudflare:** 100.000 richieste al giorno. Chi le esaurisce apposta blocca gli accessi fino a mezzanotte UTC; si continua a giocare senza account. Nulla viene scritto nel database prima che un fornitore abbia riconosciuto qualcuno.
- **Calcolo:** il piano gratuito di Cloudflare dà 10 ms a richiesta, senza contare le attese. Un accesso intero, tre richieste, ne usa circa 2 su un computer.

## Da sapere

- La stessa persona che entra una volta con Google e una con GitHub ha due account distinti. Non si possono unire.
- Chi perde l'account del fornitore perde anche questo: non c'è altro modo di riconoscerlo.
- Un'azienda può impedire ai propri account Microsoft di usare applicazioni esterne.
- I personaggi restano sul dispositivo: l'account non li porta ancora con sé.

## Prove

```
node --test accounts/test.mjs
CHROMIUM=/percorso/di/chromium node accounts/page.test.cjs [cartella per le immagini]
```

La prima esegue le stesse prove su SQLite e su un'imitazione di Cosmos DB. Per aggiungere l'emulatore di Microsoft:

```
docker run -d --rm -p 127.0.0.1:8081:8081 mcr.microsoft.com/cosmosdb/linux/azure-cosmos-emulator:vnext-preview --protocol http --gateway-endpoint 127.0.0.1
(cd accounts && npm ci)
COSMOS=http://127.0.0.1:8081 node --test accounts/test.mjs
```
