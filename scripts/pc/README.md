# Costruire la prova sul PC Windows

La prova si costruisce e si pubblica da un PC, dal codice di GitHub, senza passare file a mano. Pagina, pacchetto del VPS e installatori escono **dalla stessa esecuzione**: due esportazioni di Godot non danno mai file identici, e la pagina chiede i pacchetti per nome.

In una cartella, per esempio `C:\TEMP\veil-build`, senza installare niente in Windows:

| Cartella | Contenuto |
|---|---|
| `tools\godot` | Godot 4.7.2 con accanto un file vuoto `._sc_`, così tiene lì modelli e impostazioni (`editor_data`) |
| `tools\nsis` | NSIS, estratto dal suo installatore |
| `tools\node`, `tools\browsers` | Playwright 1.63.0 e il suo Chromium, per le prove |
| `src` | Il repository, clonato con `core.autocrlf=false` |

Servono inoltre Git per Windows, Python 3, Node e, per l'APK, Android Studio con l'SDK: i percorsi di `jbr` e dell'SDK vanno in `editor_data\editor_settings-4.7.tres` (`export/android/java_sdk_path` e `export/android/android_sdk_path`).

Da Git Bash:

```bash
source src/scripts/pc/env.sh tools
VEIL_KEYSTORE=… VEIL_KEYSTORE_PASS_FILE=… VEIL_UPDATE_KEY=… bash src/scripts/pc/build.sh src COMMIT-GIOCO COMMIT-APP out/NOME
```

Con `produzione` in fondo prepara invece la versione pubblica, senza app, e vuole `VEIL_OWNER` e `VEIL_CONTACT` per l'informativa.

Costruisce, prova il gioco esportato in un browser, controlla che la pagina chieda proprio i file prodotti e scrive `SHA256.txt`. **Non pubblica niente.** Poi, in quest'ordine: `veil app` e `veil pubblica` sul VPS, e solo dopo la pagina, da `accounts/` del commit del gioco, con `npx wrangler deploy --env prova --assets …/pagina`.

La chiave che firma l'app Android sta fuori dal repository e dalla cartella di lavoro. Un telefono accetta un aggiornamento solo con la stessa chiave.

Lo stesso vale per `VEIL_UPDATE_KEY`, la chiave privata che firma gli aggiornamenti: chi ha già il gioco accetta solo quelli firmati con lei. Se si perde, le app installate non si aggiornano più. Non va mai sul VPS, su Cloudflare, nel repository o in una chat.
