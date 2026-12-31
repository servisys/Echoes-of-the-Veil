extends RefCounted

# More stories for the Largo (how one is written: contrada_storie.gd).
const Foe = preload("res://valbruma_foe.gd")
const Beast = preload("res://branco.gd")
const NEWS := [
	["+coffa_su","«Libero è salito in coffa! Undici metri. È sceso dopo tre ore: non voleva più scendere, quello è stato il problema.»"],
	["+coffa_giu","«Hanno segato l’albero a metà e Libero ci è salito subito. Dice che la vista è identica, solo più bassa.»"],
	["+polena_indietro","«La polena nuova di Gelsomina guarda indietro. Le altre la prendevano in giro, poi si sono voltate.»"],
	["+polena_su","«Gelsomina ha fatto una polena con gli occhi chiusi. Dice che è l’unica che vede dove andiamo.»"],
	["+posta_mare","«Il postino ha una buca nuova, sulla duna. C’è scritto: MARE, FERMO POSTA. Ieri era piena.»"],
	["+posta_nereo","«Il Capitano legge ad alta voce la posta del mare, la sera. Cambia i nomi, per discrezione. Li cambia male.»"],
]
const TALES := {
	"coffa":{"title":"Undici metri","icon":"map-marker-path","tint":"d8c080","giver":"libero",
		"offer":"Libero è seduto ai piedi dell’albero e guarda in su con odio.\n\n«Undici metri. Li ho fatti diecimila volte. Con la burrasca, con la febbre, una volta con un gatto in testa.» Deglutisce. «Sotto c’era il mare. Se cascavi, nuotavi. Adesso sotto c’è il ponte, e sotto il ponte il fondo, e sotto il fondo NIENTE, perché il fondo è il fondo.»\n\nIl vento muove una cima. Lui chiude gli occhi.\n\n«E lassù ho lasciato una cosa. Undici anni fa. Il cannocchiale di mio figlio. L’ho posato un attimo.»",
		"yes":"Ti riporto a guardare in alto","steps":[
			{"help":"Prima di salire, Libero vuole sapere che cosa si vede. Vai tu nei tre punti che un gabbiere controllerebbe e guardali per lui.","travel":"Guarda per Libero",
				"seek":[[Vector2(-48.,52.),"Guarda","A levante: le navi ferme, in fila come cavalli alla posta • Nessuna ha qualcuno in coffa"],[Vector2(-110.,28.),"Guarda","A ponente: coralli rossi, e un sentiero che si vede solo da fermi"],[Vector2(-96.,14.),"Guarda","A nord: qualcosa brilla nella sabbia • È una lente. Il cannocchiale è caduto, ma non sotto l’albero"]],
				"won":"Il vento l’ha portato via dalla coffa anni fa • Libero ha avuto paura per undici anni di salire a prendere una cosa che non c’era"},
			{"help":"Un branco di lupi di corallo ha fatto la tana con quello che luccica. Il cannocchiale è lì.","travel":"Raggiungi la tana dei lupi di corallo",
				"at":Vector2(-104.,-22.),"from":Vector2(-110.,-28.),"verb":"Prendi il cannocchiale","call":"Un cerchio di musi rossi • Collezionisti","pitch":.9,
				"fight":[[[Foe.PREY,Vector2(-2.,0),"Lupo di corallo",Beast.WOLF],[Foe.PREY,Vector2(2.,0),"Lupo di corallo",Beast.WOLF]],[[Foe.HEAD,Vector2(-1.6,0),"La Capobranco Lucente",Beast.ALPHA],[Foe.PREY,Vector2(2.2,0),"Lupo di corallo",Beast.WOLF]]],"again":"Uno scappa con un bottone tuo • Glielo lasci","won":"Il cannocchiale è graffiato ma intero • Sul tubo, con un chiodo: «PER QUANDO TORNI, COSÌ CI VEDI PRIMA»"},
			{"help":"Portalo a Libero. Legge piano.","who":"libero",
				"say":"Libero passa il pollice sulle lettere. Una alla volta.\n\n«Aveva sei anni» dice. «Non sapeva scrivere. Se l’è fatte insegnare.»\n\nAlza il cannocchiale verso l’alto. Poi verso di te. Poi lo abbassa.\n\n«Mio figlio è a terra. A terra davvero, dico, su al nord. Dalla coffa, col sereno, si vede il monte.» Guarda l’albero. L’albero guarda lui. «Undici metri.»",
				"choices":[{"row":"«Sali. Io ti tengo la cima»","fx":{"mark":["coffa_su"],"love":9},"end":[110,5,2,true],"then":"Libero sale. A ogni metro dice il numero ad alta voce, e a sette dice «sette» quattro volte.\n\nPoi non dice più niente.\n\n«Libero?» grida Renata.\n\nUn silenzio lungo.\n\n«C’è il camino acceso» dice una voce da lassù. «È troppo lontano, non può vedermi. Lo saluto lo stesso.»"},
					{"row":"«Se l’albero è alto, accorcialo»","fx":{"mark":["coffa_giu"],"love":7,"fame":1},"end":[110,5,2,false],"then":"Renata ci pensa su. «È irregolare» dice. Poi va a prendere la sega.\n\nCinque metri e mezzo. Libero ci sale col cannocchiale in bocca, senza contare.\n\n«Non si vede il monte» ammette. Regola la lente. «Però si vede la strada per andarci.»\n\nResta zitto un poco. «Quanto ci vorrà, a piedi?»"}]},
		]},
	"polena":{"title":"Avanti, adesso, dov’è?","icon":"axe","tint":"c09070","giver":"gelsomina","if":"bagno:100",
		"offer":"Gelsomina gira intorno a un tronco senza toccarlo.\n\n«Una polena guarda avanti. È l’unico comandamento. Io ho fatto ottanta polene e tutte sapevano dove andare, più di chi stava al timone.» Batte il manico dello scalpello sul palmo. «Da quando siamo fermi, le faccio guardare in su. Perché avanti non c’è. E loro, la notte, scendono.»\n\nTi fa vedere un piedistallo. Vuoto. E un altro.\n\n«Tre. Se ne sono andate a cercare avanti. Di legno, coi piedi mai usati.»",
		"yes":"Le seguo","steps":[
			{"help":"Tre polene camminano verso levante, tra le navi ferme. Lasciano trucioli.","travel":"Segui i trucioli",
				"seek":[[Vector2(-30.,54.),"Osserva","Orme lisce, senza dita • Una delle tre zoppica: l’ha fatta di pioppo"],[Vector2(-4.,48.),"Osserva","Una polena, seduta su un sasso • «Io mi fermo qui» dice il cartello che ha in mano. «Mi piace»"],[Vector2(16.,56.),"Osserva","La seconda, in piedi, con le braccia intorno a una prua vuota • Ha trovato posto"]],
				"won":"Ne manca una • Le orme vanno dritte verso lo scafo grande, e non si fermano mai"},
			{"help":"La terza non cerca una nave. Cerca una rotta, e la sta provando. Corri con lei: vuole vedere se dove guarda è avanti. A piedi.","travel":"Raggiungi la terza polena",
				"race":[Vector2(18.,62.),"Corri accanto alla polena"],"gates":[Vector2(28.,62.),Vector2(38.,66.),Vector2(47.,74.),Vector2(52.,86.)],"time":18.,"tint":"e0b080",
				"call":"La polena si volta, ti misura, e parte • I piedi di legno fanno toc toc toc","run":"Tieni il passo della polena","lost":"L’hai persa tra gli scafi • È tornata indietro ad aspettarti, braccia conserte","won":"La polena si ferma di colpo • Davanti a voi ci sono le vedove"},
			{"help":"Le vedove di polena vogliono tenersela: una che sa camminare. Difendila.","travel":"Difendi la polena",
				"at":Vector2(50.,88.),"from":Vector2(56.,94.),"verb":"«Lei va dove le pare»","call":"«Una prua senza nave è una vedova. Resta con noi»","pitch":.5,
				"fight":[[[Foe.SINGER,Vector2(-2.,0),"Vedova di polena",Beast.WEEPER],[Foe.BLADE,Vector2(2.,0),"Quartiermastro insabbiato",Beast.DROWNED]],[[Foe.HEAD,Vector2.ZERO,"La Vedova Ammiraglia",Beast.WEEPER],[Foe.BURIED,Vector2(2.6,0),"Chi rema nella sabbia"]]],"again":"La polena dà una testata a una • È quercia","won":"Le vedove tornano ai loro scafi • Una sistema i capelli di legno alla polena, passando"},
			{"help":"Torna da Gelsomina con la polena sottobraccio. Pesa, e guarda dappertutto.","who":"gelsomina",
				"say":"Gelsomina la prende per il mento.\n\n«Allora? L’hai trovato, avanti?»\n\nLa polena non parla. Alza un braccio di quercia e indica Chiglia, il timone, la cucina che fuma. Poi si volta e indica le orme, tutta la strada fatta. Poi si stringe nelle spalle.\n\nGelsomina prende lo scalpello. La testa di quella polena non è mai stata finita: mancano gli occhi.\n\n«Dimmi tu dove li faccio» dice. «Io non lo so più.»",
				"choices":[{"row":"«Indietro. Si parte da dove si viene»","fx":{"mark":["polena_indietro"],"love":8},"end":[110,5,2,true],"then":"Gelsomina incide due occhi che guardano oltre la spalla.\n\nLa polena si volta appena, trova la strada fatta, e per la prima volta smette di muovere i piedi.\n\n«Ottantuno» dice Gelsomina. «E questa sa una cosa che le altre non sanno: che si vede benissimo dove stai andando, se ti ricordi com’era.»"},
					{"row":"«Chiusi. Così li apre lei»","fx":{"mark":["polena_su"],"love":8,"fame":1},"end":[110,5,2,false],"then":"Due palpebre. Il lavoro più difficile che abbia mai fatto, dice, perché sotto gli occhi vanno fatti lo stesso.\n\nLa mettono a prua di Chiglia. La mattina qualcuno giura che erano aperti. La sera sono chiusi.\n\n«Lasciatela dormire» dice Gelsomina. «Quando è ora, ci sveglia.»"}]},
		]},
	"posta":{"title":"Terza onda a destra","icon":"script-text","tint":"b0c0d8","giver":"renata","if":"calm",
		"offer":"Renata ha un sacco di posta davanti, e l’aria di chi ha trovato una falla.\n\n«Rapporto. Da quando l’asta è chiusa, le persone che erano di sale si svegliano e chiedono due cose: che anno è, e se c’è posta per loro.» Apre il sacco. «C’è. Undici anni di posta. Indirizzata al mare. Il postino la portava e non trovava nessuno a cui darla.»\n\nPrende una busta. “Signor Bruno, terza onda a destra.”\n\n«Io le lettere le consegno. Ma le onde non ci sono più. Trovami la terza a destra.»",
		"yes":"Consegno io","steps":[
			{"help":"L’onda lascia la sua forma nella sabbia. Sulla strada della Fossa, a nord, ci sono ancora le creste di quel giorno. Conta.","travel":"Conta le onde di sabbia, a nord",
				"seek":[[Vector2(-50.,-40.),"Conta","La prima • Una cresta lunga, ferma da undici anni. Sopra ci dormono i granchi"],[Vector2(-34.,-56.),"Conta","La seconda • È bassa, educata. C’è un ombrello piantato"],[Vector2(-28.,-80.),"Conta","La terza • A destra, scavata nella sabbia, una buca delle lettere di conchiglia"]],
				"won":"Terza onda a destra • Qualcuno, dentro, fa rumore di pantofole"},
			{"help":"Le guardie dell’orlo non vogliono che al fondo arrivino notizie da sopra. Tieni la buca finché la posta non è tutta imbucata.","travel":"Imbuca undici anni di posta",
				"stand":[Vector2(-29.,-82.),"Comincia a imbucare"],"radius":6.,"time":38.,"every":12.,"from":Vector2(-22.,-90.),
				"waves":[[[Foe.BLADE,Vector2(-2.,0),"Guardia dell’orlo",Beast.FALLEN],[Foe.BLADE,Vector2(2.,0),"Guardia dell’orlo",Beast.FALLEN]],[[Foe.HEAD,Vector2.ZERO,"Il Censore del Fondo",Beast.CHIEF],[Foe.SINGER,Vector2(2.6,0),"Chi canta in fondo",Beast.WEEPER]],[[Foe.BURIED,Vector2(-2.,0),"Chi rema nella sabbia"],[Foe.PREY,Vector2(2.,0),"Gabbiano senza mare",Beast.STRIGE]]],
				"call":"La prima busta va giù con un plop • Undici anni che non si sentiva un plop","run":"Resta vicino alla buca","lost":"Si sono presi un pacco di cartoline • Le stanno leggendo. Riprova","won":"L’ultima busta sparisce • E dalla buca, una dopo l’altra, cominciano a USCIRE le risposte"},
			{"help":"Riporta le risposte a Renata. Sono umide.","who":"renata",
				"say":"Renata le mette in fila. Sanno di mare. Non di sale: di mare.\n\n“Gentile signora, sto bene. Qui si è un po’ stretti. Bruno.”\n\n“Mamma, ho imparato a stare fermo. Tu?”\n\n“Rispondo alla Sua del mese di marzo di undici anni fa. Sì.”\n\nLegge l’ultima due volte e la gira perché tu non veda la firma.\n\n«Procedura» dice. Le trema un sopracciglio, uno solo. «Mi serve una procedura.»",
				"choices":[{"row":"«Una buca sulla duna. Chi vuole, scrive»","fx":{"mark":["posta_mare"],"love":9},"end":[130,6,2,true],"then":"Renata la inchioda lei stessa, con la livella.\n\nMARE, FERMO POSTA. ORARIO: BASSA MAREA. Poi cancella l’orario.\n\nIl primo giorno la fila arriva alla cucina. Anche lei è in fila, in fondo, con le mani dietro la schiena. Tiene una busta. Quando tocca a lei, saluta la buca con due dita sulla fronte."},
					{"row":"«Che le legga il Capitano, a tutti»","fx":{"mark":["posta_nereo"],"love":8,"fame":1},"end":[130,5,2,false],"then":"Nereo si mette gli occhiali. Sta dritto al timone, con il foglio in alto.\n\n«“Cara… Tizia. Ieri abbiamo visto passare una stella. Forse eravate voi.”»\n\nNessuno mastica. Corallina ha la bocca aperta.\n\n«“Fa caldo?”» legge Nereo. «“Qui no. Ma ci si abitua. Tenete la rotta.”» Si schiarisce la gola. «Ferma» dice. «Come ieri. Ottimo lavoro.» E deve togliersi gli occhiali."}]},
		]},
}
