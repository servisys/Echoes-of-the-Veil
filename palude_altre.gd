extends RefCounted

# More stories for the Bassa dei Lumi (how one is written: contrada_storie.gd).
const Foe = preload("res://valbruma_foe.gd")
const Beast = preload("res://branco.gd")
const NEWS := [
	["+nodo_sciolto","«Oreste si è tolto un nodo dal dito. Ha il segno. Dice che respira meglio, dal dito.»"],
	["+nodo_tenuto","«Al dito di Oreste c’è un nodo d’oro. Beh, giallo. Lo tocca e sorride.»"],
	["+vela_mare","«È passata una barca con una vela di fazzoletti. Nessuno a bordo. Però salutava.»"],
	["+vela_letto","«Delio ha una coperta fatta di spaghi. Sotto, dice, si sogna in ordine.»"],
	["+tina_ballo","«Alla distilleria vecchia si balla. Gli ex garzoni non ricordano i passi. È il bello: li inventano.»"],
	["+tina_elenco","«Placido ha riempito un muro di nomi. Chi si ritrova ci fa una croce accanto e gli offre da bere. Acqua.»"],
]
const TALES := {
	"nodo":{"title":"Il nodo che stringe","icon":"ring","tint":"c0a878","giver":"oreste",
		"offer":"Oreste ti mostra le mani. Dieci dita, nove nodi di spago.\n\n«Questo è il turno. Questo è di chiudere la porta. Questo è mia sorella: vuol dire che ne ho una.» Arriva al mignolo sinistro. Lo spago è vecchio, nero, affondato nella pelle. «Questo stringe. Non so che cos’è. Non so chi l’ha fatto. Ogni tanto tira.»\n\nTira proprio adesso. Il dito si piega da solo, verso l’acqua.\n\n«Delio dice: taglialo. Ma se uno mi ha legato qualcosa al dito così forte, voleva proprio che me lo ricordassi.»",
		"yes":"Vediamo dove porta","steps":[
			{"help":"Il nodo tira verso ponente, lungo la strada del pontile. Tieni il filo invisibile teso e guarda dove si impiglia.","travel":"Segui da che parte tira il nodo",
				"seek":[[Vector2(-116.,88.),"Osserva","Un palo con lo stesso spago, lo stesso nodo • Qui il filo ha girato e ha preso la rincorsa"],[Vector2(-126.,90.),"Osserva","Una barchetta per bambini, legata al nulla • La cima finisce per aria"],[Vector2(-134.,96.),"Osserva","Nel fango due sedili di canne, piccoli • Su uno c’è inciso «Oreste». L’altro nome lo ha bevuto l’acqua"]],
				"won":"Qualcuno, dall’altra parte del filo, sta ancora tirando • Tre colpetti, una pausa. È un segnale da bambini"},
			{"help":"Il filo entra nell’acqua nera. Chi lo tiene dall’altra parte non è libero di lasciarlo. Tira anche tu, e fai venire a galla chi lo trattiene.","travel":"Raggiungi il punto dove il filo si immerge",
				"at":Vector2(-130.,92.),"from":Vector2(-138.,92.),"verb":"Tira tre volte","call":"Tre colpetti di risposta • E poi, sotto, un sacco di mani","pitch":.5,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Annegato di guardia",Beast.DROWNED],[Foe.BLADE,Vector2(2.,0),"Annegato di guardia",Beast.DROWNED]],[[Foe.HEAD,Vector2(-1.6,0),"Chi raccoglie i capi persi",Beast.FERRYMAN],[Foe.BURIED,Vector2(2.2,0),"Chi dorme sotto le assi"]]],"again":"Il filo si tende, ma non si spezza • È spago di Delio. Roba seria","won":"Una luce piccola viene a galla, all’altro capo • «Sei tu, Ore?» chiede. Ha otto anni"},
			{"help":"Dillo a Oreste. Con calma. Ha le mani già tese in avanti.","who":"oreste",
				"say":"«Ore» ripete Oreste. «Mi chiamava Ore. Perché Oreste era lungo.»\n\nGli torna tutto insieme, e si deve appoggiare alla porta.\n\n«Nino. Pescavamo. Lui aveva paura che mi perdessi nella nebbia, IO, e mi ha legato: così se ti perdi, tiro.» Il mignolo si piega. Tre colpetti. «Si è perso lui. E ha tirato per quarant’anni. E io andavo da Delio a chiedere se si poteva allentare.»",
				"choices":[{"row":"«Digli che ti ha trovato, e sciogli»","fx":{"mark":["nodo_sciolto"],"love":9},"end":[100,5,2,true],"then":"Oreste si inginocchia sulle assi, infila la mano nell’acqua e tira. Tre colpetti.\n\n«Trovato» dice. «Bravo, Nino. Mi hai trovato. Tana.»\n\nLo spago si scioglie da solo, come se avesse avuto solo voglia di sentirselo dire. La luce sale, gli gira una volta intorno alla testa, e va."},
					{"row":"«Tienilo. Adesso sai chi c’è»","fx":{"mark":["nodo_tenuto"],"love":8},"end":[100,5,2,false],"then":"Delio porta uno spago nuovo, giallo. Lo fa pagare, ma poco.\n\nOreste rifà il nodo da sé: largo, comodo. Dall’altra parte, sotto la nebbia, qualcuno fa lo stesso.\n\nLa sera, al cambio del turno, tira tre volte. Buonanotte. Aspetta. Tre colpetti. Buonanotte, Ore."}]},
		]},
	"vela":{"title":"La vela di fazzoletti","icon":"waves","tint":"d0d8e8","giver":"mimi","if":"lettere:100",
		"offer":"Mimì ha un quaderno, e nel quaderno c’è un elenco.\n\n«Fazzoletti. Ventitré. Li hanno lasciati tutti sul pontile, quelli che salutavano. Uno sventola, poi si dimentica chi salutava, e lo lascia lì.» Li conta con la matita. «Io me li ricordo tutti. Questo è della signora che aspettava Tullio. Questo è di uno che piangeva ma diceva di no.»\n\nTi guarda coi suoi occhi che non perdono niente.\n\n«Stanotte sono spariti. Tutti e ventitré. E sull’acqua c’era una barca con la vela nuova.»",
		"yes":"Cerchiamo la vela","steps":[
			{"help":"Qualcuno ha cucito i fazzoletti e ha lasciato cadere fili sulla strada di levante. Seguili.","travel":"Segui i fili bianchi",
				"seek":[[Vector2(-50.,64.),"Raccogli","Un filo bianco, e un ago infilato in una canna • Cuciva camminando"],[Vector2(-38.,58.),"Osserva","Un fazzoletto scartato, con un buco • Aveva pianto troppo: non teneva più il vento"],[Vector2(-10.,52.),"Osserva","Una darsena di fortuna, quattro assi • In terra, ventidue iniziali disegnate col gesso, in ordine di partenza"]],
				"won":"Non è un ladro • Sta preparando un viaggio, e gli manca un fazzoletto"},
			{"help":"La barca è già in acqua e scivola lungo la strada, da sola, lentissima. Raggiungila correndo da una lanterna all’altra prima che entri nella nebbia grossa. A piedi.","travel":"Rincorri la barca",
				"race":[Vector2(-8.,49.),"Rincorri la barca"],"gates":[Vector2(2.,48.),Vector2(12.,50.),Vector2(22.,51.),Vector2(32.,50.)],"time":17.,"tint":"e8f0ff",
				"call":"La vela si gonfia di un vento che non c’è • Corri!","run":"Corri accanto alla barca","lost":"La nebbia si è chiusa • La barca torna a farsi vedere alla darsena. Aspettava te","won":"La barca si ferma. Al timone c’è un uomo di nebbia, con l’ago fra i denti"},
			{"help":"Dalla nebbia escono quelli che nessuno ha mai salutato, e la vela la vogliono fare a pezzi. Tieni la riva.","travel":"Difendi la vela",
				"at":Vector2(34.,53.),"from":Vector2(40.,56.),"verb":"«Lasciate stare la vela»","call":"«A NOI NIENTE. A NOI NEANCHE UN FAZZOLETTO»","pitch":.5,
				"fight":[[[Foe.SINGER,Vector2(-2.,0),"Prefica dei canali",Beast.WEEPER],[Foe.BLADE,Vector2(2.,0),"Chi partì di nascosto",Beast.DROWNED]],[[Foe.HEAD,Vector2.ZERO,"Il Mai Salutato",Beast.FERRYMAN],[Foe.PREY,Vector2(2.6,0),"Strige dei lumi",Beast.STRIGE]]],"again":"«Ciao» dice il primo, quando cade. Lo dice a sé stesso","won":"Li saluti con la mano, uno per uno • È quello che volevano. Se ne vanno piano, voltandosi"},
			{"help":"Mimì ti aspetta al pontile con il quaderno. L’uomo di nebbia ti ha affidato una domanda per lei.","who":"mimi",
				"say":"«È Tullio» dice Mimì, prima ancora che tu apra bocca. «Quello che la signora aspettava. Barba, cappello, un dente d’oro. L’ho scritto.»\n\nTullio chiede che cosa fare della vela. È cucita bene. Tiene tutti gli addii di Fondolume.\n\nMimì mordicchia la matita. Per una volta non cerca la risposta nel quaderno.\n\n«Se la mandi via, poi li ho solo io» dice. «Tutti e ventitré.»",
				"choices":[{"row":"«Lasciali partire. Li hai scritti»","fx":{"mark":["vela_mare"],"love":8},"end":[100,5,2,true],"then":"La barca va. Dal pontile adesso qualcuno saluta, e poi un altro, senza sapere chi. Sventolano le mani, i cappelli, un mestolo.\n\nMimì tira fuori dalla tasca il ventitreesimo fazzoletto. Era suo. Lo tiene alto finché le fa male il braccio.\n\n«L’ho scritto» dice. «Ma non è la stessa cosa.» Poi: «Va bene lo stesso.»"},
					{"row":"«Fatene una coperta, per il paese»","fx":{"mark":["vela_letto"],"love":7,"fame":1},"end":[100,5,2,false],"then":"Delio ci mette lo spago buono. Ogni famiglia riconosce un angolo, senza sapere perché, e ci passa sopra la mano.\n\nGira di casa in casa, una notte a testa. Chi ci dorme sotto sogna una partenza, e la mattina sa il nome di chi partiva.\n\nMimì, con la matita, prende nota. Adesso non è più l’unica."}]},
		]},
	"tini":{"title":"Il fondo dei tini","icon":"bottle-tonic-plus","tint":"b0a0d0","giver":"settimia","if":"calm",
		"offer":"Settimia ha apparecchiato e nessuno mangia. Guardano tutti il pentolone nuovo, quello di rame.\n\n«L’ho preso alla distilleria. Era buono, un peccato lasciarlo lì. L’ho lavato tre volte.» Alza il coperchio. La zuppa dice, piano: «Avevo un cane.»\n\nLo richiude.\n\n«Ieri ha detto: ti voglio bene. A chi, non si sa. Oreste è scoppiato a piangere, e non sa perché.» Si pulisce le mani. «In fondo ai tini c’è rimasto attaccato qualcosa. Quello che bolliva là dentro erano ricordi. E io ci ho fatto la minestra.»",
		"yes":"Raschio i tini","steps":[
			{"help":"Placido imbottigliava alla distilleria. Forse sa come si stacca un ricordo dal rame.","who":"placido",
				"say":"«Si chiama fondo» dice Placido. «Il pezzo che non evaporava. Donna Perla lo faceva grattare e buttare.»\n\nCi pensa, e pensare gli costa ancora.\n\n«Non era la roba brutta. Quella andava via subito. Era la roba che uno voleva tenere, anche se aveva pagato per scordarla. Si attaccava.» Ti guarda. «Il mio nome era lì. L’ha grattato la bambina, con un cucchiaio. Tre tini. Il più grande per primo, sennò si offendono, poi quello di mezzo, poi il piccolo.»",
				"yes":"Prendo un cucchiaio"},
			{"help":"Ci sono tre tini rovesciati alla vecchia distilleria. Placido dice: prima il più grande, poi il mezzano, poi il piccolo.","hint":"Grande, mezzano, piccolo.","travel":"Raggiungi i tini alla vecchia distilleria",
				"puzzle":[[Vector2(50.,-14.),"Gratta il tino mezzano","«La finestra della cucina, la domenica»"],[Vector2(56.,-12.),"Gratta il tino piccolo","«Come si fischia»"],[Vector2(62.,-11.),"Gratta il tino grande","«Mia madre che mi sistema il colletto» • Ti tocchi il colletto"]],
				"order":[2,0,1],"sound":"cloth","lost":"Il rame suona vuoto, offeso • Ricomincia","won":"Una nebbiolina d’oro sale dai tini e resta lì, in attesa • Come gente alla fermata"},
			{"help":"C’è chi ha pagato per dimenticare, e non vuole che torni niente a nessuno. Resta vicino ai tini finché la nebbia d’oro non si è raccolta.","travel":"Difendi la nebbia d’oro",
				"stand":[Vector2(56.,-14.),"Raccogli la nebbia"],"radius":6.,"time":38.,"every":12.,"from":Vector2(48.,-20.),
				"waves":[[[Foe.BLADE,Vector2(-2.,0),"Garzone senza nome",Beast.TOLL],[Foe.BLADE,Vector2(2.,0),"Garzone senza nome",Beast.TOLL]],[[Foe.HEAD,Vector2.ZERO,"Cliente affezionato",Beast.CHIEF],[Foe.SINGER,Vector2(2.6,0),"Chi assaggia",Beast.WEEPER]],[[Foe.PREY,Vector2(-2.,0),"Lupo d’acqua",Beast.WOLF],[Foe.PREY,Vector2(2.,0),"Lupo d’acqua",Beast.WOLF]]],
				"call":"La nebbia ti sale sulle maniche • Profuma di cose di altri","run":"Resta vicino ai tini","lost":"La nebbia è rientrata nel rame, spaventata • Riprova","won":"La nebbia si è raccolta nel cucchiaio, tutta • Pesa come un cucchiaio pieno"},
			{"help":"Settimia ha tolto il pentolone dal fuoco. Ci sono ventiquattro sedie, tutte occupate.","who":"settimia",
				"say":"Posi il cucchiaio in mezzo alla tavola. Brilla.\n\n«E adesso di chi sono?» chiede Settimia. «Non c’è scritto sopra.»\n\nUno alla volta si sporgono a guardare. «La finestra della cucina» mormora Berenice. «Come si fischia» dice Oreste, e prova, e gli esce uno sputacchio. «Quello del colletto» dice Tancredi, e si toglie i guanti.\n\nSettimia ti guarda. Ha fatto mangiare tutti per una vita. Non sa come si serve questa roba qui.",
				"choices":[{"row":"«Nella zuppa. Un po’ per ciascuno»","fx":{"mark":["tina_ballo"],"love":9},"end":[110,5,2,true],"then":"Ventiquattro scodelle.\n\nMangiano in silenzio. Poi Oreste fischia. Fischia bene. Lidia, che non beve mai, ha chiesto il bis.\n\n«Ma questa è la MIA nonna» dice uno. «No, è la mia» dice un altro. Si guardano. «Va be’» dicono. «Era una brava donna.» E qualcuno, col cucchiaio, comincia a battere il tempo."},
					{"row":"«Scriveteli. Chi si riconosce, viene»","fx":{"mark":["tina_elenco"],"love":8,"fame":1},"end":[110,5,2,false],"then":"Placido va al muro della distilleria con un carbone. Non sa scrivere bene, ma non ha fretta.\n\n«Uno che sapeva fischiare. Una con la finestra a levante. Uno a cui sistemavano il colletto.»\n\nLa mattina dopo, accanto alla terza riga, c’è una croce. Sotto, un paio di guanti neri, piegati bene."}]},
		]},
}
