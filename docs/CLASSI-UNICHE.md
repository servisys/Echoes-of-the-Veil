# Ventuno classi, ventuno modi di giocare

Stato al 31 dicembre 2026. Matteo ha chiesto di metterle in produzione con la versione successiva alla 0.1.364.1230.

Ogni classe ha una meccanica che nessun'altra possiede e che si usa di continuo, non ogni due minuti. Le tre specializzazioni cambiano il modo di usarla. Tutte e 21 sono **giocabili** nel combattimento tattico, da soli.

## Che cosa rendeva simili le classi

L'analisi è stata fatta sul codice del combattimento tattico del 31 dicembre, classe per classe. Tutte e 21 seguivano lo stesso stampo:

1. un colpo che raccoglie la risorsa (tasto 1);
2. un colpo che la spende, sempre più forte del 75% se una condizione è vera (tasto 2);
3. un segno o un veleno da tenere sul nemico per 12-18 secondi;
4. un colpo di fortuna che ogni tanto si accende gratis;
5. una difesa di 6-7 secondi ogni 30-45;
6. una finestra d'attacco ogni minuto;
7. un colpo finale, un controllo o un attacco di gruppo.

Cambiavano nomi, icone, risorsa e condizione. Il ragionamento no: raccogli, tieni il segno, spendi quando si accende.

| Gruppo | Che cosa avevano in comune |
|---|---|
| Guerriero, Paladino, Forgiatore | Raccogli da vicino, spendi intorno a te, uno scudo |
| Barbaro, Ladro, Monaco, Signore del Branco | Raccogli da vicino, fai sanguinare, spendi |
| Mago, Stregone, Warlock, Tessitore, Onironauta | Lancio da fermo che accumula, scoppio quando è carico |
| Negromante, Warlock | Due maledizioni sul nemico, poi il colpo grande |
| Chierico, Druido, Bardo | Lancio, segno sacro o lunare, cura quando serve |
| Burattinaio, Cartografo, Architetto | Tre segni sul nemico, poi il colpo grande |

## Che cosa è cambiato

- I due tasti principali e le sei abilità di ogni classe sono stati riscritti attorno alla nuova meccanica.
- Sono spariti lo stampo raccogli-spendi, il colpo di fortuna uguale per tutti e il bonus del 75%.
- Sopra la vita dell'eroe c'è uno strumento diverso per ogni classe: il battito del Bardo, la pagina del Mago, i patti con la scadenza, i punti deboli.
- Quando non c'è nessuno da colpire, il primo tasto fa qualcosa nel mondo, diverso per ogni classe.
- La spiegazione si legge da **Opzioni, Combattimento**, prima voce, e nella pagina di benvenuto.

Sono rimasti com'erano: abilità della classe, dell'origine, della specializzazione, dell'evoluzione e dei maestri, talenti, ranghi, oggetti e salvataggi. Dove una vecchia abilità si sovrapponeva alla nuova meccanica, ora la alimenta: il Gelo del Mago scrive un glifo, l'Incisione dell'Emomante lascia un coagulo, la Torretta del Forgiatore si scalda.

## La matrice delle 21 classi

### Che cosa si fa

| Classe | Meccanica esclusiva | Che cosa decidi ogni pochi secondi | La sequenza | Il rischio |
|---|---|---|---|---|
| **Guerriero** | Equilibrio | Quando parare: la finestra dura meno di un secondo | Aspetta, para, rispondi, rompi l’Equilibrio, affonda | Una parata a vuoto toglie Furia e scopre |
| **Barbaro** | Furore | Restare nel Furore o uscirne adesso | Accumula fuori, brucia dentro, urla per uscire | Se si spegne da solo: 6 secondi sfinito |
| **Ladro** | Punti deboli | Quale punto aprire, e da che lato | Fai voltare, apri tre punti, chiudi | Il fianco si apre solo di fronte, e ti scopre |
| **Monaco** | Forme | Quale Forma scrivere con le prossime tre mosse | Mai la stessa mossa due volte, mai la stessa Forma due volte | Un errore spezza la Forma e la Disciplina |
| **Paladino** | Giuramenti | Quale giuramento posso davvero mantenere | Giura, mantieni, spendi il Potere | Un voto spezzato lascia una Colpa che indebolisce |
| **Ranger** | Caccia | Dove mettere i piedi, dove la trappola | Tieni 8-15 metri, studia, attira, finisci | Sotto 5 metri non ferisce quasi più |
| **Mago** | Formule | Quale formula comporre per questo momento | Scrivi tre glifi, lancia; una la tieni da parte | Lanciare chiede di stare fermo; la pagina sbagliata costa tempo |
| **Stregone** | Metamagia | Come piegare l’incanto mentre parte | Lancia, aspetta l’ultimo tratto della barra, piega | A 100 di Instabilità esplode qualcosa |
| **Warlock** | Patti | Quanto debito reggere, quando pagarlo | Prendi a prestito, colpisci, paga negli ultimi 4 secondi | Un patto scaduto si paga con la vita |
| **Chierico** | Sigilli | Che cosa succederà fra poco, e a chi | Sigillo prima, Favore quando scatta, intervento | Un sigillo inutile è mana buttato |
| **Druido** | Le tre pelli | In quale pelle stare adesso | Cambia prima che la pelle si stanchi | Una pelle stanca vale metà |
| **Bardo** | Battito e armonia | Suonare sul battito, e quale nota | Quattro note a tempo, una Strofa; tre Strofe, un’Armonia | Fuori tempo la battuta è persa |
| **Negromante** | Servitori | Chi evocare, chi sacrificare e quando | Evoca, ordina, sacrifica chi sta per cadere | I servitori trattengono Essenza e possono cadere tutti |
| **Emomante** | Sangue sospeso | Richiamare il sangue o scagliarlo | Paga vita, raccogli o lancia entro 10 secondi | La vita è l’unica risorsa, e si può perdere |
| **Tessitore d’Anime** | Anime | Tenere le anime o spenderle | Strappa nel momento giusto, in un certo ordine, tessi | Tessere toglie i doni che portavi |
| **Signore del Branco** | Istinto | A quale bestia chiedere, e quando farla riposare | Fischia nel momento giusto per ognuna, fai riposare la più stanca | Una bestia sfinita non risponde |
| **Onironauta** | Lucidità | Dove mettere i fantasmi, quando svegliarlo | Fantasma, colpo a vuoto, Lucidità giù, Incubo | Il nemico non crede sempre al fantasma |
| **Burattinaio** | Fili e tensione | Dove mandare la marionetta | Lega, allontana, tira o recidi | Oltre 11 metri il filo si spezza |
| **Forgiatore di Reliquie** | Officina | Quale costruzione, con quale runa, quanto scaldarla | Costruisci, martella accanto, raffredda in tempo | A 100 di calore scoppia, anche addosso |
| **Architetto d’Ossa** | Cantiere d’ossa | Quale pezzo mettere, quale staccare | Raccogli ossa, scegli il pezzo, usa l’ultimo | Staccare un pezzo indebolisce la creatura |
| **Cartografo del Vuoto** | Varchi | Dove aprire i due varchi | Apri lontano, colpisci attraverso, attraversa, fai collassare | I varchi sbagliati non servono a niente |

### Che cosa la distingue

| Classe | Risorsa | Capacità tattica | Rapporto con i nemici | Punto debole | Fuori dai combattimenti |
|---|---|---|---|---|---|
| **Guerriero** | Furia | Regge più nemici chiamandoli a sé | Toglie Equilibrio finché cade | Lento contro chi sta lontano | Sfidi un nemico che non ti ha visto: accetta, e viene da solo. |
| **Barbaro** | Furia | Brevi finestre di danno fortissimo | Li trascina addosso, o li fa scappare | Nel Furore non può difendersi | Spacchi tutto ciò che hai a portata. |
| **Ladro** | Energia | Sparisce e ricomincia dall’ombra | Li fa voltare, li zittisce, li inchioda | Poca vita, dipende dalla posizione | Per 25 secondi i nemici ti notano solo da vicino. |
| **Monaco** | Energia | Dodici Forme: cura, stordisce, scopre, protegge | Gira attorno e li sposta di un passo | Tutto da vicino e senza pause | Mediti: recuperi 12 vita e parti con la Disciplina già alta. |
| **Paladino** | Fervore | Trasforma le ferite che prende in potere | Ne sceglie uno, e lo dichiara | Sotto un voto non può cambiare idea | Giuri di camminare senza combattere: arrivi al prossimo scontro con due Poteri sacri. |
| **Ranger** | Concentrazione | Prepara il terreno prima dello scontro | Li fa passare dove vuole lui | Chi gli arriva addosso | Leggi le tracce: quanti nemici ci sono entro 60 metri, dove, e chi è il più vicino. |
| **Mago** | Mana | Dieci formule complete per ogni bisogno | Gela e poi frantuma, acceca, scopre | Nessuna risposta immediata, se non preparata | Studi: prepari una formula per il prossimo scontro. |
| **Stregone** | Magia innata | Decide all’ultimo istante, anche di rinunciare | Spezza i lanci con l’incanto stesso | L’esito non è mai del tutto suo | Ti sposti di 8 metri in un lampo, ma l’Instabilità sale. |
| **Warlock** | Potere | Forte subito, senza accumulare | Li fa pagare al posto suo | Ogni vantaggio ha una scadenza | Firmi un patto in anticipo: uno scudo adesso, il conto nel prossimo scontro. |
| **Chierico** | Devozione | Annulla il danno prima che arrivi | Li punisce quando cominciano qualcosa | Debole se non sa leggere il nemico | Benedici il viaggio: i sigilli aspettano per un minuto e mezzo. |
| **Druido** | Linfa viva | Tank, healer e attaccante nello stesso scontro | Li richiama, li afferra, li evita | Non può restare nella pelle preferita | Voli basso da Corvo: più svelto, e notato meno. |
| **Bardo** | Respiro | Tre effetti continui insieme, per tutti | Li addormenta o ne spezza il canto | Parte piano: le Strofe vanno costruite | Suoni una marcia: per 30 secondi cammini più in fretta. |
| **Negromante** | Essenza | Mette altri fra sé e il nemico | Li circonda, spezza un lancio con un sacrificio | Da solo quasi non ferisce | Evochi in anticipo: i servitori ti seguono sulla strada. |
| **Emomante** | Sangue | Trasforma ferite in danno e ritorno | Pareggia la sua vita con quella del nemico | Muore di fretta | Ascolti i cuori: senti i nemici entro 45 metri, anche dietro i muri. |
| **Tessitore d’Anime** | Filo d’anima | Sceglie l’effetto con l’ordine delle anime | Quello che fanno decide cosa ottiene | Deve provocarli per avere Ira | Ascolti i resti: un’anima ti segue nel prossimo scontro. |
| **Signore del Branco** | Fiato | Tre bestie con tre momenti diversi | Li accerchia | Con le bestie sfinite resta solo | Mandi il Falco: conta i nemici entro 90 metri e dice se uno è forte. |
| **Onironauta** | Sonno | Fa colpire i nemici fra loro | Cambia ciò che credono di vedere | Quasi nessun danno diretto | Addormenti per 9 secondi un nemico che non ti ha visto. |
| **Burattinaio** | Attenzione | Combatte da un punto in cui non è | Li unisce e li trascina | Senza marionetta è disarmato | Mandi avanti la marionetta: chi è vicino guarda lei per 5 secondi. |
| **Forgiatore di Reliquie** | Fiato di mantice | Presidia un punto | Li tiene dentro l’officina | Legato al posto dove ha costruito | Ripari arma e armatura: valgono il 6% in più per 2 minuti. |
| **Architetto d’Ossa** | Midollo | Una creatura diversa per ogni scontro | Uno solo dei due corpi prende i colpi | Lento a cominciare | Raccogli ossa, e con abbastanza ossa costruisci la creatura prima di combattere. |
| **Cartografo del Vuoto** | Vuoto | Sposta sé e i nemici | Li butta fuori dall’altro lato | Senza distanza non ferisce | Segni un punto: premendo ancora ci torni, da 90 metri. |

## Classe per classe

I numeri fra parentesi sono i livelli in cui l’abilità arriva. Le descrizioni sono quelle che si leggono nel gioco.

### Guerriero: Equilibrio

Aspetta il colpo del nemico e paralo all’ultimo istante. Ogni parata gli toglie Equilibrio: quando cade, è tuo.

**Abilità:** Scudata (1), Parata (1), Contrattacco (2), Affondo (4), Guardia alta (6), Grido di sfida (8), Provocazione (3), Spazzata di scudo (10).

- **Bastione.** Le parate mettono da parte il Peso dei colpi fermati, fino a 60. L’Affondo lo libera tutto in un’onda.
- **Maestro d’armi.** Il nemico scopre un lato alla volta. La mossa giusta su quel lato gli toglie il doppio dell’Equilibrio.
- **Condottiero.** Più nemici guardano te, più colpisci forte. L’Equilibrio che togli a uno passa per metà agli altri che ti guardano.

### Barbaro: Furore

Entra nel Furore quando hai 40 Furia: colpi rapidi e feroci che la bruciano. Esci prima che finisca con un ultimo urlo, o resti sfinito.

**Abilità:** Fendente (1), Furore (1), Lacerare (2), Tutto o niente (4), Pelle dura (6), Ultima forza (8), Urlo (7), Turbine (10).

- **Berserker.** Sotto metà vita il Furore brucia la metà. Più sei vicino a cadere, più a lungo puoi restarci.
- **Totemico.** Entrando pianti il totem dell’ultima cosa che hai fatto: Lupo ferisce, Aquila accelera, Orso protegge. Il Furore vale solo lì attorno.
- **Spaccaterra.** Ogni colpo nel Furore apre una crepa sotto il nemico. L’ultimo urlo le fa saltare tutte insieme.

### Ladro: Punti deboli

Fagli perdere le tue tracce, apri gola, fianco e tendine, poi chiudi. Il colpo finale fa cose diverse secondo quali punti hai aperto.

**Abilità:** Stoccata (1), Colpo mortale (1), Taglio alla gola (2), Affondo al fianco (4), Sparire (6), Taglio al tendine (8), Finta (3), Cortina di fumo (10).

- **Assassino.** I punti aperti dall’ombra restano aperti il doppio e non costano. Con tutti e tre, il Colpo mortale uccide chi è sotto un quarto di vita.
- **Avvelenatore.** Ogni punto aperto è una via per il veleno. Il Colpo mortale non li chiude: fa correre tutto il veleno insieme.
- **Ombra.** Quando sparisci o fingi, un doppio resta al tuo posto e prende i colpi. Il Colpo mortale parte anche da lui.

### Monaco: Forme

Pugno, Calcio e Palmo: tre mosse in fila fanno una Forma, e l’ordine decide quale. Mai la stessa mossa due volte, mai la stessa Forma due volte: la Disciplina cresce solo se cambi.

**Abilità:** Pugno (1), Calcio (1), Palmo (2), Tocco dei meridiani (4), Respiro profondo (6), Mente vuota (8), Spazzata (7), Passo del loto (10).

- **Mille Mani.** Le Forme sono di quattro mosse e valgono il doppio: la quarta ripete l’effetto della prima Forma che contiene.
- **Via dell’Acqua.** I danni che subisci scorrono in un bacino e ti feriscono dopo. Ogni Forma ne lava via una parte.
- **Palmo vibrante.** Ogni Forma diversa lascia una vibrazione nel nemico. Il Tocco dei meridiani le fa suonare tutte.

### Paladino: Giuramenti

Giura qualcosa e mantienilo entro pochi secondi. Un voto mantenuto dà Potere sacro, uno spezzato lascia una Colpa che indebolisce.

**Abilità:** Martellata (1), Giuro di punire (1), Giuro di proteggere (2), Giudizio (4), Scudo divino (6), Espiazione (8), Giuro misericordia (3), Voto solenne (10).

- **Protettore.** Il voto di Proteggere vale anche per i compagni e dà due Poteri, ma chiede un colpo in più.
- **Vendicatore.** I voti di Punire si incatenano: ognuno mantenuto rende il prossimo più breve e più forte. Il primo spezzato azzera tutto.
- **Luminare.** Misericordia consacra la terra dove giuri: finché ci resti dentro, i nemici bruciano al posto dei tuoi colpi.

### Ranger: Caccia

Resta fra 8 e 15 metri: lì ogni tiro studia la preda. Semina trappole sulla sua strada e falla passare di lì. Quando la conosci bene, il Tiro studiato la finisce.

**Abilità:** Freccia (1), Trappola (1), Segna la preda (2), Tiro studiato (4), Disimpegno (6), Esca (8), Spina uncinata (5), Scatta! (10).

- **Cecchino.** Da fermo studi al doppio e vedi fino a 24 metri, ma puoi tenere una trappola sola.
- **Trappolista.** Le trappole sono cinque e di tre tipi, a turno: Laccio, Spine, Scoppio. Una che scatta fa scattare le vicine.
- **Guardaboschi.** Il lupo non ferisce: spinge la preda verso la trappola più vicina. Tu scegli quando.

### Mago: Formule

Scrivi fino a tre glifi di Fuoco, Gelo o Arcano, poi lancia: la combinazione decide l’incanto. Dieci formule complete, ognuna per un momento diverso. Una puoi tenerla da parte.

**Abilità:** Glifo di Fuoco (1), Glifo di Gelo (1), Lancia la formula (1), Glifo d’Arcano (4), Specchio di mana (6), Pagina segreta (8), Forma d’agnello (5), Doppia lettura (10).

- **Piromante.** Dopo ogni incanto un glifo di Fuoco resta acceso sulla pagina: scrivi prima, ma devi farci i conti.
- **Criomante.** Chi è bloccato resta di ghiaccio più a lungo, e la Frantumazione rimbalza sui vicini: prepara, poi rompi.
- **Arcanista.** La pagina ha quattro glifi. Il quarto non cambia l’incanto: lo rende più forte della metà.

### Stregone: Metamagia

Un incanto solo, che pieghi mentre lo lanci: più forte, gemello, rapido, distorto. Chi lo piega nell’ultimo tratto della barra si agita la metà. A 100 di Instabilità esplode qualcosa, forse tu.

**Abilità:** Magia selvaggia (1), Potenzia (1), Gemina (2), Affretta (4), Riassorbi (6), Lasciati andare (8), Distorci (3), Radice del potere (10).

- **Sangue di drago.** L’incanto è un soffio: colpisce tutti davanti a te fino a 8 metri, e ogni modifica ti copre di scaglie. Devi andare vicino.
- **Tempesta.** Lanci camminando, e l’incanto salta su un nemico in più per ogni modifica.
- **Magia selvaggia.** Ogni lancio nasce già piegato a caso. L’Ondata arriva a 70 e tira due dadi: tieni il migliore.

### Warlock: Patti

Prendi adesso e paga dopo: potere, scudo, forza. Ogni patto ha una scadenza e gli interessi crescono. Pagalo negli ultimi 4 secondi e il patrono ti premia; lascialo scadere e paghi con la vita.

**Abilità:** Folgore occulta (1), Patto di potere (1), Salda (2), Usura (4), Patto di scudo (6), Patto di forza (8), Cedi il debito (5), Rinnova (10).

- **Patto dell’Abisso.** Un patto scaduto apre un abisso di tentacoli: ti costa vita, ma divora chi ti sta intorno. A volte conviene non pagare.
- **Patto del Demone.** Un famiglio fa da garante: più patti hai, più è feroce. Sacrificalo e ne cancella uno intero.
- **Patto dell’Occhio.** Il patrono guarda, e chiede. Fai ciò che vuole in tempo e cancella lui il patto più vecchio.

### Chierico: Sigilli

Poni un sigillo prima che serva: Scudo aspetta un colpo, Vita aspetta una ferita, Ira aspetta un lancio. Se scatta, guadagni Favore. Con il Favore chiedi un intervento.

**Abilità:** Raggio (1), Sigillo di Scudo (1), Sigillo di Vita (2), Intervento: Castigo (4), Intervento: Rifugio (6), Miracolo (8), Sigillo d’Ira (3), Veglia (10).

- **Guaritore.** Un sigillo che scatta passa subito, più debole, a chi sta peggio in quel momento.
- **Esorcista.** Il sigillo d’Ira si pone sul nemico e scatta a ogni cosa che fa, fino a tre volte. Gli altri durano meno.
- **Oracolo.** Chi indovina il momento vince doppio: un sigillo che scatta entro 3 secondi vale due Favori, gli altri nessuno.

### Druido: Le tre pelli

Umano cura, Orso regge, Corvo ferisce. Ogni pelle si stanca mentre la porti e riposa quando non la usi: una pelle stanca vale metà. Cambia prima, e ogni arrivo ha il suo effetto.

**Abilità:** Prima mano (1), Seconda mano (1), Pelle d’Orso (2), Pelle di Corvo (4), Corteccia (6), Ruota delle stagioni (8), Pelle d’Uomo (3), Due pelli (10).

- **Orso antico.** L’Orso stanco non si indebolisce: s’infuria. Ferisce la metà in più, ma non puoi cambiare finché non è riposato a metà.
- **Corvo della tempesta.** Il Corvo lascia nuvole dove passa: tuonano su chi ci sta sotto. Muoviti e semina il cielo.
- **Guardiano delle radici.** Ogni pelle che lasci pianta un seme. Quando sono a terra tutti e tre, il bosco fiorisce: cura te e ferisce loro.

### Bardo: Battito e armonia

Suona sul battito: quattro note a tempo diventano una Strofa che continua a suonare da sola. Tre Strofe insieme fanno un’Armonia. Fuori tempo, la battuta si perde.

**Abilità:** Nota acuta (1), Nota grave (1), Nota media (2), Crescendo (4), Fermata (6), Doppio tempo (8), Stonatura (5), Ritornello (10).

- **Canto di guerra.** L’Assalto passa alle armi: ogni Strofa d’Assalto rafforza te e i compagni invece di colpire da sola.
- **Ninna nanna.** Ogni Strofa di Conforto è una ninna nanna: logora il nemico, tutti agiscono più piano, e con tre si addormentano.
- **Virtuoso.** Suoni in controtempo, fra un battito e l’altro. La battuta è di tre note e le Strofe durano meno: non smetti mai.

### Negromante: Servitori

Non combatti tu: comandi. Evoca chi ti serve, dai l’ordine, e sacrificali prima che cadano da soli. Ognuno in piedi trattiene 15 Essenza.

**Abilità:** Assalto (1), Evoca Lama (1), Evoca Guardiano (2), Evoca Spettro (4), Cerchia (6), Marcia dei morti (8), Sacrificio (3), Tributo (10).

- **Evocatore.** Ne reggi cinque invece di quattro, e ognuno di loro trattiene meno Essenza. Un tipo per ogni mestiere rende tutti più forti.
- **Pestifero.** I servitori sono malati: contagiano chi toccano, e marciscono. Falli morire in mezzo ai nemici.
- **Mietitore.** Prendi la falce: l’Assalto diventa un tuo colpo da vicino, tanto più forte quanti più servitori hai accanto, e li consuma.

### Emomante: Sangue sospeso

Paghi tutto con la vita. Quello che paghi resta sospeso in coaguli per 10 secondi: richiamalo e torna vita, scaglialo e diventa una ferita. Se lo dimentichi è perso.

**Abilità:** Vena aperta (1), Richiama (1), Scaglia (2), Fiume rosso (4), Crosta (6), Febbre (8), Pareggio (5), Laccio di sangue (10).

- **Sovrano Cremisi.** Anche i nemici che feriscono perdono coaguli: il loro sangue vale il doppio, ma dura solo 5 secondi.
- **Martire.** Meno vita hai, più ferisci, fino al 70% in più. Sopra metà vita i coaguli richiamati non ti curano: stai in basso, e lo scegli.
- **Custode Sanguigno.** I coaguli non vengono da te: restano a terra e curano chi ci passa sopra, te o un compagno. Muoviti fra di loro.

### Tessitore d’Anime: Anime

Strappi al nemico l’anima di ciò che sta facendo: Ira se attacca o canta, Quiete se è bloccato, Fame altrimenti. Ognuna ti dà un dono finché la tieni. Tesserle insieme è più forte, ma le perdi.

**Abilità:** Strappo (1), Intreccio (1), Mano quieta (2), Fondi (4), Lascia andare (6), Marea d’anime (8), Aizza (3), Riavvolgi (10).

- **Collezionista.** Porti cinque anime e i doni valgono il doppio. Tessi solo quando le hai tutte e tre: allora la prima resta.
- **Posseduto.** Tre anime uguali ti possiedono: per 10 secondi cambi natura, e non puoi più strappare né tessere.
- **Evocatore degli Echi.** Le anime tessute non svaniscono: camminano come Echi per 10 secondi, e chi sopravvive torna da te.

### Signore del Branco: Istinto

Ogni bestia risponde a una cosa: il Lupo a chi sanguina, il Cinghiale a chi vacilla, il Falco a chi lancia o sta lontano. Provoca tu l’occasione giusta per quella riposata.

**Abilità:** Colpo di lancia (1), Fischio (1), Fallo sanguinare (2), Sgambetto (4), Intorno a me! (6), Luna di caccia (8), Accerchiatelo (5), A cuccia (10).

- **Alfa.** Sei la quarta bestia: dopo ogni assalto del branco il tuo colpo ne è uno anche lui, e se lo alterni non si stanca nessuno.
- **Muta di caccia.** La preda cambia: colpire un nemico diverso dall’ultimo fa ripartire tutto il branco più riposato.
- **Custode delle bestie.** Le bestie prendono i colpi per te. Quando ne fai riposare una ti lascia uno scudo pari alla sua fatica.

### Onironauta: Lucidità

Ogni nemico ha una Lucidità. Metti fantasmi accanto a lui: colpisce loro, e ogni colpo a vuoto gliene toglie. A zero entra nell’Incubo: colpisce se stesso e i suoi.

**Abilità:** Sussurro (1), Fantasma (1), Scambio di sogno (2), Risveglio brusco (4), Banco di nebbia (6), Teatro d’ombre (8), Sonno profondo (3), Falso risveglio (10).

- **Tessitore di illusioni.** Il fantasma colpito si sdoppia una volta, e tu puoi confonderti fra loro: finché ne hai due, nemmeno i colpi a te ti trovano sempre.
- **Incubo.** Non portarlo a zero: fra 1 e 40 di Lucidità il terrore lo consuma sempre di più. A zero si sveglia, e devi ricominciare.
- **Sognatore lucido.** Combatti tu, da dentro il sogno: ogni scambio con un fantasma rende il prossimo Sussurro un colpo alle spalle da vicino.

### Burattinaio: Fili e tensione

I fili uniscono la marionetta ai nemici. Mandala lontano: più il filo è lungo, più è teso. Tiralo per trascinarli, recidilo per ferirli. Oltre 11 metri si spezza da solo.

**Abilità:** Lega (1), Manda la marionetta (1), Tira i fili (2), Recidi (4), Controfigura (6), Danza macabra (8), Appendi (3), Ricuci (10).

- **Marionettista.** Le marionette sono due e colpiscono forte: ogni filo si tende dalla più lontana. Mandale ai lati opposti del nemico.
- **Ragnatela.** I fili restano a terra dove li tendi: chi li attraversa si impiglia. Disegna la tela prima che arrivino.
- **Regista.** Il primo legato è il Protagonista: ogni ferita agli altri la sente anche lui per un terzo. Scegli bene il primo filo.

### Forgiatore di Reliquie: Officina

Costruisci scegliendo modello e runa, poi martella accanto alla costruzione: agisce subito e si scalda. Fra 60 e 90 di calore vale il doppio; a 100 scoppia. Falle raffreddare a turno.

**Abilità:** Martella (1), Costruisci (1), Cambia modello (2), Cambia runa (4), Tempra (6), Circuito (8), Sposta l’officina (3), Sfiato (10).

- **Artificiere.** Tre costruzioni invece di due. A 100 di calore non si perdono: scoppiano sui nemici e puoi ricostruire subito.
- **Runista.** Due costruzioni con rune diverse creano una Reazione a ogni martellata: Brace e Brina accecano, Brace e Tuono esplodono, Brina e Tuono bloccano.
- **Corazza viva.** La costruzione la indossi: una sola, e te la porti addosso. Il calore è il tuo, e i colpi che prendi ti scaldano.

### Architetto d’Ossa: Cantiere d’ossa

Costruisci una creatura sola, pezzo per pezzo: Artigli feriscono, Costole attirano i colpi, Ali la rendono svelta, Cranio lancia. Ogni pezzo si può staccare e usare: lei ne resta senza.

**Abilità:** Scheggia (1), Innesta (1), Disegna (2), Stacca e scaglia (4), Gabbia toracica (6), Ossario (8), Carica! (3), Smonta (10).

- **Costruttore.** Sette pezzi. Ogni disegno completo ha un effetto: due pezzi per tipo la rendono Perfetta, cinque uguali la rendono Estrema.
- **Colosso.** La creatura consuma se stessa: è molto più forte, ma perde un pezzo ogni 7 secondi. Continua a costruire o cadrà.
- **Osteomante.** I pezzi li porti tu. Artigli, Costole, Ali e Cranio cambiano il tuo corpo, e combatti da vicino.

### Cartografo del Vuoto: Varchi

Apri due varchi e tienili lontani fra loro. Ciò che entra da uno esce dall’altro: i tuoi colpi, i nemici, tu. Più strada saltano, più fanno male.

**Abilità:** Linea (1), Apri varco (1), Varco lontano (2), Attraversa (4), Devia (6), Collasso (8), Spinta nel varco (3), Scambio (10).

- **Viandante.** Ogni attraversamento ti dà tre Passi: la Linea parte due volte. I varchi si consumano dopo tre passaggi, e ne servono sempre di nuovi.
- **Geometra.** I varchi sono tre. Chi sta dentro il triangolo subisce la Linea insieme al bersaglio, e fatica a uscirne.
- **Fratturatore.** I varchi diventano instabili e crescono. Falli collassare al momento giusto: dopo dodici secondi scoppiano da soli, anche su di te.
## Verificato e soltanto progettato

**Verificato con prove automatiche**

- Tutte e 21 le meccaniche si giocano: una prova per ogni classe usa la meccanica, le tre specializzazioni e l'azione fuori dai combattimenti.
- Le 21 classi, le 63 specializzazioni, l'incursione della Fonderia e i primi livelli sono stati giocati da un giocatore automatico che segue i consigli dello schermo.
- I salvataggi della versione precedente si aprono: 21 personaggi, 10.605 voci confrontate, nessuna persa.
- Le schermate del combattimento e della spiegazione sono state guardate a 1600x900 e a 844x390.

**Soltanto progettato, o non provato**

- Nessuna persona ha ancora giocato queste classi. Che siano *divertenti* è un'ipotesi.
- Nessuna prova su un telefono vero, e nessuna versione per il browser costruita.
- In gruppo con altri giocatori resta il combattimento classico: lì le meccaniche nuove non ci sono.
- Le evoluzioni segrete funzionano come prima. Nessuna è stata ripensata sulla nuova meccanica.

## Test di differenziazione

| Test | Come | Esito |
|---|---|---|
| A. Identità | Un programma prova a indovinare la classe dai soli numeri dello scontro (ritmo, distanza, risorse, cure, creature), senza nomi | 121 scontri su 126 riconosciuti (a caso sarebbero 6) |
| B. Decisioni | Confronto a mano della colonna "Che cosa decidi" | 21 decisioni diverse. È un giudizio, non una misura |
| C. Rotazioni | Compresa nel test A | Nessuna classe ha più lo stampo raccogli-spendi |
| D. Rischio | Confronto a mano della colonna "Il rischio" | 21 rischi diversi. È un giudizio, non una misura |
| E. Rigiocabilità | Serve una persona | **Non verificato** |
| F. Specializzazioni | Stesso metodo del test A, dentro ogni classe | 112 su 126 riconosciute come la specializzazione giusta fra tutte e 63 (a caso sarebbero 2) |

## Differenze ancora insufficienti

**Fra classi.** Gli scambi del programma sono cinque: due volte Tessitore per Bardo, una Stregone per Mago, una Warlock per Emomante, una Onironauta per Burattinaio. Le coppie più vicine nei numeri, dove 0,59 è la distanza fra due partite della stessa classe:

| Coppia | Distanza | Che cosa hanno ancora in comune |
|---|---|---|
| Burattinaio e Tessitore d'Anime | 0,46 | Distanza media, ritmo regolare, risorsa quasi sempre piena |
| Architetto d'Ossa e Burattinaio | 0,53 | Un compagno che combatte al posto loro |
| Bardo e Tessitore d'Anime | 0,57 | Tre cose in fila, poi l'effetto |
| Chierico e Mago | 0,58 | Lanci lunghi da fermi |

Le scelte sono diverse, ma il ritmo delle mani si somiglia. La distanza media fra due classi è 1,16. Guerriero e Negromante, Negromante e Tessitore, Burattinaio e Cartografo, le coppie nominate nella richiesta, non vengono mai scambiate.

**Fra specializzazioni.** Queste coppie sono più vicine di due partite della stessa specializzazione (0,27), quindi nelle mani cambiano poco:

- Guerriero: Bastione e Maestro d'armi.
- Monaco: tutte e tre.
- Chierico: Guaritore ed Esorcista.
- Signore del Branco: Alfa e Muta di caccia.

Una parte delle differenze il giocatore automatico non la vede, per esempio il Bardo Virtuoso che suona fuori tempo di proposito. Sono comunque le prime da rivedere dopo una prova vera.

## Misure

Giocatore automatico che segue i consigli dello schermo.

| Scontro, livello 10 | Vinti | Più veloce | Più lenta |
|---|---|---|---|
| Un nemico comune | 21 su 21 | 17 s | 41 s, Guerriero |
| Tre mestieri insieme | 21 su 21 | 34 s, Stregone | 79 s, Monaco |
| Richiamatore e Guerriero | 21 su 21 | 41 s, Bardo | 78 s, Ladro |
| Custode della Frattura | 21 su 21 | 161 s, Bardo | 288 s, Paladino |

Dopo questa tabella il Bardo è stato rallentato (ora 35, 48, 53 e 191 secondi).


- **Primi livelli.** Ai livelli 1, 2 e 3 un nemico comune dura circa 20 secondi, come nella versione precedente. Era il difetto più serio: con due abilità su otto alcune meccaniche non bastavano a combattere, e il Druido di livello 1 ci metteva 135 secondi. Ora la taratura parte più alta e scende fino al livello 7.
- **Mondo aperto, livello 5.** Chi segue i consigli perde metà della vita di chi preme a caso. Il Mago fa eccezione: a quel livello, contro i gruppi, premere a caso gli costa lo stesso o meno.
- **Incursione.** La vincono tutte e 21 le classi. Guerriero e Onironauta all'inizio la perdevano e lì sono stati rinforzati.

## Prove

- **Prova completa**, 115 lavori: 108 passati. Sei dei sette caduti erano scontri persi o fuori misura: corretti, ripetuti, ora passano. Il settimo (`alba`) misura la velocità e cade quando la macchina è carica: da solo passa.
- **Dopo le ultime correzioni** sono state ripetute solo le 26 prove di combattimento, e poi, per il Bardo e per il Guerriero, quelle che li riguardano. La misura delle differenze è precedente all'ultimo ritocco del Guerriero, che vale solo sotto il livello 7. La prova completa non è stata rifatta da capo.
- `valbruma_misure` chiede meno di 6 ms per fotogramma in un punto affollato: 6,4 ms qui, 6,3 ms con la versione di partenza. Su questa macchina cade con tutte e due.
- `duel_classes`, sul combattimento classico, a volte cade per un secondo di durata. Succede anche con la versione di partenza.

| Prova nuova | Che cosa controlla |
|---|---|
| `tests/hearts.gd` | Ogni meccanica, una per una |
| `tests/identity.gd` con `scripts/identity.py` | Se classi e specializzazioni si distinguono dai soli numeri |

## Problemi rimasti

- **Livelli da 1 a 3.** La meccanica si vede solo in parte, perché molte abilità arrivano dopo. Il Druido a livello 1 ha una pelle sola.
- **Capitoli iniziali più lunghi.** Per alcune classi durano di più, per esempio il Guerriero umano circa 300 secondi contro 174.
- **Mago nel mondo aperto.** Seguire i consigli gli conviene poco contro i gruppi di livello 5.
- **Gruppi con altri giocatori.** Portare lì le meccaniche nuove è un lavoro a parte.
- **Disegno sullo schermo.** Lo strumento della classe usa le immagini pronte di `rounds.gd`, più leggere per il telefono. Il guadagno non è stato misurato su un telefono vero.

## Dove si trova

Una classe è un solo file: `hearts/<classe>.gd`, con testi, tasti, regole, specializzazioni, consigli e strumento sullo schermo. `hearts/heart.gd` è la base comune. La taratura sta in `war_kits.gd`: `TUNE` a livello 10, `YOUNG` ai primi livelli, `FOUNDRY` nell'incursione.

Ramo `claude/project-thread-3yuqy3`, sopra `542838bf69` (0.1.364.1230). Account, Cloudflare, VPS, aggiornamenti automatici e pubblicazione non sono stati toccati.
