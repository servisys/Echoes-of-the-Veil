extends RefCounted

# The people of Bonaccia, who wait for the wind on the bed of a sea that left,
# and the stories they give. See contrada_gente.gd and contrada_storie.gd;
# enemies and places are in mare_vita.gd. "acqua", "secco" and "marea" say how
# the story of Saverna ended.
const Beast = preload("res://branco.gd")
const Foe = preload("res://valbruma_foe.gd")
const FEAR := ["Sotto coperta! Tutti sotto coperta!","Non mi volto, non mi volto!","Ammainate i bambini!","Uomo a terra! Cioè, siamo tutti a terra!"]
const SPOTS := {
	"fuoco":[Vector2(-47.6,8.4),2.8,false],"fuoco due":[Vector2(-52.,6.4),1.4,false],"fuoco tre":[Vector2(-45.4,6.),-1.2,false],
	"registro":[Vector2(-30.9,12.6),-1.6,false],"albero":[Vector2(-53.6,1.),.4,false],"locanda":[Vector2(-54.2,-2.6),.5,false],
	"banco":[Vector2(-38.,-.4),-.9,false],"reti":[Vector2(-61.,14.6),1.9,false],"valigia":[Vector2(-33.4,4.4),-1.6,false],"valigia due":[Vector2(-43.,14.),-2.6,false],
	"pialla":[Vector2(-49.,17.),2.8,false],"secchio":[Vector2(-41.4,3.),.6,false],"duna":[Vector2(-69.,8.),1.6,false],
	"porta levante":[Vector2(-26.,6.),-1.6,false],"porta nord":[Vector2(-44.,-9.),0.,false],"porta ponente":[Vector2(-68.4,2.6),1.6,false],
	"casa corinna":[Vector2(-61.4,1.2),0.,true],"casa adalgisa":[Vector2(-55.05,-5.7),0.,true],"casa guardie":[Vector2(-37.9,-2.5),0.,true],"casa ofelia":[Vector2(-62.4,10.8),0.,true],"casa romilda":[Vector2(-53.4,17.5),0.,true],"casa amilcare":[Vector2(-42.6,18.6),0.,true],
	"cantiere":[Vector2(46.,-20.),2.6,false],"traversata":[Vector2(-3.,20.),1.4,false],
}
const CORNERS := [Vector2(-22.,8.),Vector2(-30.,8.),Vector2(-36.,8.),Vector2(-41.,9.6),Vector2(-44.,2.),Vector2(-50.6,2.6),Vector2(-51.6,9.4),Vector2(-57.,6.),Vector2(-58.,11.4),Vector2(-54.,13.6),Vector2(-46.4,13.),Vector2(-38.,14.),Vector2(-58.,-.6),Vector2(-48.,-2.),Vector2(-45.4,-5.),Vector2(-64.,5.4),Vector2(-35.4,3.)]
const FOLK := {
	"corinna":["Corinna","Aspetta il vento","mira",Color(.5,.62,.72),Color("c0b8a8"),1.04,[[6.,"albero"],[13.,"fuoco"],[14.5,"albero"],[22.,"casa corinna"]]],
	"amilcare":["Amilcare","Registra chi non arriva","smith",Color(.35,.42,.55),Color("8f8a80"),1.02,[[7.,"registro"],[13.,"fuoco due"],[14.,"registro"],[21.,"casa amilcare"]]],
	"violante":["Violante","Guardia, non si volta mai","mira",Color(.6,.34,.3),Color("2e2622"),1.06,[[6.,"porta levante"],[13.,"fuoco"],[14.,"porta levante"],[21.,"porta nord"],[3.,"casa guardie"]]],
	"bartolo":["Bartolo","Guardia, si volta sempre","smith",Color(.5,.5,.42),Color("6a5a4a"),1.05,[[7.,"porta nord"],[12.5,"fuoco due"],[13.5,"porta ponente"],[20.,"porta levante"],[2.,"casa guardie"]]],
	"adalgisa":["Adalgisa","Locanda dell’Alta Marea","mira",Color(.72,.5,.4),Color("a05a34"),1.03,[[6.,"locanda"],[13.,"fuoco tre"],[14.,"locanda"],[23.,"casa adalgisa"]]],
	"settimio":["Settimio","Tonici e aria di mare","smith",Color(.45,.62,.58),Color("3a3a3a"),.98,[[8.,"banco"],[13.,"fuoco tre"],[15.,"banco"],[21.,"casa guardie"]]],
	"ofelia":["Ofelia","Rammenda reti per il vento","mira",Color(.62,.6,.7),Color("e4e0da"),.96,[[7.,"reti"],[12.5,"fuoco"],[14.,"reti"],[21.,"casa ofelia"]]],
	"guido":["Guido","Ha il biglietto","smith",Color(.62,.55,.4),Color("4a3626"),1.01,[[6.,"valigia"],[12.5,"fuoco due"],[14.,"valigia due"],[17.,"valigia"],[22.,"casa amilcare"]]],
	"romilda":["Romilda","Maestra d’ascia, in lite","mira",Color(.66,.44,.3),Color("5a4638"),1.05,[[7.,"pialla"],[13.,"fuoco"],[14.5,"pialla"],[21.,"casa romilda"]]],
	"ida":["Ida","Otto anni, mai visto il mare","mira",Color(.8,.66,.36),Color("6a4a30"),.72,[[8.,"secchio"],[12.,"fuoco tre"],[14.,"duna"],[17.,"secchio"],[20.5,"casa corinna"]]],
	"armida":["Una donna con un secchio","Non ne ha versata una goccia","mira",Color(.5,.55,.6),Color("6a6460"),1.,[[0.,"traversata"]]],
}
const GUARDS := ["violante","bartolo"]
const THERE := {"armida":"@secchio"}
const CALLED := [["romilda","built day","cantiere"]]
const MEET := {"corinna":"albero","amilcare":"registro","violante":"porta levante","bartolo":"porta nord","adalgisa":"locanda","settimio":"banco","ofelia":"reti","guido":"valigia","romilda":"pialla","ida":"secchio"}
const SERVICES := {
	"adalgisa":[["rest"]],
	"settimio":[["tonic",12],["brew"]],
	"amilcare":[["gift",30,"Amilcare apre il registro, cerca una riga, la trova. «Pacco non ritirato. Destinatario: chi passa.» Ti guarda da sopra gli occhiali. «Lei passa?»\n\nFirmi. Lui timbra. Il timbro è asciutto da ventisei anni, ma il gesto è perfetto."]],
	"armida":[["alms"]],
}
const HELLO := {
	"corinna":["Tiene un dito bagnato per aria. «Niente. Però è un niente di maestrale. Lo riconosco.»","«Quando arriva il vento, si parte. Dove? Chi lo sa. Uno mica prepara il vento.»"],
	"amilcare":["«Oggi non sono arrivate: la Speranza, la Due Sorelle, e un pedalò.» Scrive. «Domani ne aspetto di più.»","«Il porto è in ordine. Senza navi è molto più facile, ma non lo dica in giro.»"],
	"violante":["Non si gira. «Ti ho sentito da trenta passi. Hai la spada a sinistra e un sasso nello stivale. Io non mi volto: qui è una professione.»","«Mia madre si è voltata. È la terza statua, vicino alla prima lanterna. Le porto i fiori camminando all’indietro.»"],
	"bartolo":["Si gira. «Chi è?» Si rigira. «E lì?» Si gira. «Lo so, lo so. Violante me lo dice sempre. Ma se poi c’è qualcuno?»","«Ventisei anni e non sono ancora di sale. Il dottore dice che sono troppo umido.»"],
	"adalgisa":["«Camera vista mare o vista terra? È la stessa. Ma vista mare costa due corone in più, per la fantasia.»","«La specialità è la zuppa di pesce. Il pesce è un’opinione. La zuppa è vera.»"],
	"settimio":["«Aria di mare, in bottiglia, annata buona! Stappi, annusi, ritappi. Dura una vita, se sei sbrigativo.»","«Tonico salato. Brucia? Allora funziona. Non brucia? Allora hai bevuto il campione.»"],
	"ofelia":["Tira un nodo coi denti. «Una volta prendevano i pesci. Adesso ci prendo il vento. Ne ho preso uno piccolo, martedì. L’ho lasciato andare: aveva famiglia.»","«Ogni buco che chiudo, da qualche parte ne respira un altro. Non farmi domande, conto i nodi.»"],
	"guido":["Seduto sulla valigia, dritto, col cappello. «Parto domani.» Guarda il biglietto. «È scritto qui. Domani. Lo leggo tutti i giorni ed è sempre giusto.»","«Non ho disfatto la valigia da nove anni. Dentro c’è una camicia pulita. Ormai è un’idea di camicia.»"],
	"romilda":["Pialla un’asse con rabbia. «Quella nave l’ho disegnata io. Galleggia. Galleggiava. Galleggerebbe. Ecco, vedi cosa mi fa fare quello là? Mi coniuga la nave.»","«Una barca non si promette. Si fa, si bagna, e se affonda se ne fa un’altra.»"],
	"ida":["«È vero che il mare va avanti e indietro? E non si stanca? E chi lo spinge?»","Ti mostra un secchio con dentro un dito d’acqua. «Questo è il mio mare. È piccolo perché è ancora giovane.»"],
	"armida":["«Lo porto dall’altra parte. Me l’ha chiesto uno che voleva vederlo ancora una volta. Non correre, che si muove.»"],
}
const SHORT := ["ida","armida"]
const TRADE := {"warlock":"«Il tuo socio firma i contratti? Digli di leggere bene quelli di Domani: sono più scritti in piccolo dei suoi.»","ladro":"«Se vuoi rubare qualcosa, ruba un po’ di umidità.»","bardo":"«Sai quella del marinaio? No, quella no. L’altra, quella dove torna.»","ranger":"«Frecce diritte, qui: non c’è un filo di vento a cui dare la colpa.»","negromante":"«Le statue non sono morte. Sono indecise. Lasciale stare.»","druido":"«Dove passi tu cresce la salicornia. Passa anche di là, che la mettiamo nella zuppa.»","chierico":"«Benedica pure, ma piano: l’ultima volta è caduto un pezzo di nave.»","emomante":"«Salato anche il tuo? Allora sei di mare e non lo sapevi.»"}
const ORIGIN := ["«Gambe da terraferma. Qui vanno benissimo, purtroppo.»","«Un elfo! Voi vivete tanto: magari il mare lo rivedi. Poi scrivi.»","«Un nano sul fondo del mare. Finalmente uno a cui piace.»","«Quel pelo col sale fa la crosta. Adalgisa ha un pettine da stoppa.»","«Tu e le statue avete lo stesso colorito. Senza offesa. Cammina un po’, ogni tanto, così si vede la differenza.»"]
const CAMP := [
	"«Capitan Domani ha una nave bella come un quadro. E infatti sta ferma come un quadro. Il biglietto però lo paghi oggi, e sempre con la stessa moneta: la cosa che volevi fare oggi.»",
	"«Le biglietterie sono per terra. Stamattina mio cognato ha detto: allora vado a potare la vite. Era nove anni che la potava domani.»",
	"«Il Cantiere è chiuso. In paese si fanno un sacco di cose, e quasi tutte male. È un gran bel rumore.»",
	"«Romilda sta facendo barche al Cantiere. Piccole. Le ho chiesto quando sono pronte e mi ha detto: giovedì. Giovedì! Con un nome, capisci?»",
	"«Hanno riaperto le prenotazioni. Se ti chiedono dove vuoi andare, tu di’: a cena.»",
]
const NEWS := [
	["acqua !+altra_riva","«Il mare è tornato alla caviglia. Corinna ci sta in piedi dentro da tre giorni e dice che è ingrassato.»"],
	["secco !+altra_riva","«Il mare non torna. Però adesso si sa dov’è, e uno può almeno arrabbiarsi verso la parte giusta.»"],
	["marea !+altra_riva","«Alta alle sei, bassa alle sei. Metà giornata peschiamo, metà cerchiamo le scarpe.»"],
	["+varata","«È partita! Quaranta passi, ma è partita! Il mio vicino ha pianto, e lui era quello che non ci credeva.»"],
	["+altra_riva","«Ida ha detto a tutti che il mare ha un’altra riva. Adesso la domenica ci si veste bene, nel caso ci guardassero.»"],
	["+mare_piccolo","«Il mare di Ida sta in un secchio. Lo portiamo in giro a turno. Io ce l’ho giovedì.»"],
	["+barca_nome","«Fra le barche ce n’è una che adesso ha un nome. Le altre stanno più dritte, per simpatia.»"],
	["+barca_senza","«C’è una barca senza nome, laggiù, e ognuno la chiama come gli manca.»"],
	["isola.free","«Sull’isola del lago hanno chiuso una scuola dove si imparava tutto. Io ci ho messo trent’anni a imparare una vela.»"],
	["largo.free","«Dicono che al largo, quello vero, c’è gente che cammina dove prima si nuotava. Allora non siamo i soli scemi.»"],
	["sale.free","«Ai Mulini hanno ritrovato le voci. Ne cercavo una anch’io. Bassa, un po’ stonata.»"],
]
const BARKS := [
	["ida","@ida",["C’era un’altra riva, giuro!"]],
	["ida","",["Splash. Si dice splash?","Sale! Sale! Ancora sale!","E sotto il fondo, cosa c’è?"]],
	["*","@richiamo",["Non rispondere!","È il vento. È il vento. È il vento.","Guarda avanti, conta i passi."]],
	["guards","again",["Hanno riaperto le prenotazioni.","Se fischiano, tappati le orecchie."]],
	["violante","",["Non mi volto.","Sei tu, spero.","Tutto tranquillo, davanti."]],
	["bartolo","",["Chi c’è? Ah, un’ombra.","Dietro tutto tranquillo. Anche dietro dietro."]],
	["*","night",["Senti? No. Appunto.","Chiudi, che entra il largo."]],
	["*","acqua",["Attento, si bagna l’orlo.","Ho pestato un pesce! Un pesce vero!"]],
	["*","marea",["Che ora è? Allora scende.","Chi ha visto le mie scarpe? Prima erano qui."]],
	["*","free",["Oggi. Lo faccio oggi.","Ho disfatto la valigia. C’era un panino."]],
	["*","",["Un filo d’aria! No, eri tu.","Il sale va via con altro sale.","Terra! Eh, sì. Terra."]],
]

const STORIES := {
	"mare_ida":{"title":"Il mare di Ida","icon":"waves","tint":"7ab0c8","giver":"ida",
		"offer":[["acqua","Ida sta in piedi in un palmo d’acqua, con le braccia larghe per non cadere.\n\n«Questo è il mare?» chiede. «Tutto qui? Corinna diceva che era grande, e che faceva paura, e che portava via la gente. Questo mi fa il solletico.»\n\nCi pensa.\n\n«Forse è il principio. Mi trovi com’era il resto?»"],"Ida ha un secchio con un dito d’acqua, e lo guarda come si guarda un uovo.\n\n«Tutti sono tristi perché il mare non c’è. Io sono triste perché non so di che cosa.» Lo dice senza lamentarsi. «Quando sono nata era già andato via. È come avere nostalgia di uno zio che non hai conosciuto.»\n\nTi porge il secchio, poi ci ripensa e se lo tiene.\n\n«Mi trovi com’era?»"],
		"yes":"Te lo cerco","steps":[
			{"help":"Ida vuole sapere com’era il mare. Fuori dal paese ne è rimasto qualche pezzo: cerca verso nord-ovest e nel cimitero delle barche.","travel":"Cerca tre pezzi di mare",
				"seek":[[Vector2(-47.,-41.),"Raccogli","Una conchiglia grande. All’orecchio fa il rumore del mare • È il tuo sangue, dicono. Allora ce l’avevi già"],[Vector2(-40.,-24.),"Osserva","Onde di sabbia, in fila, dure come pietra • Il mare ha lasciato l’impronta delle dita"],[Vector2(33.,20.),"Raccogli","Un remo consumato a metà, dove stavano due mani diverse • Una grande e una piccola"]],
				"won":"Un suono, un’impronta e un remo per due • Manca qualcuno che se lo ricordi"},
			{"help":"Nel cimitero delle barche c’è chi il mare se lo ricorda troppo bene, e non lo vuole dividere.","travel":"Vai fra le barche",
				"at":Vector2(47.,28.),"from":Vector2(43.,23.),"verb":"Chiedi del mare","call":"«Il mare? È nostro. Ci siamo rimasti dentro.»","pitch":.5,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Marinaio senza nave",Beast.DROWNED],[Foe.BLADE,Vector2(2.,0),"Marinaio senza nave",Beast.DROWNED]],[[Foe.HEAD,Vector2.ZERO,"Il Primo Ufficiale",Beast.FERRYMAN,1]]],"again":"«Nostro. Fino all’ultima goccia»","won":"Il Primo Ufficiale si siede su una murata • «Una bambina? Potevi dirlo prima.»"},
			{"help":"Il Primo Ufficiale vuole mandare qualcosa a Ida. Decidi tu che mare portarle.","travel":"Ascolta il Primo Ufficiale",
				"read":[Vector2(47.,28.),"Ascolta"],"reach":4.,"head":"Il Primo Ufficiale",
				"say":"Si toglie il cappello. Dentro c’è acqua, e ci mette un po’ a finire di cadere.\n\n«Ti dico com’era. Era grande che non finiva. Prendeva chi voleva, e non chiedeva scusa. La sera diventava rosso, e noi, che gli davamo del ladro tutto il giorno, stavamo zitti a guardarlo.»\n\nStringe il cappello.\n\n«Mia figlia mi chiedeva sempre cosa c’era dall’altra parte. Le ho detto: niente, acqua. Non era vero. C’è un’altra riva. C’è sempre stata. E qualcuno che guarda di qua.» Ti guarda. «Che cosa le porti? La verità intera pesa. Il mio secchio è leggero.»",
				"choices":[{"row":"«Le dirò dell’altra riva»","fx":{"mark":["altra_riva"],"love":8,"fame":1},"then":"«Anche di chi non è tornato?»\n\n«Anche.»\n\nAnnuisce. Ti dà una carta nautica, vera, con le pieghe consumate. Dove finisce il blu c’è scritto, con una calligrafia da bambina: «E poi?»\n\n«Ecco» dice. «Rispondile tu, a questa. Io ho fatto tardi.»"},
					{"row":"«Le porto un mare della sua misura»","fx":{"mark":["mare_piccolo"],"love":7,"sound":"gush"},"then":"Rovescia il cappello nel tuo secchio, con cura. Non è molta. Però si muove: avanti, indietro, avanti.\n\n«Questo non ha mai preso nessuno» dice. «L’ho tenuto da parte. Ci si può mettere un piede.»\n\nQuando ti volti, il cappello è per terra ed è asciutto."}]},
			{"help":"Ida aspetta al secchio.","who":"ida",
				"say":[["+altra_riva","Le racconti tutto. Anche la parte del ladro. Ida ascolta con la bocca aperta, e alla fine non piange: spiega la carta per terra e ci cammina sopra.\n\n«Quindi di là c’è una bambina che pensa che di qua non c’è niente.»\n\n«Può darsi.»\n\nSi mette in piedi sull’ultima piega e saluta con tutto il braccio, a lungo, verso il sale.\n\n«Così lo sa» dice."],"Ida ci mette un piede. Il mare fa un giro intorno alla caviglia e torna al suo posto.\n\nSta zitta così tanto che ti preoccupi.\n\n«È gentile» dice poi. «Adesso ho capito perché siete tristi.»\n\nCi pensa ancora. «Però il mio non se ne va. Ha il manico.»"],
				"yes":"Buon vento, Ida","end":[70,5,9,true]},
		]},
	"domani":{"title":"Si parte domani","icon":"compass-rose","tint":"c0a050","giver":"guido",
		"offer":[["held","Guido si alza, spolvera la valigia, si risiede.\n\n«Nave Certezza, posto quarantuno, lato finestrino. Capitan Domani in persona mi ha fatto il biglietto.» Lo tiene con due mani. «Ho pagato con la pergola. Volevo farla per mia moglie, quell’estate. Lui ha detto: la fai quando torni. Mi è sembrato giusto.»\n\nGuarda il cielo.\n\n«Mia moglie poi ha smesso di chiedermi quando parto.» Una pausa. «Senti, tu che cammini. Mi vai a vedere se domani è domani?»"],"Guido ha la valigia aperta sulle ginocchia. È la prima volta che vedi cosa c’è dentro: una camicia, un panino antico, una bustina di semi di glicine.\n\n«Il Cantiere ha chiuso» dice. «Mi hanno tolto la scusa. E adesso mi tocca oggi, con tutte queste ore.»\n\nTi guarda, spaventato e contento. «Raccontami com’è andata. Poi mi metto a scavare.»"],
		"yes":"Vado a vedere","steps":[
			{"help":"Dalla lingua di sale a levante, oltre le navi ferme, si vede il Cantiere delle Promesse.","travel":"Osserva il Cantiere da lontano","skip":"calm",
				"read":[Vector2(27.,-19.),"Osserva"],"head":"Il Cantiere delle Promesse",
				"say":"Una nave bellissima, sugli scali, con la vernice fresca. La vernice è fresca perché la ridanno tutti i giorni. Sotto la chiglia non c’è uno scivolo: c’è un cuneo, grosso come un tavolo, e intorno al cuneo il sale non è mai stato toccato.\n\nCapitan Domani passeggia con un’ancora in spalla. Quando la getta, resta piantata, e per un momento è lui l’ormeggiato. Quando chiama tutti a bordo, conviene stargli accanto: chi è lontano resta a terra.\n\nTre biglietterie, tre code. Nessuno protesta. È una coda molto educata.",
				"yes":"Ho visto abbastanza","fx":{"reveal":[Vector2(50,-16),30.]}},
			{"help":[["+mazza","Hai la mazza di Romilda. Il cuneo sta sotto la poppa della nave, sul lato di ponente del Cantiere: fallo saltare, e la nave parte oggi."],"Tre strade: batti il Capitano; rovescia le tre biglietterie, e metà dell’equipaggio andrà a casa; oppure fai partire la nave sul serio. Per togliere il cuneo serve la mazza di Romilda: l’ha buttata nel cimitero delle barche, il giorno che ha litigato con lui."],
				"travel":"Chiudi il Cantiere a modo tuo","skip":"calm",
				"ways":[[Vector2(42.,33.),"Raccogli la mazza","-mazza",{"mark":["mazza"],"sound":"cloth"},"Una mazza da carpentiere, col manico consumato • Sul ferro c’è inciso: «OGGI»"],
					[Vector2(39.,-29.4),"Fai saltare il cuneo","+mazza",{"free":"varo","mark":["varata"],"sound":"bell","pitch":.5},"Tre colpi. Al terzo il cuneo salta via con un rumore da tappo.\n\nPer un momento non succede niente. Poi la nave fa un sospiro, lungo, di legno, e comincia a muoversi.\n\n«No» dice Capitan Domani. «No, no, non è pronta, manca la…» Corre lungo la murata, si aggrappa, sale. Da lassù si guarda intorno, col cappello di traverso, mentre le code si spezzano e tutti corrono, e gridano, e lanciano in aria i biglietti.\n\nLa nave Certezza scivola sul sale per quaranta passi, stridendo come un gabbiano grande. Poi si ferma, un po’ storta.\n\nSilenzio.\n\n«Siamo partiti» dice il Capitano, pianissimo. Si toglie il cappello. «Siamo partiti! E adesso cosa si fa?»"]],
				"won":"Il fischio del Cantiere suona una volta sola, e giusto • Torna da Guido"},
			{"help":"Guido è con la sua valigia, a Bonaccia.","who":"guido",
				"say":[["+varo","«L’ho vista!» Guido ti prende le mani. «Da qui! Ho visto l’albero che si muoveva! Quaranta passi!» Ride e piange, senza decidersi. «Il mio posto era il quarantuno. Per un passo, capisci? Per un passo.»\n\nPoi, piano: «Allora ero libero.»"],["+affamati","«Mi hanno ridato i soldi» dice Guido. «Cioè, la pergola. Un bigliettaio è venuto fin qui, si è tolto il berretto e mi ha detto: scusi, questa era sua. E mi ha dato una bustina di semi.»\n\nLa scuote vicino all’orecchio. «Glicine. Ci mette sette anni a fiorire. Conviene sbrigarsi.»"],"«Allora era solo un uomo» dice Guido. «Con un’ancora.» Straccia il biglietto in due, poi in quattro, poi si pente e se ne tiene un pezzetto. «Sai cosa mi dispiace? Ci credeva. Il primo biglietto l’aveva venduto a sé stesso.»"],
				"yes":"E adesso?","then":"Chiude la valigia, la mette in piedi, ci sale sopra e guarda la parete di casa sua con un occhio solo.\n\n«Da lì a lì» dice. «Oggi il primo palo.»\n\nDalla finestra sua moglie lo guarda senza dire niente. Poi esce con un martello.","bye":"Buon lavoro","end":[95,7,15,true]},
		]},
	"senza_nome":{"title":"La barca senza nome","icon":"feather","tint":"9a8fd0","giver":"ofelia",
		"offer":"Ofelia ha una rete in grembo con un solo buco, e non lo chiude.\n\n«Fra le barche ferme ce n’è una col nome diverso ogni notte. Ieri era Marta. L’altro ieri Pietro. Io rammendo, e i nomi li conosco: sono quelli di chi il mare si è portato via mentre guardava da un’altra parte.» Tira il filo. «Il Velo non li ha presi e il mare non li ha tenuti. Sono rimasti a mezz’aria. E ogni notte uno prova a salire.»\n\n«Una barca sola, per tutti?»\n\n«È piccola» dice Ofelia. «E si vergognano di chiedere.»",
		"yes":"Vado a leggere quel nome","steps":[
			{"help":"Nel cimitero delle barche ce n’è una con la vernice ancora bagnata. Cerca i nomi che ha portato.","travel":"Leggi i nomi fra le barche",
				"seek":[[Vector2(35.,15.),"Leggi","Sotto la vernice: MARTA • Più piano, a matita: «quella che rideva alle prediche»"],[Vector2(53.,33.),"Leggi","PIETRO, raschiato • Accanto, un’impronta di mano piccola: non sapeva scrivere, ha firmato così"],[Vector2(60.,24.),"Leggi","Nessun nome, solo lo spazio • Largo quanto il tuo"]],
				"won":"Ognuno ha dormito qui una notte • E ha lasciato il posto rifatto"},
			{"help":"Vicino alla barca ci sono tre bandiere di segnale. A mare si dice sempre nello stesso ordine: prima chi sei, poi da dove vieni, per ultimo che cosa ti serve.","travel":"Raggiungi le bandiere",
				"puzzle":[[Vector2(43.,17.),"Alza la bandiera «mi serve»","Gialla. Sbatte forte, e un po’ si scusa"],[Vector2(46.,15.4),"Alza la bandiera «io sono»","Bianca. Sale da sola, appena la tocchi"],[Vector2(49.,17.),"Alza la bandiera «vengo da»","Blu. Punta dove il mare non c’è"]],"order":[1,2,0],"sound":"cloth",
				"hint":"Chi sei, da dove vieni, che cosa ti serve.","lost":"Le bandiere si ammosciano • Segnale incomprensibile, ricomincia","won":"Il segnale è chiaro • Qualcuno, a mezz’aria, risponde «Ricevuto»"},
			{"help":"Al segnale ha risposto anche quello che li tiene a mezz’aria. Non ha un corpo fermo: interrompilo con 3, o spezzalo con due crepe.","travel":"Affronta chi risponde",
				"at":Vector2(52.,18.),"from":Vector2(47.,20.),"verb":"Rispondi al segnale","call":"La Risacca • «Vanno e vengono. Vanno e vengono. Lasciali andare e venire.»","pitch":.5,
				"fight":[[[Foe.ECHO,Vector2.ZERO,"La Risacca",Beast.WEEPER,1]]],"won":"La Risacca si ritira, e stavolta non torna indietro • La barca aspetta"},
			{"help":"La barca è pronta. Decidi che nome darle.","travel":"Torna alla barca senza nome",
				"read":[Vector2(52.,18.),"Prendi il pennello"],"reach":4.,"head":"La barca senza nome",
				"say":"La vernice è fresca. Lo spazio è lì, bianco, della misura giusta per un nome solo.\n\nTutt’intorno l’aria è piena di gente che non vuole disturbare. Marta. Pietro. Uno che dice di chiamarsi forse Elio. Un cane, anche, ma il cane non chiede niente, è contento così.\n\n«Uno alla volta va bene» dicono. «Abbiamo tempo. Solo che la notte è corta, e quando scendi devi ricominciare la fila.»\n\nIl pennello gocciola.",
				"choices":[{"row":"Scrivi: «Quelli che mancano»","fx":{"mark":["barca_nome"],"love":8,"fame":1,"sound":"bell","pitch":.6},"then":"Le lettere sono storte e ci stanno appena. L’ultima va a capo.\n\nLa barca si abbassa di un dito. Poi di un altro. Poi di una spanna intera, come quando sale molta gente e tutti dicono permesso.\n\nNon si muove. Non deve andare da nessuna parte. È che adesso è piena, e da lontano, la sera, si sente ridere una che rideva alle prediche."},
					{"row":"Lascia lo spazio bianco","fx":{"mark":["barca_senza"],"love":7,"find":true},"then":"Posi il pennello accanto, col barattolo aperto.\n\nDa quella sera il nome non cambia più da solo. Cambia quando passa qualcuno. Violante ci ha scritto quello di sua madre, camminando all’indietro. Un bigliettaio il suo, perché non se lo ricordava bene. Al mattino lo spazio è di nuovo bianco, e il barattolo è pieno.\n\nNessuno rifà più la fila."}]},
			{"help":"Ofelia aspetta con la rete in grembo.","who":"ofelia",
				"say":[["+barca_nome","«Ci stanno?» chiede Ofelia.\n\n«Stretti.»\n\n«Meglio. Stretti si sta caldi.» Chiude il buco della rete, un nodo solo, e taglia il filo coi denti. «Era per tenere il posto. Adesso non serve più.»"],"«L’hai lasciata bianca» dice Ofelia. Non è un rimprovero. «Io il mio ce l’ho già scritto, stamattina, prima del caffè.»\n\nNon ti dice quale. Guarda il buco nella rete, e decide di lasciarlo dov’è.\n\n«Qualcosa deve pur poter passare.»"],
				"yes":"Buon vento, Ofelia","end":[80,6,9,true]},
		]},
	"ritorno_mare":{"title":"Prenotazioni aperte","icon":"compass-rose","tint":"a03a2a","giver":"","forced":true,
		"steps":[{"help":"Il vice di Domani ha riaperto le biglietterie del Cantiere. Chiudile prima che a Bonaccia qualcuno rifaccia la valigia.","travel":"Riprendi il Cantiere","ways":[],"won":""}]},
}
