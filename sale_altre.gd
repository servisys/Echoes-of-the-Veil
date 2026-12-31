extends RefCounted

# More stories for the salt lands (how one is written: contrada_storie.gd).
const Foe = preload("res://valbruma_foe.gd")
const Beast = preload("res://branco.gd")
const NEWS := [
	["+conto_finito","«Saverio è arrivato a zero. Ha aspettato un momento. Poi è andato a farsi un bagno in una bacinella.»"],
	["+conto_ripreso","«Saverio adesso conta in su. Dice che si vede tutto un altro panorama.»"],
	["+occhio_visto","«Rocca si è voltata. Ti giuro. Si è voltata, ha guardato, e si è rigirata. Era ancora Rocca.»"],
	["+occhio_chiuso","«L’occhio di vetro di Rocca sta appeso alla porta ovest, rivolto indietro. Così lei guarda avanti e basta.»"],
	["+zuppa_dolce","«Marta ha fatto una zuppa dolce. Con le mele. Non sapevamo se piangere o chiedere il bis. Tutti e due.»"],
	["+zuppa_salata","«Marta ha rimesso il sale nella zuppa. Un pizzico, onesto. Dice: a chi se n’è andato piaceva così.»"],
]
const TALES := {
	"zero":{"title":"Quando Saverio arriva a zero","icon":"timer-sand","tint":"c8d0d8","giver":"rocca",
		"offer":"Rocca parla guardando avanti. Sempre avanti.\n\n«Saverio conta all’indietro da mille. Lo sai. Tutti pensano che sia matto. Io che monto con lui da sei anni so una cosa in più: non è mai arrivato a zero. A dieci si ferma, suda, e ricomincia da mille.»\n\nIl suo unico occhio non si muove dall’orizzonte.\n\n«Stanotte non si è fermato. È arrivato a tre. E là fuori, sul sale, qualcosa di grosso si è alzato in piedi.» Una pausa. «L’ho tirato giù con uno schiaffo. Ma vorrei sapere chi c’è, dopo il tre.»",
		"yes":"Vado a vedere","steps":[
			{"help":"Qualcosa si è alzato a levante del Borgo di sale. Cerca dove dorme.","travel":"Cerca chi si è alzato sul sale",
				"seek":[[Vector2(-214.,160.),"Osserva","Mille tacche nel sale, in fila • Le ultime tre sono fresche"],[Vector2(-202.,168.),"Osserva","Un’impronta lunga quanto te • Il tallone non è ancora secco"],[Vector2(-190.,160.),"Leggi","Graffiato sul sale: «MILLE PASSI DI VANTAGGIO. POI VENGO. È LA REGOLA»"]],
				"won":"Saverio non conta per noia • Qualcuno, una volta, gli ha dato mille passi di vantaggio"},
			{"help":"È un gioco vecchio, e la regola vale per tutti: chi conta fino a zero deve affrontarlo. Contagli tu gli ultimi tre.","travel":"Raggiungi l’impronta",
				"at":Vector2(-196.,163.),"from":Vector2(-188.,165.),"verb":"«Tre, due, uno»","call":"Zero • Il sale si alza in piedi, e ha aspettato tantissimo","pitch":.35,
				"fight":[[[Foe.PREY,Vector2(-2.,0),"Cane di sale",Beast.SALT],[Foe.PREY,Vector2(2.,0),"Cane di sale",Beast.SALT]],[[Foe.HEAD,Vector2.ZERO,"Chi dava il vantaggio",Beast.SALT,1]]],"again":"«I cani avevano solo cento passi»","won":"Si siede sul sale, pesante • «Finalmente» dice. «Pensavo che si fosse dimenticato di me»"},
			{"help":"Saverio è alla porta est. È arrivato a undici, e ti ha visto.","who":"saverio",
				"say":"«Undici» dice Saverio. E si ferma, perché hai le mani bianche di sale fino ai gomiti.\n\n«Avevo sei anni» racconta, tutto d’un fiato. «Mio fratello grande contava, e io mi nascondevo. Poi quel giorno il mare si è ritirato, tutti si sono messi a correre, e lui ha detto: corri, ti do mille di vantaggio. Per farmi ridere. Io sono corso. Lui contava. A tre si è voltato a vedere l’onda.»\n\nGuarda il sale.\n\n«Se arrivo a zero, vuol dire che ha finito di contare.»",
				"choices":[{"row":"«Ha finito. Ti ha trovato»","fx":{"mark":["conto_finito"],"love":8},"end":[60,5,2,false],"then":"Saverio respira.\n\n«Dieci» dice. «Nove.»\n\nRocca, senza voltarsi, allunga una mano e gli prende la manica.\n\n«Tre. Due. Uno.»\n\nNon succede niente. Il vento, da levante, porta una risata di ragazzo grande, uno che ha appena vinto apposta per perdere.\n\n«Zero» dice Saverio. «Tana.»"},
					{"row":"«Allora adesso conti tu, e in su»","fx":{"mark":["conto_ripreso"],"love":7,"fame":1},"end":[60,4,2,true],"then":"Saverio ci pensa. In effetti quando ti trovano poi tocca a te.\n\nAppoggia la fronte al muro. «Uno» dice. La voce gli esce più giovane. «Due. Tre.»\n\n«Fino a quanto?» chiede Rocca.\n\n«Boh» dice Saverio, contento. «Non ci sono mai stato.»"}]},
		]},
	"occhio":{"title":"L’occhio che guarda indietro","icon":"eye","tint":"a8c0d0","giver":"zeno","if":"voci:100",
		"offer":"Zeno mette sulla bilancia un occhio di vetro. Azzurro.\n\n«Pesa come un occhio. Io compro a peso, e questo torna. Me l’hanno venduto stamattina.» Lo gira. L’occhio si rigira. «È quello di Rocca. L’altro. Lo ha perso il giorno del mare.»\n\nCi mette sopra una tazza.\n\n«Il guaio è che vede. Lo tieni in mano e vedi quello che ha visto per ultimo. È rimasto voltato, capisci? Rocca non si volta mai perché una metà di lei sta ancora guardando.»",
		"yes":"Fammi vedere","steps":[
			{"help":"Lo hanno trovato a ponente, dove Rocca correva quel giorno. Tieni l’occhio in mano e ripercorri la sua strada.","travel":"Ripercorri la corsa di Rocca",
				"follow":[Vector2(-272.,166.),"Alza l’occhio di vetro"],"path":[Vector2(-266.,160.),Vector2(-258.,158.),Vector2(-251.,160.),Vector2(-246.,163.)],
				"ambush":{1:[[Foe.BLADE,Vector2(-2.,0),"Chi si è voltato",Beast.SALT],[Foe.BLADE,Vector2(2.,0),"Chi si è voltato",Beast.SALT]],2:[[Foe.HEAD,Vector2(0,2.),"Invitato in ritardo",Beast.FALLEN]]},
				"words":{0:"Nell’occhio c’è il mare, altissimo, e tanta gente che corre • Una ragazza tiene per mano qualcuno",2:"La mano scivola • L’occhio si volta. Metà di Rocca sì, l’altra metà no",3:"Le case • Rocca è arrivata. Con una mano sola"},
				"tint":"b0e0ff","call":"L’occhio si illumina e guarda avanti a te","run":"Resta accanto a quello che vede l’occhio","lost":"L’occhio si chiude • Bisogna ricominciare la corsa","won":"L’ultima cosa che l’occhio ha visto non è l’onda • È una faccia. E sorrideva"},
			{"help":"Rocca è alla porta ovest e guarda avanti.","who":"rocca",
				"say":"«Zeno parla troppo» dice Rocca. Non ha ancora guardato la tua mano.\n\n«Era mia madre. Le ho sentito mollare la presa. Ho pensato: se mi volto, resto qui anch’io. E un pezzo si è voltato lo stesso.» La mascella le si muove appena. «Sei anni che non so che faccia aveva. Se era arrabbiata.»\n\nL’occhio, nel tuo pugno, è caldo.",
				"choices":[{"row":"«Guardala. Non ti farà sale»","fx":{"mark":["occhio_visto"],"love":9},"end":[60,5,2,false],"then":"Rocca ci mette moltissimo. Prende l’occhio. Lo alza.\n\nGuarda.\n\n«Ride» dice. Le si rompe la voce a metà. «Ha mollato lei. Apposta. Ride perché ce l’ho fatta.»\n\nPoi fa una cosa che al Borgo di sale non fa nessuno. Si volta. Tutta intera, verso il mare che non c’è.\n\nIl vento la chiama per nome, e lei gli risponde: «Lo so.»"},
					{"row":"«Rideva. Fidati di me, e guarda avanti»","fx":{"mark":["occhio_chiuso"],"love":7,"fame":1},"end":[60,4,2,true],"then":"«Rideva» ripete Rocca.\n\nChiude il suo occhio buono. Lo riapre. È lucido, ma sarà il sale.\n\n«Mettilo lì» dice, e indica il chiodo sopra la porta. «Girato indietro. Così qualcuno la guarda. E io faccio la guardia.»\n\nL’occhio di vetro, appeso, dondola un po’ e poi si ferma. Contento, se un occhio può."}]},
		]},
	"minestra":{"title":"Non chiedere se c’è il sale","icon":"mortar-pestle","tint":"e0c8a0","giver":"marta","if":"calm",
		"offer":"Marta mescola e non assaggia. Non assaggia mai.\n\n«Adesso che le macine sono ferme, tutti a dirmi: Marta, mettici un po’ di sale. È sale onesto, viene dalle vasche.» Sbatte il mestolo sul bordo. «E io come lo so? Come faccio a sapere se in quel pizzico non c’è qualcuno?»\n\nTi porge un sacchetto.\n\n«Me l’ha portato Gaspare. Dice: puro. Io vorrei che qualcuno glielo chiedesse, al sale, se è puro. Con educazione.»",
		"yes":"Glielo chiedo","steps":[
			{"help":"Ci sono tre vasche a levante del borgo: una di sale di mare, una di sale di vento, una di sale di gente. Assaggiale con la punta del dito.","travel":"Assaggia le tre vasche",
				"seek":[[Vector2(-206.,176.),"Assaggia","Sa di mare e basta • Ti viene voglia di pesce fritto"],[Vector2(-190.,172.),"Assaggia","Sa di viaggio lungo • Portato dal vento, da dove non sai"],[Vector2(-172.,160.),"Assaggia","Sa di minestra. Di una minestra precisa • E qualcuno, sulla punta della lingua, dice «brucia»"]],
				"won":"La terza vasca era qualcuno • Qualcuno che si è scottato la lingua con la zuppa di Marta"},
			{"help":"Chi raccoglie quel sale di notte non sa che cosa raccoglie, o lo sa benissimo. Fermalo alla terza vasca.","travel":"Ferma chi raccoglie il sale di gente",
				"at":Vector2(-170.,157.),"from":Vector2(-164.,154.),"verb":"Rovescia le ceste","call":"«Ehi! Quello è di prima scelta!»","pitch":.7,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Cercatore di statue",Beast.TOLL],[Foe.BLADE,Vector2(2.,0),"Cercatore di statue",Beast.TOLL]],[[Foe.HEAD,Vector2(-1.8,0),"Caposquadra",Beast.CHIEF],[Foe.SINGER,Vector2(2.2,0),"Contabile",Beast.WEEPER]]],"again":"«Prendetegli la lingua! Quello distingue!»","won":"Restano due pugni di sale in una scodella • Il sale tremola, come una superficie su cui qualcuno soffia per raffreddarla"},
			{"help":"Marta ti aspetta col mestolo per aria.","who":"marta",
				"say":"Le metti la scodella davanti. «Brucia» dice il sale, piano.\n\nMarta lascia cadere il mestolo.\n\n«Piero» dice. «Si scottava SEMPRE. Tutte le sere. “Brucia.” E io: soffia! E lui mai.» Le tremano le mani. «Quel giorno ho detto: vado avanti con la pentola, tu sbrigati. Si è voltato a prendere i cucchiai.»\n\nNella scodella il sale aspetta che si raffreddi.",
				"choices":[{"row":"«Rifagli la zuppa. E mettici lui»","fx":{"mark":["zuppa_salata"],"love":8},"end":[70,5,2,true],"then":"Marta fa la zuppa come allora. Quando bolle prende un pizzico, uno solo.\n\n«Soffia» dice.\n\nLo lascia cadere. Assaggia, per la prima volta da due inverni.\n\nChiude gli occhi. «È giusta» dice. «È proprio giusta. Accidenti a te.» Il resto lo porta a casa, in un barattolo, vicino ai cucchiai."},
					{"row":"«Rimettilo al sole, dalle parti del mare»","fx":{"mark":["zuppa_dolce"],"love":7,"fame":1},"end":[70,4,2,false],"then":"Lo portate in due, all’alba, fino alla prima vasca. Marta lo versa piano, soffiandoci sopra.\n\n«Ecco» dice. «Così non brucia più.»\n\nTorna alla pentola. Ci pensa. Prende due mele.\n\n«Il sale ce l’ho già in faccia» dice, asciugandosi con la manica. «Oggi si mangia dolce.»"}]},
		]},
}
