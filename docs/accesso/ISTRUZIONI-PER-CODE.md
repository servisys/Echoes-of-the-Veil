# Echoes of the Veil: accesso con Layer3 Giochi

*26 dicembre 2026. Compito per Claude Code, scritto da Cowork su richiesta di Matteo.*

Il gioco **non gestisce login né password**. Li delega a **Layer3 Giochi**, un tenant Microsoft Entra External ID che servirà tutti i giochi di Layer3. Il giocatore entra con Google, Apple, Microsoft personale o un codice via email, e torna al gioco con un gettone firmato.

Il giro è già stato provato con successo con tutti e quattro gli accessi, su una pagina di prova. Il codice è in `esempio-accesso.html`: **serve per capire il giro, non da copiare così com'è**. Lì il gettone lo controlla la pagina; nel gioco lo controlla il server. L'ID dell'applicazione va cambiato con quello di Echoes.

## Prima di scrivere codice

1. Leggi com'è fatto il progetto: che server c'è, dove sta il database, se esiste già un accesso o ci sono già giocatori. Scrivilo in cinque righe.
2. Se ci sono **giocatori veri con progressi**, fermati al piano: non si tocca il loro accesso senza il sì di Matteo.
3. Se il gioco non ha un server, dillo: senza un server che controlla il gettone i progressi non si possono proteggere.

## I dati (nessuno è segreto)

| Che cosa | Valore |
|---|---|
| Tenant | `31a9b48d-251d-4814-9ebd-764981ec5218` |
| Configurazione | `https://layer3giochi.ciamlogin.com/31a9b48d-251d-4814-9ebd-764981ec5218/v2.0/.well-known/openid-configuration` |
| Emittente atteso (`iss`) | `https://31a9b48d-251d-4814-9ebd-764981ec5218.ciamlogin.com/31a9b48d-251d-4814-9ebd-764981ec5218/v2.0` |
| ID dell'applicazione | **lo crea Matteo** (vedi in fondo). Mai quello di `Prova accesso` |
| Ambiti | `openid profile email` |

L'emittente ha un host diverso dall'indirizzo di accesso: è giusto così. Tutto sta nella configurazione del gioco, non sparso nel codice.

## Come deve funzionare

1. **Codice di scambio con PKCE** (`response_type=code`, `code_challenge_method=S256`), con `state` e `nonce` casuali e controllati. Niente flusso implicito. Usa una libreria mantenuta per il linguaggio del progetto (per una pagina web, MSAL Browser), non codice scritto a mano, salvo un motivo scritto.
2. **Decide il server.** Il browser manda il gettone al server del gioco, che controlla: firma RS256 con le chiavi pubblicate (`jwks_uri`, tenute in memoria e rilette quando compare un `kid` nuovo), `iss`, `aud`, `tid`, `exp`, `nonce`. Poi apre una **sessione del gioco**: cookie `HttpOnly`, `Secure`, `SameSite=Lax`, con scadenza e revoca. Il gettone di Entra non si conserva.
3. **Due pulsanti**: **ENTRA** e **CREA ACCOUNT** (`prompt=create`, porta dritto alla registrazione). Il collegamento piccolo della pagina di Microsoft sfugge.
4. **ESCI** chiude la sessione del gioco e, se il giocatore lo vuole, anche quella di Layer3 Giochi, che vale per tutti i giochi: scrivilo nel testo.
5. Il campo `name` arriva come `unknown`: si ignora. **Il nome lo sceglie il giocatore nel gioco.**
6. Se Entra non risponde, chi è già dentro continua a giocare; chi vuole entrare legge un messaggio chiaro.

## Chi è il giocatore

**Decisione di Matteo:** se la stessa persona entra da due strade con la stessa email, **è lo stesso account, si fondono**.

**Lo fa già Entra**, provato il 26 dicembre 2026: chi si è registrato col codice via email e poi preme Google con lo stesso indirizzo legge «L'account esiste già», riceve un codice e finisce nel **suo** account. Un'email, un account, un `oid`.

Il gioco quindi non deve inventare niente: tiene due tabelle semplici, che servono per l'email nascosta di Apple e come rete di sicurezza.

- **`giocatori`**: un identificativo **nostro**, casuale. Progressi, acquisti e nome si legano solo a questo.
- **`accessi`**: una riga per ogni strada, chiave unica `(tid, oid)`, con `giocatore`, `email` in minuscolo, `provider`, data.

All'ingresso, in una sola transazione:

| Situazione | Che cosa si fa |
|---|---|
| `(tid, oid)` già noto | è lui |
| `oid` nuovo, email già di **un** giocatore | si aggiunge l'accesso a quel giocatore, e glielo si dice nel gioco |
| `oid` nuovo, email mai vista | giocatore nuovo |
| `oid` nuovo, senza email | giocatore nuovo |

Regole:

- **Mai usare `sub`** come chiave: cambia da un'applicazione all'altra. **Mai l'email come chiave**: serve solo a trovare il giocatore da unire.
- L'email vale **solo** se letta dal gettone già controllato, del nostro tenant. Mai da un campo mandato dal browser.
- Confronto esatto, in minuscolo. Non si tolgono punti o `+` dagli indirizzi.
- Due ingressi nello stesso istante non creano due giocatori: lo garantisce un vincolo del database.
- **Apple con email nascosta** (`...@privaterelay.appleid.com`) non può coincidere con le altre. Per questi serve **COLLEGA UN ALTRO ACCESSO** nelle impostazioni: da dentro il gioco si fa un secondo accesso e si unisce. Vale solo se il giocatore ha appena provato **tutti e due** gli accessi.
- Se i due account da unire hanno **tutti e due dei progressi**, non si fonde da soli e non si butta via niente: si mostrano i due e sceglie il giocatore. Quello non scelto resta recuperabile per trenta giorni.
- Ogni unione lascia una riga in un registro: quando, quali accessi. Mai gettoni né codici.

**Da provare ancora:** il caso contrario (prima Google, poi codice) e gli altri incroci con Microsoft e Apple. Se uno di questi arriva al gioco con un `oid` nuovo e la stessa email, vale la tabella qui sopra.

Nella schermata di ingresso basta una riga: «Usa lo stesso modo dell'altra volta: se cambi, ti chiediamo un codice via email».

## Privacy

Si conserva il minimo: identificativi, email, provider, data. Ci vuole **CANCELLA IL MIO ACCOUNT**, che toglie i dati del gioco e dice con parole chiare che l'accesso Layer3 Giochi, comune agli altri giochi, è una cosa a parte. L'informativa la prepara Matteo: lascia il posto per il collegamento, e **non si apre al pubblico senza**.

## Prove, viste rosse prima

- gettone rifiutato per: firma falsa, `aud` di un'altra applicazione, `iss` sbagliato, `tid` di un altro tenant, scaduto, `nonce` già usato, algoritmo `none`;
- stessa email da due strade: un giocatore solo, progressi intatti;
- due ingressi insieme: un giocatore solo;
- email nascosta di Apple: account separato, poi unito con COLLEGA;
- due account con progressi: nessuna fusione automatica;
- un'email mandata dal browser non unisce niente;
- uscita: il cookie vecchio non apre più.

## Limiti

Niente segreti nel codice, nei registri o in chat. Niente impostazioni di Entra, Google o Apple cambiate da Code: le fa Matteo. Prima l'ambiente di prova; **in produzione solo col suo sì esplicito**.

## Che cosa fa Matteo

In **Layer3 Giochi** → Registrazioni app → Nuova registrazione:

1. Nome `Echoes of the Veil`, account **solo questa directory**.
2. Indirizzo di ritorno di tipo **Applicazione a pagina singola**, uno per ambiente: locale, prova, produzione. Code gli scrive quali sono, esatti, con la barra finale se serve. Se il progetto fa lo scambio **sul server**, il tipo è **Web** e serve un segreto: in quel caso Code lo dice prima.
3. Autorizzazioni API → **Concedi consenso amministratore**.
4. Flussi utente → AccessoGiochi → Applicazioni → aggiungi `Echoes of the Veil`.
5. Dà a Code l'**ID applicazione**, che non è segreto.

## Resoconto

In cima: funziona o no, che cosa deve fare Matteo, che cosa provare in cinque minuti. Poi le decisioni prese da rivedere, con il modo di tornare indietro.
