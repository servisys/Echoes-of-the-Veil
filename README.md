# Echoes of the Veil

Versione di sviluppo in italiano. Apri project.godot in Godot 4.7.2 e premi F5. Per il pacchetto Web estrai l’archivio, avvia `python3 -m http.server 8000 --bind 127.0.0.1` nella cartella estratta e apri http://127.0.0.1:8000. Usa sempre lo stesso browser e indirizzo per conservare i progressi.

Prima di parlare con Mira premi P per scegliere origine, classe e maledizione. Muoviti con WASD o trascina a sinistra. Ruota la visuale trascinando a destra o col pulsante destro del mouse. Usa Z o la rotella per lo zoom. All’inizio il nord è davanti al personaggio.

- E interagisce, F sceglie la seconda risposta.
- J colpisce, K scatena Eco, L o spazio schiva i cerchi rossi.
- B apre diario, inventario e talenti. I attiva o rimuove il sigillo di bronzo.
- Alla campana decidi il destino delle anime. Torna da Mira per la missione del guado. Oltre il Velo cerca la guida per ottenere una classe ibrida.

## Development

Run `godot --headless --script res://tests/journey.gd` and check for PASS. Export with `godot --headless --export-release Web` using matching official templates.
