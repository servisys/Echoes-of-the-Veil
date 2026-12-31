extends RefCounted

# More stories for the Secca (how one is written: contrada_storie.gd).
const Foe = preload("res://valbruma_foe.gd")
const Beast = preload("res://branco.gd")
const NEWS := [
	["+pioggia","«Cino si è bagnato! Una goccia, sul naso. Non se l’è asciugata. La fa vedere a chi la chiede con garbo.»"],
	["+pioggia_secchi","«La fila di Cino: ognuno versa un bicchiere dal piolo più alto, e chi sta sotto ha la sua pioggia. Si fa a turno, il martedì.»"],
	["+olindo_culla","«Olindo dorme su un’amaca che dondola da sola. Prisca le dà una spinta quando passa. Dice che è per la sicurezza.»"],
	["+olindo_terra","«Olindo ha fatto dieci passi senza tenersi al palo! Poi ha abbracciato il palo. Ma da amico.»"],
]
const TALES := {
	"pioggia":{"title":"Aaah","icon":"water","tint":"a0c8e8","giver":"cino",
		"offer":"«Aaah» fa Cino, a bocca aperta. Poi la chiude. «Niente.»\n\nTi fa posto accanto alla pozza.\n\n«Un signore con l’ombrello ha la pioggia sua. Gliel’ho chiesta. Ha detto che è affezionata a lui.» Ci pensa. «Zosimo dice che la pioggia viene da su. Prisca dice che viene quando non hai la scala. Io so che viene per chi la aspetta. Però io la aspetto da sette anni, e ne ho sette.»\n\nGuarda il cielo bianco.\n\n«Forse non sa dove abito.»",
		"yes":"Le mandiamo l’indirizzo","steps":[
			{"help":"Qualche goccia cade ancora, qui e là, sul sale. Cerca dove lascia il segno: da lì si capisce da che parte viene.","travel":"Cerca i segni delle gocce",
				"seek":[[Vector2(20.,26.),"Osserva","Un buchino tondo nel sale, e dentro un fiore grande come un’unghia"],[Vector2(6.,34.),"Osserva","Tre buchini in fila • Una goccia che è rimbalzata. Doveva essere allegra"],[Vector2(-12.,29.),"Osserva","Un buchino con intorno delle orme • Qualcuno le raccoglie prima di te, con una penna"]],
				"won":"Le gocce arrivano da ponente • E qualcuno le sta assicurando una per una"},
			{"help":"Una nuvola piccola è ferma sulla strada: ha paura di chi la aspetta con i moduli. Accompagnala da Cino camminandole sotto. Ti bagnerai.","travel":"Raggiungi la nuvola",
				"follow":[Vector2(-8.,30.),"«Vieni, ti faccio strada»"],"path":[Vector2(0.,32.),Vector2(10.,32.),Vector2(20.,27.),Vector2(30.,22.),Vector2(40.,18.)],
				"ambush":{1:[[Foe.BLADE,Vector2(-2.,0),"Agente delle precipitazioni",Beast.TOLL],[Foe.BLADE,Vector2(2.,0),"Agente delle precipitazioni",Beast.TOLL]],2:[[Foe.HEAD,Vector2.ZERO,"Il Perito Meteorologo",Beast.CHIEF],[Foe.PREY,Vector2(2.6,0),"Cormorano senza lavoro",Beast.STRIGE]]},
				"words":{0:"La nuvola ti fa cadere una goccia sul collo, per prova • Fredda. Le dispiace",3:"Si vede Sottovento • La nuvola si pettina"},
				"tint":"b8d8f0","call":"Una nuvola grande come un tavolo ti si mette sopra la testa","run":"Cammina sotto la nuvola","lost":"La nuvola è tornata indietro • È timida. Riprova","won":"La nuvola è ferma sopra il paese, bassa, e si tiene tutto dentro • Emozione"},
			{"help":"Cino è sotto la nuvola con la bocca chiusa. Ha smesso di fare aaah.","who":"cino",
				"say":"«È lei?» dice Cino.\n\nLa nuvola trema.\n\n«È piccola» dice. «Se piove tutta per me, poi non c’è più.» Si volta a guardare: Dalia e Arturo alle finestre, Fedora col timbro alzato, Olindo abbracciato al palo. Tutti col naso in su. Nove anni che nessuno si bagna.\n\n«Come si fa, con una pioggia piccola?» ti chiede.",
				"choices":[{"row":"«Una goccia. E poi la lasci andare a crescere»","fx":{"mark":["pioggia"],"love":9},"end":[80,5,2,true],"then":"Cino chiude gli occhi e alza la faccia.\n\nPlic.\n\nSul naso.\n\nNessuno respira. Lui resta fermo, con la goccia che gli scende piano fino al labbro. «Sa di niente» dice, meravigliato. «È buonissima.»\n\nLa nuvola se ne va verso levante. È già un po’ più grande. «Sa dove abito» dice Cino."},
					{"row":"«Riempi un secchio. E poi si fa a turno»","fx":{"mark":["pioggia_secchi"],"love":8,"fame":1},"end":[80,5,2,false],"then":"Callisto porta gli ombrelli, aperti e capovolti. Raccolgono tutto: undici bicchieri e mezzo.\n\nPrisca apre la scala. Cino ci si mette sotto. Dalia, dall’ultimo piolo, versa piano.\n\n«PIOVE!» grida Cino.\n\n«Tocca a me» dice Fedora, composta, e si toglie gli occhiali."}]},
		]},
	"mal_di_terra":{"title":"Mal di terra","icon":"link-variant","tint":"c8c0a0","giver":"olindo","if":"calm",
		"offer":"Olindo ha una guancia contro il palo.\n\n«Trentadue anni in mare. Mai stato male. Un giorno la nave si posa, metto un piede giù, e sotto non c’è NIENTE che si muove.» Chiude gli occhi. «Tutti dicono: ti abitui. Io la sera la sento, la terra. Sta ferma apposta.»\n\nDeglutisce.\n\n«Da quando la Mutua ha chiuso, poi, è peggio. Loro facevano suonare le sirene, e un po’ il cuore ondeggiava. Adesso niente. Ma stanotte, a sud, giuro… la strada ha dondolato.»",
		"yes":"Cerco dove dondola","steps":[
			{"help":"Lungo la strada di sud c’è un punto dove il sale non sta fermo. Chiedi al filo a piombo di Olindo: guardalo in tre posti.","travel":"Prova il filo a piombo a sud",
				"seek":[[Vector2(10.8,37.),"Guarda il filo","Fermo • Il filo quasi si annoia"],[Vector2(6.,48.),"Guarda il filo","Oscilla • Destra, sinistra, con una pausa in mezzo, come un respiro"],[Vector2(-9.2,51.6),"Guarda il filo","Dondola forte • E senti anche tu le ginocchia che si piegano da sole. Hanno ragione loro"]],
				"won":"Sotto il sale è rimasta un’onda • Una sola, intera, che va avanti e indietro senza sapere dove sbarcare"},
			{"help":"Tre piombi la tengono bloccata sotto la crosta. Vanno staccati come si salpa: prima la poppa, poi il fianco, per ultima la prua. La prua guarda a levante, la poppa a ponente.","hint":"Da ponente a levante, col fianco in mezzo.","travel":"Raggiungi i piombi",
				"puzzle":[[Vector2(3.,51.),"Stacca il piombo di prua","Il sale si inarca, impaziente"],[Vector2(-3.,49.),"Stacca il piombo di fianco","Un brivido lungo, di pancia"],[Vector2(-9.,48.),"Stacca il piombo di poppa","Sotto i piedi qualcosa prende la rincorsa"]],
				"order":[2,1,0],"sound":"latch","lost":"L’onda si è messa di traverso • Riagganciala e ricomincia","won":"La crosta di sale sale di una spanna, e scende • L’onda è libera"},
			{"help":"Quelli che sono scesi troppo presto l’hanno sentita: la vogliono cavalcare fino a casa, e casa non c’è più. Fermali.","travel":"Difendi l’onda",
				"at":Vector2(0.,50.),"from":Vector2(8.,53.),"verb":"«Questa non porta da nessuna parte»","call":"«A BORDO! A BORDO!»","pitch":.6,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Chi è sceso troppo presto",Beast.DROWNED],[Foe.BLADE,Vector2(2.,0),"Chi è sceso troppo presto",Beast.DROWNED]],[[Foe.HEAD,Vector2(-1.6,0),"Il Timoniere a Terra",Beast.FERRYMAN],[Foe.BURIED,Vector2(2.2,0),"Riflesso senza padrone"]]],"again":"L’onda ti fa perdere l’equilibrio • Anche a loro","won":"Si siedono sul sale che dondola, su e giù • Dopo un poco, dormono"},
			{"help":"Olindo è al suo palo, a Sottovento. L’onda ti ha seguito fin lì, sottopelle, come un gatto.","who":"olindo",
				"say":"Olindo stacca la guancia dal palo. Piega un ginocchio. L’altro.\n\n«Oh» dice. Il colore gli torna in faccia dal basso. «Eccola. Destra… pausa… sinistra. È un’onda di libeccio. Signora onda.»\n\nLei gli passa sotto i piedi. Lui la asseconda senza pensarci, e per la prima volta in nove anni sta in piedi come un uomo.\n\n«La tengo?» chiede. «O imparo?»",
				"choices":[{"row":"«Tienila. Sotto l’amaca»","fx":{"mark":["olindo_culla"],"love":8},"end":[90,6,2,true],"then":"L’onda si accuccia fra due pali. Olindo ci appende sopra l’amaca, si sdraia, e il mondo riprende a fare quello che deve.\n\nDorme quattordici ore. Prisca gli passa accanto in punta di piedi.\n\n«Russa col mare» riferisce. «Avanti e indietro.»"},
					{"row":"«Impara. Lei ti tiene la mano»","fx":{"mark":["olindo_terra"],"love":8},"end":[90,5,2,false],"then":"Un passo. L’onda lo accompagna. Un altro, e lei fa un po’ meno. Un altro, un po’ meno ancora.\n\nAl decimo la terra è ferma del tutto, e Olindo non se n’è accorto.\n\nPoi se ne accorge. Guarda giù. «Sta ferma» dice. Aspetta di stare male. Aspetta ancora. «Be’» dice alla terra, un po’ rigido. «Piacere.»"}]},
		]},
}
