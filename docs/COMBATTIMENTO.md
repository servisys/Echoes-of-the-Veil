# Il combattimento tattico

Dal 31 dicembre 2026 il gioco da soli usa un combattimento a bersaglio selezionato: si sceglie un nemico, l'arma lo colpisce da sola, le abilità costano una risorsa della classe e condividono una pausa. Vince chi sceglie bene, non chi preme di più.

Il combattimento precedente ("classico": tre crepe e poi lo scoppio) è ancora nel gioco. Si sceglie da **Opzioni, Combattimento** e vale dalla riapertura. I gruppi in rete locale usano sempre il classico.

## Diagnosi del combattimento precedente

Verificata sul codice, non sui documenti.

| Cosa c'era già | Cosa mancava |
|---|---|
| Bersaglio con Tab, clic e tocco | Controllo della vista: si colpiva attraverso rocce e muri |
| Colpo automatico dell'arma | Velocità dell'arma: contava solo la classe |
| Una pausa fra i colpi | Abilità fuori dalla pausa, pausa ridotta |
| Quattro mestieri dei nemici | Odio vero: i nemici guardavano sempre il giocatore |
| Interrompi | Lanci che non si interrompono, lanci gravi, voce tolta a chi viene interrotto |
| Compagni con un ruolo, solo nell'incursione | Compagni nel resto del gioco, ordini |
| Fermare un nemico | Rallentare, bloccare sul posto, spaventare, disorientare, resistenze |

La causa principale: tutte le 21 classi avevano la stessa barra di energia e la stessa sequenza, tre colpi e uno scoppio. Conoscere la propria classe non serviva.

## Come si combatte

1. **Bersaglio.** Tab e Maiusc+Tab, clic, tocco. Resta scelto finché non cade o non lo cambi tu. In alto: nome, livello, vita, distanza, chi sta guardando, cosa sta lanciando, effetti.
2. **Arma.** Colpisce da sola a distanza giusta, al ritmo dell'arma: un pugnale è svelto, un martello lento e pesante. Vale meno di metà di un colpo scelto.
3. **Pausa globale.** 1,5 secondi, condivisa. Difese, provocazioni e finestre d'attacco ne sono fuori. Un tasto premuto poco prima della fine parte appena può, una volta sola.
4. **Risorse.** Ogni classe ha la sua. Si paga quando l'abilità parte, non quando si comincia a lanciarla. Il Mana sotto 30 torna più in fretta: chi lo finisce rallenta, non resta fermo.
5. **Lanci.** Quelli lunghi chiedono di stare fermi. Muoversi li annulla senza costo.
6. **Barre dei nemici.** Gialla: si interrompe. Arancione con bordo rosso: grave, da interrompere o da reggere. Grigia con lucchetto: non si interrompe, serve una difesa.
7. **Interrompi.** Ricarica 12 secondi. Chi viene interrotto non lancia per 5 secondi e per 4 subisce un quarto in più.

## Le classi

Il numero è il livello in cui l'abilità arriva. Il "colpo grande" (tasto 2) rende il 75% in più quando la condizione è vera.

| Classe | Risorsa | Il colpo grande rende di più | Colpo di fortuna | Le sei abilità |
|---|---|---|---|---|
| Guerriero | Furia | su chi ha l'armatura spaccata | Rappresaglia | Spaccarmatura (2), Provocazione (3), Rappresaglia (4), Muro di ferro (6), Grido di guerra (8), Colpo di grazia (10) |
| Barbaro | Ira | con 75 Ira o più | Colpo furioso | Lacerare (2), Colpo furioso (4), Pelle dura (6), Urlo del terrore (7), Furia cieca (8), Turbine (10) |
| Paladino | Fervore e Luce | dentro la terra consacrata | Parola di luce | Terra consacrata (2), Mano del castigo (3), Parola di luce (4), Scudo divino (6), Ira dei giusti (8), Martello dell'ira (10) |
| Monaco | Energia | dopo tre mosse diverse di fila | Calcio della gru | Punti di pressione (2), Calcio della gru (4), Respiro profondo (6), Spazzata (7), Soffio del drago (8), Tocco della morte (10) |
| Ladro | Energia e Occasioni | con quattro o cinque Occasioni | Colpo basso | Danza di lame (2), Colpo basso (3), Emorragia (4), Evasione (6), Adrenalina (8), Polvere negli occhi (10) |
| Ranger | Concentrazione | su chi è avvelenato | Raffica | Morso di serpe (2), Raffica (4), Spina uncinata (5), Disimpegno (6), Tiro rapido (8), Tiro mirato (10) |
| Signore del branco | Fiato | su chi perde sangue | Assalto del branco | Odore di sangue (2), Assalto del branco (4), Ringhio (5), Pelliccia folta (6), Luna di caccia (8), Alla gola (10) |
| Burattinaio | Destrezza e fili | con tre fili | Strappo improvviso | Nodo stretto (2), Strappo improvviso (4), Pendolo (5), Al suo posto (6), Prima attrice (8), Sipario (10) |
| Mago | Mana | con tre o quattro cariche | Dardo rovente | Bruciatura (2), Dardo rovente (4), Richiamo del mana (5), Barriera di gelo (6), Forma d'agnello (7), Potere arcano (8) |
| Stregone | Mana e Instabilità | con l'Instabilità sopra metà | Riflusso | Carica statica (2), Riflusso (4), Repulsione (5), Pelle di Velo (6), Marea selvaggia (8), Prisma (10) |
| Warlock | Mana e Debito | con Agonia e Corrosione | Crepuscolo | Agonia (2), Corrosione (4), Crepuscolo (4), Patto di sangue (5), Risucchio (7), Patto oscuro (8) |
| Druido | Mana e Linfa | su chi porta il Fuoco di luna | Germoglio improvviso | Fuoco di luna (2), Ricrescita (3), Rovi (5), Corteccia (6), Acqua di fonte (7), Respiro della foresta (8) |
| Bardo | Fiato | mentre suona la Marcia | Ispirazione | Marcia (2), Ispirazione (3), Stonatura (5), Controcanto (6), Nota pura (7), Gran finale (8) |
| Chierico | Mana | su chi porta il Fuoco sacro | Lampo di grazia | Fuoco sacro (2), Preghiera (3), Parola di scudo (5), Purificazione (6), Ali di grazia (8), Scongiuro (10) |
| Negromante | Essenza | con Maledizione e Putrefazione | Tocco gelido | Putrefazione (2), Tocco gelido (4), Risucchio di vita (5), Armatura d'ossa (6), Orrore (7), Chiamata dei morti (8) |
| Emomante | Sangue e vita | con meno di 70 vita | Goccia che trabocca | Marchio cremisi (2), Goccia che trabocca (4), Sorso (5), Coagulo (6), Febbre (8), Pozza viva (10) |
| Tessitore d'anime | Mana e anime | con tre Lamenti | Voce ritrovata | Filamento (2), Voce ritrovata (4), Consolazione (5), Sudario (6), Bavaglio (7), Raccolto (8) |
| Onironauta | Mana | con tre o più Torpore | Sogno a occhi aperti | Incubo (2), Sogno a occhi aperti (4), Addormentare (5), Corpo di nebbia (6), Sonno profondo (8), Sogno che torna (10) |
| Forgiatore | Vigore e Calore | con il Calore sopra metà | Scintilla viva | Marchio rovente (2), Rintocco d'incudine (3), Scintilla viva (4), Incudine (6), Mantice (8), Ultima tempra (10) |
| Architetto d'ossa | Midollo e Ossa | su chi ha le ossa incrinate | Pezzo di ricambio | Ossa incrinate (2), Pezzo di ricambio (4), Palizzata (5), Gabbia toracica (6), Cantiere (8), Frana d'ossa (10) |
| Cartografo | Energia dimensionale | con tre coordinate | Scorciatoia | Deriva (2), Scorciatoia (4), Confine (5), Altrove (6), Zenit (8), Pagina strappata (10) |

Le abilità di prima (quelle della classe, della specializzazione, dell'evoluzione, dell'origine e dei maestri) restano tutte, con i talenti e i ranghi.

## I nemici

| Mestiere | Cosa fa | Risposta |
|---|---|---|
| Guerriero | Alza lo scudo, prepara lo Schianto | Aspetta lo scudo, difenditi dallo Schianto |
| Evocatore (incantatore) | Dardi, Lancia d'ombra, Anatema | Interrompi la Lancia, purifica l'Anatema |
| Guaritore | Cura un quarto di vita | Battilo per primo o interrompilo |
| Comandante | Ordine di guerra: tutti colpiscono più forte | Interrompi l'ordine |
| Assassino | Salta alle spalle del più ferito | Tieni una difesa |
| Richiamatore | Ne chiama un altro | Interrompi il richiamo |

**Odio.** Ogni nemico guarda chi odia di più: danni, cure, provocazioni. I tank ne generano 3,2 volte tanto. Per portarlo via serve il 10% in più da vicino e il 30% da lontano.

**Controlli.** Stordito, bloccato sul posto, rallentato, impaurito, disorientato, trasformato, senza voce. Ogni volta durano la metà, poi un quarto, poi niente, finché non passano 15 secondi. I nemici forti li subiscono per il 60%, i grandi nemici solo rallentamenti e indebolimenti.

**Custode della Frattura.** Prima fase: Schianto da reggere e Voce da interrompere. Seconda, a due terzi: uno scudiero lo protegge e un'eco lo cura. Terza, sotto il 30%: la Frattura si apre sull'eroe, cresce ogni secondo e si chiude entrando nella luce.

I grandi nemici della storia tengono il loro colpo a terra, una volta su tre. Il resto si legge sulla barra.

## Dove il ritmo cambia

- **Primo capitolo di ogni razza**, fino al livello 3: i nemici non durano di più, non chiamano aiuto e fanno il 30% in meno. Le ondate lì vanno a tempo e l'eroe ha quattro abilità.
- **Incursione**: vita dei nemici come prima, ha già i suoi compagni.

## I compagni

Da **Opzioni, Combattimento, Compagni** se ne scelgono fino a due: Oreste (tank), Ilde (healer), Nerio e Ambra (attaccanti). Un healer da solo riceve Oreste quando comincia uno scontro. Ogni compagno allunga la vita dei nemici dell'8%: lo scontro dura circa quanto da soli, ma si rischia molto meno.

| Ordine | Tasto | Effetto |
|---|---|---|
| Attacca | Alt+1 | Aiutano sul tuo bersaglio |
| Difendi | Alt+2 | Colpiscono chi guarda te |
| Seguimi | Alt+3 | Smettono di combattere e ti seguono |
| Mantieni posizione | Alt+4 | Restano nel punto dell'ordine |
| Concentra il bersaglio | Alt+5 | Solo il nemico indicato in quel momento |

Sbagliano apposta: escono in ritardo dal pericolo e l'attaccante interrompe circa due lanci su tre.

## Comandi

Computer: 1 e 2 i colpi di base, 3 Interrompi, Ctrl o 4 Schiva, 5-0 le altre, **Maiusc+1…6 le sei abilità nuove**, clic su un compagno per scegliere chi curare. Le sei abilità si riordinano trascinandole. Telefono: sei tasti tondi sopra gli altri, compagni e ordini a sinistra.

## Com'è fatto

| File | Contenuto |
|---|---|
| `war.gd` | Il motore, sopra `duel.gd`: pausa, risorse, lanci, controlli di validità, consigli |
| `war_kits.gd` | I dati delle 21 classi e la taratura `TUNE` |
| `war_rules.gd` | Nemici: odio, lanci, controlli, effetti sull'eroe |
| `war_boss.gd` | Il Custode della Frattura |
| `war_mate.gd` | I compagni |
| `war_hud.gd`, `war_bar.gd`, `war_pages.gd` | Interfaccia, seconda fila, pagine |
| `war_yard.gd` | Il campo di prova, `?prova=tattica` |

Per cambiare la pausa globale: `PAUSE` in `war.gd`. Per la durata degli scontri: `HARDY` in `war.gd` (comuni, forti, grandi). Per una classe: `TUNE` in `war_kits.gd`, danni e ferite.

## Misure

Fatte da un giocatore automatico, livello 10, nel campo di prova. "Attento" segue il consiglio, si toglie dalle zone segnate e interrompe. "A caso" preme a turno tutto quello che è pronto. Sono indicazioni: le persone sbagliano in altri modi.

| Scontro | Attento | A caso |
|---|---|---|
| Un nemico comune | 21 classi su 21, 17-32 s | |
| Tre mestieri insieme | 21 su 21, 33-77 s | 4 su 21 |
| Richiamatore e Guerriero | 21 su 21, 43-85 s | |
| Il Campione | 21 su 21, 45-80 s | |
| Custode della Frattura | 21 su 21, circa 170-260 s | |

Nel mondo aperto a livello 5 è più facile: chi preme a caso vince quasi sempre anche contro tre nemici, ma perde quasi il doppio della vita (da 1,7 a 1,9 volte, tre giri) e spesso ci mette di più.

Gli scontri con due compagni (Oreste e Ilde) durano quanto da soli, con meno vita persa nella maggior parte dei casi.

## Prove

| Prova | Cosa controlla |
|---|---|
| `war_core` | Bersaglio, colpo automatico, pausa, lanci, risorse, interruzioni, odio, compagni, Custode |
| `war_fights` | Le 21 classi contro ogni scontro: `--all --rows=0,2,4,5 --table`, `--style=svelto` per chi preme a caso, `--mates=oreste,ilde` |
| `war_wild` | Gruppi di nemici nel mondo aperto |
| `war_saves` | Personaggi creati dal gioco precedente, aperti in questo: `--make`, `--read`, `--check` |
| `capture_war`, `capture_war_pages` | Immagini |

Salvataggi vecchi: 21 personaggi creati con la versione `4d5785b`, uno per classe, con specializzazione, evoluzione, talenti, ranghi, oggetti indossati e tappe della storia. Ogni voce salvata è stata confrontata, 10.605 in tutto: nessuna differenza.

Non provato: esportazione Web, telefono vero, persone.
