extends RefCounted

# More stories for the Affiorate (how one is written: contrada_storie.gd).
const Foe = preload("res://valbruma_foe.gd")
const Beast = preload("res://branco.gd")
const NEWS := [
	["+piatto_due","«Ernesta mette ancora due piatti. Adesso però il secondo lo lava, perché è sporco.»"],
	["+piatto_uno","«Ernesta mette un piatto solo, e una sedia in più. Dice: chi arriva, porti il suo.»"],
	["+isola_diciotto","«Diciotto! Ortensia ne ha contate diciotto. La nuova l’ha chiamata Forse. È segnata a matita.»"],
	["+isola_nuvola","«Ortensia adesso conta anche le nuvole. Siamo un arcipelago di duecentosei, oggi. Domani dipende.»"],
	["+flotta","«La flotta di Pilù ha tre tinozze e un regolamento. Articolo uno: si torna per pranzo.»"],
	["+flotta_terra","«Pilù è ammiraglio di terra. Pattuglia il pontile a passo di marcia. Ha arrestato una gallina.»"],
]
const TALES := {
	"piatto":{"title":"Il secondo piatto","icon":"candelabra","tint":"e0b888","giver":"ernesta",
		"offer":"«Due piatti» dice Ernesta, e li mette. «Uno per te, uno per chi arriva.»\n\nNel secondo non mangia mai nessuno. Lei la sera lo rovescia in mare, perché non si butta.\n\n«Solo che da una settimana torna su vuoto. Il piatto, dico. Lo rovesciavo e basta, il piatto lo tenevo io. Ieri mi è scappato di mano. E stamattina era qui, sul gradino. Lavato.» Te lo mostra. C’è un fiore, dentro. Di quelli che crescono sott’acqua.\n\n«Uno educato» dice. «Ma chi?»",
		"yes":"Scopro chi lava i piatti","steps":[
			{"help":"Chi viene a mangiare di notte lascia impronte bagnate sulla strada di levante. Seguile di giorno, prima che asciughino.","travel":"Segui le impronte bagnate",
				"seek":[[Vector2(-58.,38.),"Osserva","Impronte di piedi nudi, in punta • Non voleva svegliare nessuno"],[Vector2(-44.,32.),"Osserva","Un cucchiaio, sepolto e segnato con una bandierina • Lo riporta la prossima volta"],[Vector2(-14.,24.),"Osserva","Una tavola di legno di relitto, apparecchiata per otto • Sette posti sono impolverati"]],
				"won":"C’è un equipaggio intero, laggiù, che non sa di essere arrivato • E uno solo che ha fame"},
			{"help":"Gli altri sette credono che la nave stia ancora affondando. Quando ti vedono, pensano che sia colpa tua. Calmali come si può.","travel":"Raggiungi la tavola dei naufraghi",
				"at":Vector2(-8.,22.),"from":Vector2(0.,20.),"verb":"«La cena è pronta»","call":"«ALLE POMPE! ALLE POMPE!» • Sono asciutti da cent’anni","pitch":.6,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Chi non sa di essere arrivato",Beast.DROWNED],[Foe.BLADE,Vector2(2.,0),"Chi non sa di essere arrivato",Beast.DROWNED]],[[Foe.HEAD,Vector2(-1.6,0),"Il Nostromo alle Pompe",Beast.FERRYMAN],[Foe.SINGER,Vector2(2.4,0),"Chi conta gli affogati",Beast.WEEPER]]],"again":"«Non si passa finché c’è acqua!» • Guarda in basso. C’è erba","won":"Il Nostromo tocca terra con la mano. La annusa • «Ragazzi» dice. «È prato»"},
			{"help":"Racconta a Ernesta chi viene a cena.","who":"ernesta",
				"say":"«Il mozzo» dice Ernesta. Lo dice senza sorpresa, guardando il fiore. «Quattordici anni. Mi hanno detto: nessun superstite. E io ho pensato: sì, va bene, ma avrà fame.»\n\nMette su l’acqua.\n\n«Mio nipote» aggiunge, come se fosse un ingrediente.\n\nPoi conta sulle dita. «Otto? Tutti e otto?» Guarda la pentola. È una pentola da due.",
				"choices":[{"row":"«Lui viene la notte. Tu resta sveglia»","fx":{"mark":["piatto_due"],"love":9},"end":[80,5,2,true],"then":"Quella notte Ernesta non spegne la lampada. Si siede di fronte al secondo piatto, con le mani in grembo.\n\nPassi bagnati, in punta.\n\n«Mangia» dice lei. «Che si fredda.»\n\nUn cucchiaio che gratta il fondo, a lungo. Poi una voce che non si sentiva da tanto: «Ce n’è ancora?»\n\n«Ce n’è sempre stata» dice Ernesta."},
					{"row":"«Una tavola lunga. Per tutti e otto»","fx":{"mark":["piatto_uno"],"love":8,"fame":1},"end":[80,5,2,false],"then":"Quinto porta le assi, Ulderico le panche. Ernesta chiede una pentola in prestito a ogni famiglia, e ogni famiglia viene a vedere dove va a finire la pentola.\n\nArrivano in fila, col cappello in mano. Il Nostromo assaggia.\n\n«Manca sale» dice.\n\nSilenzio terribile.\n\n«È vero» dice Ernesta. E gli passa la saliera, e poi si volta a tagliare una cipolla. Una cipolla grossa."}]},
		]},
	"diciotto":{"title":"Diciassette, forse diciotto","icon":"compass-rose","tint":"a8d0b8","giver":"ortensia","if":"nozze:100",
		"offer":"«Diciassette» dice Ortensia. Poi ti prende per un braccio. «Diciassette e una che non dico.»\n\nSi guarda alle spalle.\n\n«C’è, la mattina prestissimo. A sud. Poi sbatto le palpebre e no. Se la segno e non c’è, sono una che conta le nuvole. L’ho già fatto una volta, e me lo ricordano ancora.» Le brucia, si vede. «Se non la segno e c’è, allora c’è un’isola al mondo che si è fatta vedere da me, e io ho detto: no, grazie.»",
		"yes":"Vado a vedere se c’è","steps":[
			{"help":"Un’isola che affiora manda segni prima: bolle, uccelli, erba che non c’era. Cerca sulla strada di sud.","travel":"Cerca i segni di un’isola",
				"seek":[[Vector2(-20.,118.),"Osserva","Bolle grosse, a tre a tre • Qualcuno, sotto, si schiarisce la voce"],[Vector2(6.,128.),"Osserva","Un uccello che cova in mezzo all’acqua, seduto sul niente • Molto sicuro di sé"],[Vector2(24.,130.),"Osserva","Un filo d’erba che spunta dal mare • Trema. Non di vento: di timidezza"]],
				"won":"C’è • Ma si vergogna: ogni volta che la guardano, torna sotto"},
			{"help":"Le isole salgono se nessuno le disturba. Quelli del mare la vogliono tirare giù per i piedi. Resta voltato di spalle, e tieni la riva.","travel":"Aspetta l’isola",
				"stand":[Vector2(22.,126.),"Voltati, e fai finta di niente"],"radius":6.,"time":36.,"every":12.,"from":Vector2(12.,134.),
				"waves":[[[Foe.BLADE,Vector2(-2.,0),"Marinaio d’acqua",Beast.DROWNED],[Foe.BLADE,Vector2(2.,0),"Marinaio d’acqua",Beast.DROWNED]],[[Foe.HEAD,Vector2.ZERO,"Chi tira per i piedi",Beast.FERRYMAN],[Foe.PREY,Vector2(2.6,0),"Sula bianca",Beast.STRIGE]],[[Foe.BURIED,Vector2(-1.8,0),"Chi dorme sotto la secca"],[Foe.SINGER,Vector2(2.,0),"Chi canta alle facce",Beast.WEEPER]]],
				"call":"Dietro di te, un rumore di acqua che si scosta, piano • Non guardare","run":"Resta sulla riva, senza voltarti troppo","lost":"L’isola è tornata giù, offesa • Ha lasciato un sasso sulla riva. Un acconto. Riprova","won":"«Permesso» dice qualcosa di molto grande • Ti volti. Un’isola. Piccola, con un albero e il ciuffo"},
			{"help":"Dillo a Ortensia. Ha la matita dietro l’orecchio, e la gomma in mano.","who":"ortensia",
				"say":"«C’è?» chiede Ortensia. Guarda il palo, non te. «No, non dirmelo. Sì, dimmelo. C’è?»\n\nC’è.\n\nLascia andare un fiato che teneva da anni.\n\n«Lo sapevo. Lo sapevo e non l’ho detto a nessuno.» Prende la matita. La punta resta sul legno senza scrivere. «È timida, hai detto. Se la segno, domani vanno tutti a vederla. Coi cesti. Coi bambini.»",
				"choices":[{"row":"«Segnala. A matita»","fx":{"mark":["isola_diciotto"],"love":8,"fame":1},"end":[85,5,2,false],"then":"Diciotto. Leggerissimo, si vede solo se lo sai.\n\n«Come si chiama?» chiede Pilù, che lo ha saputo subito.\n\nOrtensia ci pensa. «Forse» dice.\n\n«Forse come?»\n\n«Forse e basta.»\n\nIl giorno dopo Forse è due spanne più alta. A sud qualcuno giura che ha salutato."},
					{"row":"«Conta anche le nuvole. Così si nasconde»","fx":{"mark":["isola_nuvola"],"love":8},"end":[85,5,2,true],"then":"«Diciassette» grida Ortensia la mattina dopo, a tutta Riparo. «E quarantuno nuvole, e una nave che forse è un cane, e quella laggiù.»\n\n«Quella laggiù cos’è?» chiede Ulderico.\n\n«Una nuvola» dice Ortensia. Tranquilla. Bugiarda per la prima volta in vita sua. «Bassa.»\n\nA sud, la nuvola bassa arrossisce fino all’albero."}]},
		]},
	"ammiraglio":{"title":"Parola d’ordine: acciuga","icon":"shield","tint":"90b8e0","giver":"pilu","if":"calm",
		"offer":"Pilù è sull’attenti in una tinozza. All’asciutto.\n\n«Soldato! Il Faro Falso è caduto, ma il nemico no! Alle secche ci sono ancora gli Uncini, e hanno preso la mia flotta.»\n\n«Quale flotta?»\n\n«Tre tinozze.» Abbassa la voce, e di colpo ha sette anni. «Una è quella dove la nonna mi faceva il bagno. Le ho messe in acqua io. Volevo andare a dirgli che avevano perso, così la smettevano.» Si asciuga il naso con la manica da ammiraglio. «Non dirlo a Ernesta. Che sono andato da solo.»",
		"yes":"Agli ordini, ammiraglio","steps":[
			{"help":"Gli Uncini rimasti nascondono il bottino sulla strada di levante, verso il faro spento. Cerca le tinozze.","travel":"Cerca la flotta di Pilù",
				"seek":[[Vector2(34.,14.),"Osserva","Una tinozza capovolta, con una bandiera disegnata: un’acciuga su campo blu"],[Vector2(52.,-4.),"Osserva","Un ordine del giorno, a pastello: «Si vince. Poi si mangia»"],[Vector2(70.,-18.),"Osserva","La seconda tinozza, piena di sabbia • Ci hanno piantato un cartello: BAMBINI FUORI"]],
				"won":"Della terza, quella della nonna, si vede il manico • Ci è seduto dentro un uomo grosso, e ci sta scomodo"},
			{"help":"L’Uncino nella tinozza non si alza: dice che ormai è sua. Convincilo.","travel":"Affronta gli ultimi Uncini",
				"at":Vector2(76.,-26.),"from":Vector2(84.,-32.),"verb":"«Parola d’ordine!»","call":"«…Tonno?» • Sbagliato","pitch":.9,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Ultimo degli Uncini",Beast.TOLL],[Foe.BLADE,Vector2(2.,0),"Ultimo degli Uncini",Beast.TOLL]],[[Foe.HEAD,Vector2(-1.6,0),"Il Grosso nella Tinozza",Beast.CHIEF],[Foe.PREY,Vector2(2.4,0),"Sula bianca",Beast.STRIGE]]],"again":"«Merluzzo? Sogliola? Orata?» • Le prova tutte","won":"«ACCIUGA!» grida il Grosso, dalla pozzanghera. «Era acciuga! Me l’aveva detto, il piccolo!»"},
			{"help":"La marea sale e si porta via la tinozza della nonna. Corri lungo la strada e tagliale la rotta prima che prenda il largo. A piedi.","travel":"Rincorri la tinozza",
				"race":[Vector2(72.,-20.),"Rincorri la tinozza"],"gates":[Vector2(62.,-13.),Vector2(52.,-4.),Vector2(42.,8.),Vector2(34.,16.)],"time":20.,"tint":"a0c8f0",
				"call":"La tinozza gira su sé stessa e prende la corrente • Ha il mare in poppa","run":"Corri più forte della tinozza","lost":"La tinozza ha virato di bordo • Una manovra perfetta. Riprova","won":"L’hai presa per il manico • Dentro c’è una paperella di legno. In uniforme"},
			{"help":"Pilù ti aspetta sull’attenti. Ha il labbro che trema, ma il saluto è impeccabile.","who":"pilu",
				"say":"«La flotta è rientrata» gli dici.\n\nPilù passa in rassegna le tre tinozze. Tocca quella della nonna, sul bordo consumato.\n\n«Gli Uncini erano grossi» dice. «Io ho remato indietro. Un ammiraglio non rema indietro.»\n\nErnesta è dietro l’angolo della cucina con un mestolo. Ha sentito tutto. Ti fa segno: vai avanti, parla tu.",
				"choices":[{"row":"«Un ammiraglio torna. È la parte difficile»","fx":{"mark":["flotta"],"love":9},"end":[100,6,2,true],"then":"Pilù ci pensa a lungo. Poi prende il pastello.\n\n«Articolo uno» scrive. «Si torna.»\n\n«Per pranzo» dice Ernesta, da dietro l’angolo.\n\n«Per pranzo» scrive Pilù.\n\nArticolo due: nessuno va da solo. Articolo tre: la parola d’ordine cambia ogni giorno. Oggi è «nonna». Gliela dice lei, da sola, e lui la lascia passare."},
					{"row":"«Ti nomino ammiraglio di terra, per ora»","fx":{"mark":["flotta_terra"],"love":7},"end":[100,5,2,false],"then":"«Di terra?» Pilù è sospettoso.\n\n«È un grado superiore. Difendi il paese intero.»\n\nLui guarda Riparo: la cucina, il pontile, le galline, tutta quella gente che non ha nessuno che la difenda. Si aggiusta la manica.\n\n«Accetto» dice. «Però il giovedì ho libera uscita in tinozza.»\n\nErnesta fa sì con il mestolo. «Legata» dice. «Con la corda.»"}]},
		]},
}
