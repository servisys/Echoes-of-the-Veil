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

Dal 31 dicembre, sera, ogni classe ha una meccanica che nessun'altra possiede. I due tasti principali e le sei abilità sono stati riscritti attorno a quella: la tabella di prima non vale più. Tutto è in [CLASSI-UNICHE.md](CLASSI-UNICHE.md): matrice, specializzazioni, misure, limiti.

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
| `hearts/<classe>.gd` | Una classe: meccanica, testi, tasti, sei abilità, specializzazioni, consigli |
| `hearts/heart.gd` | Le domande che il motore fa a ogni classe |
| `war_kits.gd` | La taratura: `TUNE` a livello 10, `YOUNG` ai primi livelli, `FOUNDRY` nell'incursione |
| `war_rules.gd` | Nemici: odio, lanci, controlli, effetti sull'eroe |
| `war_boss.gd` | Il Custode della Frattura |
| `war_mate.gd` | I compagni |
| `war_hud.gd`, `war_bar.gd`, `war_pages.gd` | Interfaccia, seconda fila, pagine |
| `war_yard.gd` | Il campo di prova, `?prova=tattica` |

Per cambiare la pausa globale: `PAUSE` in `war.gd`. Per la durata degli scontri: `HARDY` in `war.gd` (comuni, forti, grandi). Per una classe: `TUNE` in `war_kits.gd`, danni e ferite; `YOUNG` per i livelli da 1 a 6; `FOUNDRY` per l'incursione.

## Misure

Queste sono della versione del pomeriggio, prima delle meccaniche uniche. Quelle nuove sono in [CLASSI-UNICHE.md](CLASSI-UNICHE.md).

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

## Vincere decidendo (regole più severe, 31 dicembre)

Dopo tre classi giocate a mano il combattimento sembrava ancora "hack and slash". Le prove automatiche non lo avevano visto perché i vecchi giocatori simulati restavano fermi: nessuno correva premendo tutto. Le regole qui sotto valgono solo per Guerriero, Mago e Negromante, quando si gioca da soli con il combattimento tattico (`war.gd`, `strict`). Le altre diciotto classi, i gruppi, la Fonderia e il combattimento classico restano com’erano.

| Causa trovata nel codice | Dove | Correzione |
|---|---|---|
| Entro 5 metri un nemico camminava a 2,9-3,4 metri al secondo contro i 5,4 dell’eroe: chi girava in tondo non veniva mai raggiunto | `war.gd` `gait`, `husk.gd` `tick` | insegue a 6,4 (`HUNT`). Rallentarlo o bloccarlo resta il modo di staccarsi |
| Preparando un colpo il nemico si fermava, quindi il colpo cadeva a vuoto | `war.gd` `swinging` | continua ad avvicinarsi. Schivata, difese e uscita dalla zona valgono ancora |
| Interrompi trovava da sé chi lanciava e a vuoto non costava nulla | `war.gd` `singer`, `interrupt` | vale solo sul bersaglio scelto, a vuoto si consuma |
| Le arti di classe partivano correndo, anche alle spalle, e cambiavano bersaglio da sole | `war.gd` `barred`, `arts.gd` `use` | distanza, vista e direzione sul bersaglio scelto. Le più forti (`STILL_ARTS`) si lanciano da fermi e si possono perdere |
| L’arma colpiva da lontano anche di corsa | `war.gd` `free_hand` | non mentre si corre, non voltando le spalle |
| Le arti erano gratuite: mana ed Essenza sempre pieni | `war.gd` `craft` | costano mana o Essenza (`ART_PRICE`) |
| Tre toniche per scontro, 45 vita l’una | `satchel.gd` | una per scontro |
| Le cure passive del Negromante coprivano gli errori | `classes/negromante.gd` | ridotte (`craft.gd`, `mercy`) |
| Il Mago sentiva un quinto dei colpi del Guerriero | `war_kits.gd` `TUNE` | ne sente un quarto in più (`FLESH`) |

Nessun nemico sa come si sta giocando, e nessuno è invulnerabile.

### Il banco di prova

Opzioni, Combattimento, Banco di prova (oppure `?prova=banco`, o `--prova=banco` da riga di comando). Tre nemici sempre uguali, livello 10, tre classi. Dopo ogni scontro la pagina mette a fianco gli ultimi quattro tentativi. Non si salva nulla e il personaggio vero viene ritrovato com’era (`tests/bench_page.gd`). File: `war_bench.gd`, `war_report.gd`, `war_ledger.gd` che tiene i conti.

Col tocco il bersaglio si sceglie toccando il nemico, su tutte e due le metà dello schermo e anche senza essere precisi, oppure toccando la barra del bersaglio in alto, che passa al prossimo (`tests/bench_touch.gd`).

### La prova anti-spam

`tests/anti_spam.gd` gioca lo stesso scontro in cinque modi, premendo solo tasti: `corre` e `vaga` (A, tasti a caso in movimento), `fermo` (A, tasti a caso da fermo), `ruota` (B, una rotazione sensata che non interrompe e non si difende), `pensa` (C, sceglie il bersaglio, interrompe, difende, si ferma a lanciare). Un sesto, `impara`, ragiona come C ma è lento e sbaglia un tasto su cinque: serve a controllare che l’incontro sia alla portata di chi sta imparando. Per questo al banco i colpi pesano meno che nel mondo (`war_bench.gd`, `bite`), per tutti allo stesso modo qualunque sia il modo di giocare. Con `--group=strada3 --level=5` lo fa contro i gruppi veri del mondo aperto.

Dieci scontri per riga, semi 101-110, livello 10, stessa partenza:

| Classe | Strategia | Vittorie | Sconfitte | Durata | Danni subiti | Vita recuperata | Interruzioni | Risorse sprecate | Abilità non valide | Lanci persi | In moto |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Guerriero | A, corre a caso | 0 su 10 | 10 | 39 s | 134 | 38 | 0.0 | 193 | 60 | 2.0 | 100% |
| Guerriero | A, si muove a caso | 0 su 10 | 10 | 41 s | 135 | 39 | 0.0 | 172 | 63 | 1.9 | 100% |
| Guerriero | A, fermo a caso | 0 su 10 | 10 | 43 s | 138 | 42 | 0.0 | 120 | 39 | 2.1 | 7% |
| Guerriero | B, rotazione cieca | 0 su 10 | 10 | 33 s | 140 | 43 | 0.0 | 0 | 2 | 0.0 | 2% |
| Guerriero | C, lento e con errori | 9 su 10 | 1 | 91 s | 148 | 113 | 3.3 | 276 | 8 | 2.2 | 12% |
| Guerriero | C, ragiona | 10 su 10 | 0 | 61 s | 73 | 50 | 2.1 | 154 | 0 | 2.2 | 10% |
| Mago | A, corre a caso | 0 su 10 | 3 | 143 s | 139 | 81 | 0.0 | 203 | 393 | 0.0 | 100% |
| Mago | A, si muove a caso | 0 su 10 | 8 | 106 s | 151 | 68 | 0.0 | 133 | 271 | 0.0 | 100% |
| Mago | A, fermo a caso | 0 su 10 | 10 | 95 s | 153 | 54 | 0.0 | 5 | 77 | 3.1 | 6% |
| Mago | B, rotazione cieca | 0 su 10 | 10 | 66 s | 134 | 35 | 0.0 | 53 | 0 | 0.0 | 0% |
| Mago | C, lento e con errori | 10 su 10 | 0 | 105 s | 129 | 89 | 4.5 | 51 | 7 | 0.3 | 14% |
| Mago | C, ragiona | 10 su 10 | 0 | 66 s | 92 | 59 | 3.3 | 29 | 0 | 0.0 | 16% |
| Negromante | A, corre a caso | 0 su 10 | 10 | 21 s | 126 | 36 | 0.0 | 138 | 257 | 0.0 | 100% |
| Negromante | A, si muove a caso | 0 su 10 | 10 | 13 s | 125 | 33 | 0.0 | 80 | 150 | 0.0 | 100% |
| Negromante | A, fermo a caso | 0 su 10 | 9 | 41 s | 278 | 189 | 0.0 | 77 | 24 | 1.0 | 6% |
| Negromante | B, rotazione cieca | 0 su 10 | 10 | 26 s | 127 | 33 | 0.0 | 121 | 0 | 0.0 | 0% |
| Negromante | C, lento e con errori | 10 su 10 | 0 | 85 s | 244 | 239 | 3.0 | 61 | 12 | 0.8 | 2% |
| Negromante | C, ragiona | 10 su 10 | 0 | 73 s | 201 | 190 | 3.1 | 38 | 2 | 0.6 | 0% |

Chi non vince e non perde è scappato fino al limite di 180 secondi. Nel mondo aperto, livello 5, due scontri per caso: correndo e premendo tutto contro due o tre nemici nessuna vittoria con le tre classi, ragionando sempre vittoria. Resta un margine: stando fermi e premendo a caso Mago e Negromante battono ancora i gruppi da due e una parte di quelli da tre, in più tempo e con più danni.

I primi livelli (1-3) contro il Campione restano fuori dalla fascia misurata da `war_fights.gd` come già prima: si vince, ma quello scontro non è pensato per chi comincia.

## Meno tasti, più calma (1 gennaio)

Provato sull'iPhone il banco è stato bocciato: troppa roba sullo schermo insieme, non si sapeva cosa premere, ancora troppo frenetico. Vale per le tre classi pilota da sole; le altre diciotto, i gruppi e la Fonderia non cambiano.

Da World of Warcraft, su fonti:

| Come fa WoW | Fonte | Qui |
|---|---|---|
| Quasi ogni abilità fa partire una pausa comune di 1,5 secondi (1 per alcune classi): una cosa alla volta | [Global Cooldown](https://warcraft.wiki.gg/wiki/Global_Cooldown) | pausa unica di 1,5 secondi; i glifi, che sono un terzo di incanto, 1 secondo (`pause_of`) |
| In Classic due o tre nemici insieme possono ucciderti, si affronta un avversario per volta | [forum Blizzard](https://us.forums.blizzard.com/en/wow/t/what-made-vanilla-classic-leveling-so-slow/163021) | al banco i tre si fanno avanti a 0, 12 e 26 secondi (`COMES`); un solo colpo preparato per volta (`turn`) |
| Blizzard sta togliendo tasti ed effetti da seguire, e dà uno o due secondi in più per reagire | [Combat for Everyone](https://worldofwarcraft.blizzard.com/en-us/news/24235745), [Combat Philosophy](https://worldofwarcraft.blizzard.com/en-gb/news/24246290) | sette tasti sul telefono (`FEW`); colpi, lanci e riposi dei nemici più lunghi di tre decimi (`SLOW`) |
| Assisted Highlight accende l'abilità consigliata | [Legacy of Arathor](https://worldofwarcraft.blizzard.com/en-us/news/24205457) | un solo tasto acceso, e una sola frase che dice perché |
| All'inizio l'arma colpisce da sola e le abilità sono poche | [Massively OP](https://massivelyop.com/2026/07/23/casually-classic-wow-classic-shows-how-blizzard-got-combat-right-from-the-start/) | i colpi automatici sono sottofondo: niente sangue, scossoni né numeri (`heft.gd`, `minor`) |

Sul telefono, durante lo scontro (`few`, `close_up`): colpo, secondo colpo, conclusione, difesa, Interrompi, Schiva, Tonico. Evoca sceglie da sé il servitore che manca, il Contrattacco prende il posto della Scudata quando si può usare. Le altre abilità non si vedono e non vengono consigliate; Opzioni, Combattimento, "Tasti in combattimento" le rimette tutte. Interrompi trova da sé chi lancia qualcosa che conta: resta da premere al momento giusto, e a vuoto si spreca. Sul computer i tasti restano tutti.

Con un solo tasto per evocare, al banco i servitori cadono prima (`WEAR`), altrimenti chi preme a caso vincerebbe.

Sul telefono, sei scontri per riga, semi 301-306 (`anti_spam.gd`; con `--pc` i tasti del computer):

| Classe | Strategia | Vittorie | Durata | Danni subiti | Interruzioni | Magie a segno |
|---|---|---|---|---|---|---|
| Guerriero | A, corre a caso | 0 su 6 | 46 s | 122 | 0.5 | 7.7 |
| Guerriero | A, si muove a caso | 0 su 6 | 69 s | 118 | 0.0 | 12.8 |
| Guerriero | A, fermo a caso | 1 su 6 | 73 s | 128 | 1.0 | 11.7 |
| Guerriero | B, rotazione cieca | 1 su 6 | 84 s | 155 | 0.0 | 14.3 |
| Guerriero | C, lento e con errori | 6 su 6 | 99 s | 107 | 3.3 | 6.2 |
| Guerriero | C, ragiona | 6 su 6 | 82 s | 84 | 3.0 | 4.5 |
| Mago | A, corre a caso | 0 su 6 | 97 s | 108 | 0.2 | 14.0 |
| Mago | A, si muove a caso | 0 su 6 | 81 s | 103 | 0.3 | 11.2 |
| Mago | A, fermo a caso | 0 su 6 | 78 s | 100 | 2.2 | 11.3 |
| Mago | B, rotazione cieca | 6 su 6 | 81 s | 99 | 0.0 | 15.7 |
| Mago | C, lento e con errori | 5 su 6 | 108 s | 114 | 3.2 | 8.8 |
| Mago | C, ragiona | 6 su 6 | 77 s | 78 | 3.0 | 6.5 |
| Negromante | A, corre a caso | 0 su 6 | 31 s | 73 | 0.3 | 3.2 |
| Negromante | A, si muove a caso | 0 su 6 | 25 s | 88 | 0.2 | 3.2 |
| Negromante | A, fermo a caso | 2 su 6 | 42 s | 78 | 1.0 | 5.2 |
| Negromante | B, rotazione cieca | 4 su 6 | 36 s | 59 | 0.0 | 5.2 |
| Negromante | C, lento e con errori | 6 su 6 | 61 s | 108 | 2.2 | 3.5 |
| Negromante | C, ragiona | 6 su 6 | 44 s | 74 | 2.0 | 1.0 |

A caso 3 su 90, chi impara 26 su 30, chi ragiona 18 su 18. Su computer, con tutti i tasti e meno prove: a caso 3 su 30, chi impara 14 su 15 (`KEEN`). Nessun colpo singolo toglie più di 60 di vita (`MOST` in `war.gd`, capi esclusi): prima una sola Lancia d'ombra poteva abbattere il Negromante quasi intero. Tolto quel colpo i suoi servitori cadono più in fretta (`WEAR` 5): il Negromante sul telefono a caso vince 4 su 38 (sempre da fermo), chi impara 16 su 20, chi ragiona 6 su 6, la rotazione cieca 5 su 6; chi preme un solo tasto regge circa 20 secondi. Nel mondo aperto i colpi preparati dei nemici comuni pesano 1.5 (`HEAVY`), quelli leggeri e quelli dei capi 0.85; `war_wild` fallisce per caso circa una volta su dieci. Resta aperto: con sette tasti il Mago che scrive sempre tre glifi di Fuoco e lancia, senza mai interrompere, vince ancora, e il Negromante che evoca e manda all'assalto vince quattro volte su sei.

La tabella della sezione precedente misurava le regole del 31 dicembre, con tutti i tasti.

## Schermata ordinata, ogni cosa al suo posto (1 gennaio, sera)

Anche la versione con sette tasti è stata rifiutata dal proprietario, che ha mostrato una schermata di World of Warcraft durante un'incursione: è ordinata perché ogni cosa ha un posto fisso, non perché i tasti siano pochi. Vale per Guerriero, Mago e Negromante (`neat()` in `war.gd`); le altre 18 classi tengono la schermata precedente.

- **Posti fissi** (`fight_frames.gd`): ritratto proprio e del bersaglio in alto a sinistra, gruppo in colonna sotto, mappa ed effetti in alto a destra, registro in basso a sinistra (solo computer), caselle in basso, tasti delle pagine in basso a destra (solo computer). In mezzo allo schermo restano nomi, vita e numeri. Nessuna frase di consiglio.
- **Caselle** (`spell_bars.gd`): due file da 12 sul computer, due da 6 sul telefono. Ognuno mette le magie dove vuole, trascinandole dalla pagina "Le tue magie" (tasto "Magie", o pressione lunga sul telefono fuori dagli scontri). La disposizione si salva per classe e per dispositivo in `duel/barre`.
- **Icone** (`spell_icons.gd`, `assets/icons/spells.webp`): dipinte apposta; `scripts/spell_icons.py CARTELLA` rifà il foglio.
- **Ritratti** (`faces.gd`): una fotografia della testa, fatta una volta per personaggio.
- **Telecamera** (`sightline.gd`): più lontana, sale sui pendii. I compagni stanno ai lati dell'eroe.
- **Banco di prova**: "Comincia in gruppo" porta Ilde e Nerio. Misure ritoccate perché ora anche il telefono ha tutte le magie: `KEEN` 1.55 per il Mago e 1.3 per il Negromante, `WEAR` 5.

Restano aperti: una rotazione fissa senza mai interrompere vince ancora col Mago e col Negromante; nel mondo aperto ragionare rende poco.

## Tactical Combat 4.0: la regia dei nemici (1 gennaio, notte)

La terza versione è stata rifiutata giocandola: i nemici attaccavano sempre, le creature del Negromante cadevano subito, non si capiva quale decisione prendere. Vale per Guerriero, Mago e Negromante da soli (`strict` in `war.gd`) e per i nemici sotto il rango di capo (`led`). I capi tengono il loro passo. Dove questa sezione contraddice le precedenti, vale questa.

| Causa nel codice | Correzione |
|---|---|
| Ogni nemico dava i colpi leggeri con un orologio suo, anche mentre un altro preparava: un attacco ogni 1,0-1,4 secondi | `combat_director.gd` decide chi preme: due nemici al massimo, uno in mischia, un colpo preparato per volta, colpi leggeri in comune ogni 3,7-5,5 secondi, silenzio dopo un colpo importante. Chi aspetta gira, si mette al riparo, protegge o cura |
| `Rules.quarry` conosceva solo eroe e compagni: le creature non erano mai odiate | le creature hanno un numero (`SERVANT`) nella stessa tabella dell'odio; il Guardiano genera il 250% e il suo Provoca dura 4 secondi, ricarica 12 (poi resta l'odio accumulato) |
| Al banco le creature soffrivano quattro volte tanto (`WEAR`) e i colpi crescevano per classe (`BITE`, `KEEN`) | tolti. Il danno è scritto in punti di vita per classe: `PAIN` per l'eroe, `SERVANT` per le creature |
| Ogni creatura bloccava Essenza, e si passava il tempo a rievocare | due creature (tre per l'Evocatore dal livello 15), nessun blocco, 3 Essenza al secondo |

**Incontro pilota** (banco di prova): Combattente, Incantatore e Guaritore insieme. Rituale di guarigione 3,5 secondi, cura il 25%, si interrompe. Scudo spirituale: 60% in meno per 8 secondi, si cambia bersaglio o si aspetta. Il colpo pericoloso si legge sulla barra e in un solo avviso in alto, con il tasto che risponde.

**Schermata.** Un avviso urgente per volta, che sul telefono si può toccare. Numeri, registro ed effetti secondari si spengono da Opzioni, Combattimento, "Cosa vedi". Sotto il ritratto le creature hanno vita e numero di nemici addosso.

**Chi sbaglia non viene punito**: Interrompi a vuoto non costa nulla; Parata troppo presto torna pronta dopo 5 secondi e non toglie Furia.

Per tarare: `plan`, `PAIN`, `POWER` e `SERVANT` in `combat_director.gd`; creature in `PILOT` (`hearts/negromante.gd`); magie dei nemici in `PILOT` e `PILOT_BOOKS` (`war_rules.gd`).

**Misure** (`tests/four_hands.gd -- --measure --seeds=4`): gli stessi semi giocati da quattro mani. Passivo non preme nulla, casuale preme a caso, base segue una rotazione senza reagire, tattico interrompe, difende e sceglie.

| Classe | Mano | Vittorie | Durata | Vita persa | Persa al netto delle cure | Creature perse |
|---|---|---|---|---|---|---|
| Guerriero | passivo | 0% | 67 s | 110 | 100 | |
| Guerriero | casuale | 100% | 83 s | 83 | 17 | |
| Guerriero | base | 100% | 50 s | 39 | 11 | |
| Guerriero | tattico | 100% | 36 s | 10 | 3 | |
| Mago | passivo | 0% | 42 s | 100 | 100 | |
| Mago | casuale | 100% | 98 s | 70 | 17 | |
| Mago | base | 100% | 62 s | 69 | 38 | |
| Mago | tattico | 100% | 33 s | 32 | 11 | |
| Negromante | passivo | 0% | 93 s | 124 | 100 | 2,0 |
| Negromante | casuale | 25% | 124 s | 222 | 56 | 8,0 |
| Negromante | base | 100% | 39 s | 22 | 0 | 0,8 |
| Negromante | tattico | 100% | 34 s | 19 | 4 | 0,5 |

Guardiano lasciato solo: 52-54 secondi contro un nemico, 31-37 contro tre. Attacco nemico ogni 2,2-3,0 secondi, mai due preparati insieme, mai più di uno in mischia.

Queste mani sono programmi: dicono che le regole fanno quello che è scritto, non che lo scontro sia piacevole. Lo decide chi gioca.

## Prove

| Prova | Cosa controlla |
|---|---|
| `war_core` | Bersaglio, colpo automatico, pausa, lanci, risorse, interruzioni, odio, compagni, Custode |
| `war_fights` | Le 21 classi contro ogni scontro: `--all --rows=0,2,4,5 --table`, `--style=svelto` per chi preme a caso, `--mates=oreste,ilde` |
| `hearts` | La meccanica di ogni classe, una per una |
| `identity` | Se le classi si distinguono dai soli numeri, con `scripts/identity.py` |
| `four_hands` | Lo stesso scontro giocato da passivo, casuale, base e tattico |
| `war_wild` | Gruppi di nemici nel mondo aperto |
| `war_saves` | Personaggi creati dal gioco precedente, aperti in questo: `--make`, `--read`, `--check` |
| `spell_bars` | Caselle: posti, trascinamento, salvataggio, tasti, telefono |
| `bench_page`, `bench_touch` | Il banco di prova su computer e telefono |
| `capture_war`, `capture_war_pages` | Immagini |

Salvataggi vecchi: 21 personaggi creati con la versione `4d5785b`, uno per classe, con specializzazione, evoluzione, talenti, ranghi, oggetti indossati e tappe della storia. Ogni voce salvata è stata confrontata, 10.605 in tutto: nessuna differenza.

Non provato: esportazione Web, telefono vero, persone.
