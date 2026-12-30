extends RefCounted

# The people of Tavolalunga, in the fields of Mira, and the stories they give.
# See contrada_gente.gd and contrada_storie.gd; enemies and places are in
# campi_vita.gd.
const Beast = preload("res://branco.gd")
const Foe = preload("res://valbruma_foe.gd")
const FEAR := ["Sotto il tavolo! È lungo, ci stiamo tutti!","Tilde! Lascia la torta! No, portala!","I forconi! Quelli buoni!","Nessuno tocchi l’arrosto!"]
const SPOTS := {
	"cucina":[Vector2(138.,-19.8),1.2,false],"tavolo":[Vector2(145.8,-15.4),.4,false],"tavolo due":[Vector2(149.,-19.),-2.4,false],"tavolo tre":[Vector2(142.4,-17.2),.6,false],"banco":[Vector2(137.8,-15.),-2.,false],
	"porta ponente":[Vector2(130.6,-19.),-1.5,false],"porta sud":[Vector2(140.6,-5.6),0.,false],"porta nord":[Vector2(143.4,-28.4),3.1,false],
	"conta":[Vector2(151.,-22.4),2.6,false],"cippo":[Vector2(133.6,-22.6),-2.4,false],"cippo due":[Vector2(130.,-23.8),1.2,false],"campana":[Vector2(145.4,-10.),.6,false],"madia":[Vector2(142.2,-24.4),-2.,false],
	"casa norma":[Vector2(138.4,-23.9),0.,true],"casa dina":[Vector2(147.8,-23.9),0.,true],"casa guardie":[Vector2(152.2,-14.8),0.,true],"casa fratelli":[Vector2(147.5,-9.3),0.,true],"casa remigia":[Vector2(135.8,-13.7),0.,true],
	"mensa":[Vector2(74.6,-13.),2.8,false],"sentiero":[Vector2(116.,1.6),1.4,false],
}
const CORNERS := [Vector2(141.,-7.6),Vector2(141.8,-11.4),Vector2(140.4,-15.),Vector2(139.6,-21.8),Vector2(135.4,-17.6),Vector2(143.4,-24.6),Vector2(147.6,-13.),Vector2(151.4,-17.8),Vector2(150.6,-20.4),Vector2(133.2,-19.4),Vector2(145.6,-24.4),Vector2(143.6,-13.6)]
const FOLK := {
	"dina":["Dina","Sta ancora contando","mira",Color(.6,.5,.7),Color("dcd6ce"),.94,[[7.,"conta"],[12.,"tavolo"],[14.,"conta"],[19.5,"tavolo due"],[21.5,"casa dina"]]],
	"primo":["Primo","Metà del campo è sua","smith",Color(.65,.35,.25),Color("8a7a6a"),1.04,[[6.5,"cippo"],[12.,"tavolo tre"],[14.,"cippo"],[19.5,"tavolo tre"],[21.5,"casa fratelli"]]],
	"secondo":["Secondo","L’altra metà","smith",Color(.3,.45,.6),Color("8a7a6a"),1.03,[[6.5,"cippo due"],[12.,"tavolo due"],[14.,"cippo due"],[19.5,"tavolo"],[22.,"casa fratelli"]]],
	"norma":["Norma","Cucina per chi c’è","mira",Color(.85,.55,.3),Color("5a3a28"),1.04,[[5.5,"cucina"],[22.5,"casa norma"]]],
	"pasquale":["Pasquale","Suonava il mezzogiorno","smith",Color(.7,.65,.45),Color("c8c0b4"),.97,[[8.,"campana"],[12.,"tavolo tre"],[14.5,"campana"],[21.,"casa dina"]]],
	"ettore":["Ettore","Guardia, forcone lucido","smith",Color(.45,.4,.35),Color("3a2a20"),1.08,[[6.,"porta ponente"],[13.,"cucina"],[14.,"porta ponente"],[21.,"porta sud"],[3.,"casa guardie"]]],
	"iride":["Iride","Guardia, mangia sempre","mira",Color(.4,.5,.4),Color("a8582a"),1.05,[[7.,"porta sud"],[12.,"cucina"],[13.,"porta nord"],[20.,"porta ponente"],[2.,"casa guardie"]]],
	"remigia":["Remigia","Semi, tonici, pettegolezzi","mira",Color(.75,.4,.5),Color("6a5a50"),1.,[[8.,"banco"],[13.,"tavolo"],[14.5,"banco"],[21.,"casa remigia"]]],
	"tilde":["Tilde","Sei anni, cerca la fine del campo","mira",Color(.8,.75,.4),Color("9a6a3a"),.68,[[8.,"madia"],[12.,"tavolo due"],[14.,"madia"],[20.,"casa norma"]]],
	"lello":["Lello","Impastava per Crispino","smith",Color(.8,.78,.7),Color("4a3a2e"),1.04,[[6.,"madia"],[12.,"tavolo"],[14.5,"cucina"],[21.5,"casa remigia"]]],
	"gino":["Gino","Otto anni, da sessantadue","smith",Color(.5,.6,.75),Color("7a4a2a"),.72,[[7.,"conta"],[12.,"tavolo due"],[14.,"campana"],[20.,"casa dina"]]],
	"viandante":["Un uomo con un piatto vuoto","Cerca chi glielo riempiva","smith",Color(.5,.5,.55),Color("7a726a"),1.,[[0.,"sentiero"]]],
}
const GUARDS := ["ettore","iride"]
const THERE := {"lello":"calm","gino":"+gino_tana","viandante":"@viandante"}
const CALLED := [["lello","built day","mensa"]]
const MEET := {"dina":"conta","primo":"cippo","secondo":"cippo due","norma":"cucina","pasquale":"campana","ettore":"porta ponente","iride":"porta sud","remigia":"banco","tilde":"madia"}
const SERVICES := {
	"norma":[["rest"]],
	"remigia":[["tonic",12],["brew"]],
	"pasquale":[["gift",30,"Pasquale fruga sotto la panca e tira fuori un fagotto avvolto in una tovaglia.\n\n«Trent’anni fa un viaggiatore ha mangiato qui e non aveva di che pagare. Ha lasciato questo in pegno. Ha detto: torno a mezzogiorno.» Guarda il sole. «Mezzogiorno è passato un po’ di volte. Prendilo tu, che almeno sei puntuale.»"]],
	"viandante":[["alms"]],
}
const HELLO := {
	"dina":["«…ventidue milioni e sei. Aspetta. Ventidue milioni e sette.» Sorride. «Dimmi, dimmi. Conto anche mentre parlo.»","«Hai guardato dietro il fienile? Anch’io. Si guarda sempre dietro il fienile.»"],
	"primo":["«Da qui a lì è mio. Quel sasso lo dice chiaro. Lo diceva anche ieri, ma da un’altra parte.»","«Con mio fratello ci parliamo benissimo. Io dico una cosa, lui ne dice un’altra.»"],
	"secondo":["«Primo si chiama Primo perché è nato prima. Di nove minuti. Me li fa pesare da cinquant’anni.»","«Il mio grano è uguale al suo. Però il mio è meglio.»"],
	"norma":["«Quanti siamo oggi? Diciotto? Cucino per venti. C’è sempre qualcuno che arriva, e uno che ne mangia due.»","«Hai mangiato? Hai mangiato bene? Allora non hai mangiato.»"],
	"pasquale":["«La campana ha perso il batacchio. Da allora il mezzogiorno arriva quando gli pare.»","«Quando suonavo io, si fermavano anche i buoi. Uno si metteva il tovagliolo.»"],
	"ettore":["«Il forcone lo lucido ogni sera. Se dev’essere brutto per qualcuno, che almeno sia pulito.»","«Da ponente viene odore di pane. Non annusare. Lo so che è difficile.»"],
	"iride":["«Faccio la guardia e mangio.» Mastica. «Se dormissi anche, sarei al completo.»","«Mio cugino ha comprato il pane di Crispino. È contento. Non l’ho mai visto così contento, né così magro.»"],
	"remigia":["«Lo sai di Primo? Lo sai di Secondo? E di Dina? No? Compra un tonico, che ci vuole tempo.»","«I semi li vendo a chi ha pazienza. A te do il tonico.»"],
	"tilde":["«Se vai sempre dritto, il campo finisce. L’ha detto il nonno. Io sono andata dritta fino a merenda.»","«Ho dato un nome a ogni spiga. Questa è Carla. Anche questa.»"],
	"lello":["«Impastavo aria. Sai che ci vuole più forza che con la farina? Non ti lascia niente sulle mani.»","«Ieri ho bruciato una pagnotta. Una vera. Ho pianto dalla gioia, Norma pensava per il fumo.»"],
	"gino":["«Ho vinto io. Lo dico a tutti: sessantadue anni. È un record.»","«Dina dice che adesso tocca a me contare. Però lei si nasconde dietro la sedia e ride.»"],
	"viandante":["«Mia moglie metteva sempre un po’ di più. Io dicevo: basta così. Che sciocco.»"],
}
const SHORT := ["tilde","gino","viandante"]
const TRADE := {"warlock":"«Il tuo socio mangia? No, è per il numero di piatti.»","ladro":"«Le posate le contiamo dopo. Non è per te. Un po’ sì.»","bardo":"«Una canzone a tavola vale il pranzo. Due, ti chiediamo di masticare.»","ranger":"«Le quaglie nel grano le vedi? Fai finta di no. Sono di famiglia.»","negromante":"«I tuoi siedono in fondo. E si puliscono i piedi.»","druido":"«Il grano si è voltato, quando sei passato. Di solito lo fa solo col sole.»","chierico":"«Benedici la tavola, ma in fretta. La minestra non è devota.»","emomante":"«Il sanguinaccio è finito. Mi dispiace, l’avevo fatto pensando a gente come te.»"}
const ORIGIN := ["«Sei del mulino? Allora la farina di Berta la conosci. Quella sì che fa i buchi giusti.»","«Un elfo a tavola! Mangi l’insalata o ci parli?»","«Per te c’è lo sgabello alto. Non guardarmi così, è il più comodo.»","«Il piatto non si lecca. Va bene, si lecca. Ma dopo gli altri.»","«Per i morvani apparecchiamo lo stesso. Il piatto vuoto fa tristezza anche a chi non mangia.»"]
const CAMP := [
	"«A ponente, prima delle pietre, c’è il forno di Crispino. Pane bello, dorato, leggero. Lo tagli e dentro c’è solo il buco. Lo mangi e non hai più fame. Mai più. Mio cognato non ha fame da marzo. L’abbiamo messo in un cassetto, col vento vola.»",
	"«I forni sono spenti. Stanotte una casa intera si è alzata a fare la pasta.»",
	"«Oggi a tavola si litigava per l’ultima fetta. Che meraviglia.»",
	"«Dove c’era il forno Lello ha aperto una mensa. Chi passa si siede. Se non ha fame, aspetta.»",
	"«Odore di pane. Non quello nostro. L’altro.»",
]
const NEWS := [
	["+gino_tana","«Dina ha smesso di contare. La prima notte non ha dormito: troppo silenzio.»"],
	["+dina_nascosta","«Nel campo grande, la sera, si sentono due bambini che ridono. Norma lascia fuori due fette di torta. Al mattino il piatto è pulito. Lavato, proprio.»"],
	["+un_campo","«Primo e Secondo hanno un campo solo. Litigano lo stesso, ma dalla stessa parte.»"],
	["+cippo_panca","«Il cippo adesso fa da panca. Ci si siedono in due, schiena contro schiena. È un inizio.»"],
	["pineta.free","«Dalla Pineta sono arrivati tavoli nuovi. Di legno giovane, onesto. Ti ci siedi e ti alzi con la stessa età.»"],
	["piana.free","«A Nonaspiga il decimo sacco se lo tengono. Ce ne hanno mandato uno. Per abitudine, dicono.»"],
	["#1","«Berta ha di nuovo la sua farina. Si riconosce dal pane: pesa.»"],
]
const BARKS := [
	["tilde","@tilde",["Ancora un campo e torno."]],
	["tilde","",["Carla! Ah no, è Carla.","La fine è di là, credo."]],
	["*","@odore",["Non annusate!","Tappatevi il naso col pane. Quello nostro.","Chiudete le finestre!"]],
	["guards","again",["Fumo a ponente.","Hanno riacceso. Tenetevi la fame."]],
	["guards","",["Tutto tranquillo. C’è del formaggio?","Una cornacchia. Fa finta di niente.","Chi va là? Hai mangiato?"]],
	["*","night",["Sparecchio io.","Buonanotte. Resta della torta."]],
	["*","built",["Lello ha dato da mangiare a una compagnia intera!","Oggi alla mensa c’era il bis."]],
	["*","free",["Ho fame!","Passa il pane. Quello che pesa."]],
	["*","",["C’è posto, siediti.","Chi ha preso il mio cucchiaio?","Ancora un po’? Ancora un po’.","Primo, il sale! Secondo, il sale!"]],
]

const STORIES := {
	"nascondino":{"title":"Tana per Gino","icon":"eye","tint":"b0a0d0","giver":"dina",
		"offer":"Dina ha la fronte appoggiata a un palo e gli occhi chiusi.\n\n«Ventidue milioni… uffa, ho perso il segno.» Si volta. Avrà settant’anni. «Giochiamo a nascondino. Io conto, Gino si nasconde. Avevamo otto anni.»\n\nAspetti che rida. Non ride.\n\n«L’hanno cercato tutti, per un mese. Poi hanno smesso. Io no: chi conta non può smettere finché non trova.» Ti guarda. «Le ginocchia non mi portano più nel grano alto. Dai un’occhiata tu? È piccolo. Ha una maglia azzurra.»",
		"yes":"Cerco Gino","steps":[
			{"help":"Un bambino che si nasconde bene lascia comunque qualcosa. Cerca nei campi, verso la strada e verso ponente.","travel":"Cerca dove si è nascosto Gino",
				"seek":[[Vector2(124.,-12.),"Osserva","Un torsolo di mela, fresco • I denti sono da latte"],[Vector2(116.,-24.),"Osserva","L’erba schiacciata, tonda, grande come un bambino accucciato • È ancora tiepida"],[Vector2(128.,2.),"Osserva","Una maglia azzurra ha lasciato un filo su una spiga • Il filo è nuovo. La spiga ha sessantadue anni"]],
				"won":"Sta ancora giocando • E per lui è passato forse un quarto d’ora"},
			{"help":"Qualcun altro lo tiene nascosto: nel grano c’è chi non vuole che un gioco finisca. Conta ad alta voce, e uscirà.","travel":"Conta fino a dieci",
				"at":Vector2(114.,-30.),"from":Vector2(117.,-27.),"verb":"«…otto, nove, dieci!»","call":"Il grano si apre • «Non vale. Si conta fino a sempre.»","pitch":.7,
				"fight":[[[Foe.ECHO,Vector2.ZERO,"Il Nascondiglio",Beast.WEEPER,1]]],"won":"Il grano torna a essere grano • Una voce, vicinissima: «Mi vedi?» • «Un po’» rispondi"},
			{"help":"Gino non esce: aspetta che lo trovi chi conta. Dina deve decidere come finisce il gioco.","who":"dina",
				"say":"«È lì?» chiede Dina. Si liscia la gonna, si sistema i capelli bianchi. «E com’è?»\n\n«Otto anni» dici.\n\nLei si siede. Resta zitta per un numero che non dice.\n\n«Se grido “tana per Gino” esce» mormora. «E trova una vecchia. Oppure…» Guarda il grano alto, le sue ginocchia, il grano. «Oppure per una volta potrei nascondermi io. Lui è bravo. Sessantadue anni! Mi troverebbe un posto accanto.»",
				"choices":[{"row":"«Gridalo. Ti sta aspettando»","fx":{"mark":["gino_tana"],"love":7,"fame":1},"then":"«TANA PER GINO!»\n\nLa sentono fino al mulino.\n\nDal grano esce un bambino con la maglia azzurra e una mela in tasca. Guarda Dina. La guarda bene.\n\n«Ci hai messo un sacco» dice.\n\n«Ti eri nascosto bene.»\n\n«Lo so.» Le prende la mano. Poi, preoccupato: «Però adesso tocca a me contare, vero?»"},
					{"row":"«Vai a nasconderti, Dina»","fx":{"mark":["dina_nascosta"],"love":7,"find":true},"then":"Dina si toglie le scarpe. Le mette in fila, accanto al palo.\n\nEntra nel grano piano, tenendosi la gonna. Dopo tre passi le ginocchia non le fanno più male. Dopo dieci il grano è più alto di lei. Dopo venti ride, con una voce che non le conoscevi.\n\nPoi due voci dicono «ssst», insieme.\n\nAl palo non conta più nessuno. Il gioco, finalmente, è pari."}]},
			{"help":"Pasquale ti fa segno dalla campana.","who":"pasquale",
				"say":[["+gino_tana","«Gino era mio fratello» dice Pasquale. «Più piccolo di due anni.» Lo guarda correre attorno al tavolo. «Adesso di sessantaquattro.»\n\nSi asciuga la faccia con tutte e due le mani. «Mi ha chiesto se mamma è arrabbiata. Gli ho detto: no. Dice che la cena è pronta.»"],"«Le scarpe le ho lasciate lì, accanto al palo» dice Pasquale. «Gino era mio fratello. Dina doveva diventare mia cognata, l’avevano deciso a otto anni.»\n\nSorride di sbieco. «Si vede che era deciso.»"],
				"yes":"Che bel gioco","end":[60,5,9,true]},
		]},
	"forno":{"title":"Il pane che non pesa","icon":"mortar-pestle","tint":"c0983a","giver":"ettore",
		"offer":[["held","Ettore ti mostra una pagnotta. Dorata, perfetta. La lascia andare, e la pagnotta scende piano, come una piuma.\n\n«Crispino. Faceva il fornaio nel borgo, e bruciava tutto. Poi è tornato con questo. Dentro c’è un buco, e nel buco non c’è niente. Ma niente davvero: ti mangia la fame.»\n\n«La gente lo compra perché costa poco e basta per sempre. Poi smette di cucinare. Poi di sedersi a tavola. Poi di pesare.»\n\nSi volta verso la tavola lunga. Ci sono dodici sedie vuote. «Quelle erano di chi è contento.»"],"«Il fumo non c’è più» dice Ettore. «Stanotte mio cognato ha bussato. Voleva della pasta. Alle tre.» Gli brillano gli occhi. «Sei stato tu? Allora stasera ti siedi in capotavola.»"],
		"yes":"Vado a chiudere il forno","steps":[
			{"help":"Dal sentiero delle pietre si vede il forno senza essere visti.","travel":"Osserva il forno da lontano","skip":"calm",
				"read":[Vector2(87.,-10.),"Osserva"],"head":"Il forno di Crispino",
				"say":"Tre forni a cupola, grandi come capanne, e uno spiazzo bianco di farina. La farina non è farina: non lascia impronte.\n\nCrispino infila la pala fino in fondo, e per tirarla fuori si appoggia col piede: in quel momento non può fare altro. Quando scuote il grembiule, invece, la nuvola prende tutti quelli attorno, tranne chi gli sta addosso.\n\nI garzoni guardano il pane passare. Non è vero che non hanno fame. È che nessuno li ha mai chiamati a tavola.",
				"yes":"Ho visto abbastanza","fx":{"reveal":[Vector2(72,-21),30.]}},
			{"help":[["+batacchio","Hai il batacchio della campana del mezzogiorno. Portalo al margine del forno e suonalo forte: i garzoni non sentono quella campana da anni."],"Tre strade: batti Crispino; spegni i tre forni, e metà dei suoi si ricorderà di avere fame; oppure chiamali a pranzo. La campana di Pasquale ha perso il batacchio nei campi, verso il fiume, il giorno che è passato il carro di Crispino."],
				"travel":"Chiudi il forno a modo tuo","skip":"calm",
				"ways":[[Vector2(130.,17.),"Raccogli il batacchio","-batacchio",{"mark":["batacchio"],"sound":"coins"},"Un batacchio di ferro, grosso come un braccio • Appena lo tocchi ti viene in mente tua nonna"],
					[Vector2(84.,-13.),"Suona il mezzogiorno","+batacchio",{"free":"a_tavola","mark":["crispino_seduto"],"sound":"bell","pitch":.8},"Un colpo sulla vecchia ruota di ferro appoggiata al muretto. Poi un altro. Dodici.\n\nNel forno si ferma tutto.\n\nUn garzone alza la testa. «È mezzogiorno» dice, con una voce che non usava da tempo. Posa la pala. Un altro si toglie il grembiule e lo piega.\n\nVanno. In fila, coi capelli bianchi di farina, come bambini chiamati dalla finestra.\n\nCrispino resta solo davanti a trecento pagnotte. Ne spezza una. Guarda il buco.\n\nTi passa accanto senza vederti. «Ce n’è anche per me?» chiede. Non a te. A tavola gli fanno posto, un po’ stretti."]],
				"won":"Il forno si raffredda • Torna da Ettore"},
			{"help":"A Tavolalunga hanno tirato fuori le sedie. Tutte. Ettore è alla porta di ponente.","who":"ettore",
				"say":[["+a_tavola","«Sono arrivati in fila» dice Ettore. «Con le mani lavate. Io avevo il forcone pronto, e Norma mi fa: cretino, porta le sedie.» Guarda in fondo alla tavola. «Quello che piange nella minestra è Crispino.»"],["+affamati","«Ne sono arrivati quattro, senza grembiule» dice Ettore. «Uno ha mangiato undici piatti. Norma l’ha baciato in fronte.»"],"«Crispino, quando è caduto, non ha fatto rumore» dice Ettore. «Era tutto crosta. Sai cosa c’era dentro? Una ricetta. Di sua madre. Norma la sta provando.»"],
				"yes":"E i contenti?","then":"Arrivano dalle case, a uno a uno, tenendosi agli stipiti per non volare. Magri, sorridenti, leggeri.\n\nPoi il primo smette di sorridere. Si tocca la pancia. «Ho fame» dice, spaventato. E un altro: «Ho fame!» E un altro.\n\nNorma batte il mestolo sulla pentola. Quella sera la tavola lunga non basta: ne aggiungono una porta, due assi e un carretto.","bye":"Passatemi il pane","end":[70,5,10,true]},
		]},
	"confine":{"title":"Il sasso che cammina","icon":"scale-balance","tint":"9a8a5a","giver":"primo",
		"offer":"Primo e Secondo stanno ai due lati di un cippo di pietra. Si danno le spalle.\n\n«Mio fratello sposta il confine» dice Primo. «Di notte. Un passo al giorno.»\n\n«È lui che lo sposta» dice Secondo, senza voltarsi.\n\n«Nostro padre l’ha piantato in mezzo. In mezzo! E adesso guarda.» Il cippo è storto, e dietro ha una scia nella terra smossa, lunga, che viene dal campo.\n\n«L’ultima volta che ho parlato con lui era al funerale di papà» aggiunge Primo. «Gli ho detto: spostati.»",
		"yes":"Scopro chi lo sposta","steps":[
			{"help":"La scia del cippo viene da qualche parte. Seguila all’indietro, verso ponente.","travel":"Segui la scia del cippo",
				"seek":[[Vector2(125.,-20.),"Osserva","La scia curva attorno a un nido di quaglie • Un ladro di terra non si sarebbe spostato"],[Vector2(118.,-28.),"Osserva","Qui il cippo si è fermato una notte intera • Due impronte di stivale, vecchie, tutte e due di loro padre"],[Vector2(108.,-26.),"Osserva","Il buco dove stava • Nel fondo, una riga incisa: «Finché non si parlano, non mi fermo»"]],
				"won":"Non lo sposta nessuno dei due • Il sasso cerca di uscire di casa"},
			{"help":"Di notte il cippo cammina, ma qualcosa gli cammina dietro e tiene la riga. Aspettalo al vecchio buco.","travel":"Aspetta al vecchio confine",
				"at":Vector2(108.,-24.),"from":Vector2(111.,-22.),"verb":"Cancella la riga","call":"Dal solco si alza chi misura • «Di qua. Di là. Di qua. Di là.»","pitch":.6,
				"fight":[[[Foe.HEAD,Vector2.ZERO,"Il Geometra",Beast.TURNED,1],[Foe.BURIED,Vector2(2.4,1.),"Paletto"]]],"won":"Il Geometra si piega in due, esattamente a metà • La riga nella terra non c’è più"},
			{"help":"Il cippo è fermo, per ora. Primo e Secondo aspettano che tu dica di chi è la colpa.","who":"primo",
				"say":"Racconti della riga in fondo al buco. «Finché non si parlano.»\n\nI due fratelli guardano il sasso. Poi, per sbaglio, si guardano.\n\n«È la calligrafia di papà» dice Secondo.\n\n«Scriveva male» dice Primo.\n\nÈ la loro prima conversazione in undici anni. Durerà poco, se non fai qualcosa.",
				"choices":[{"row":"Togli il cippo: un campo solo","fx":{"mark":["un_campo"],"love":7,"fame":1},"then":"Lo sollevate in tre. Pesa meno di quanto sembrava: sotto era vuoto, e nel vuoto c’è un cucchiaio di legno, con due nomi incisi sul manico.\n\n«Mangiavamo con lo stesso» dice Secondo.\n\n«Tu ne prendevi di più» dice Primo.\n\nLitigano fino a sera. Dallo stesso lato del campo."},
					{"row":"Coricalo: ci si fa una panca","fx":{"mark":["cippo_panca"],"love":6,"tonics":1},"then":"Coricato, il cippo è lungo giusto per due. Primo si siede a destra. Secondo si siede a sinistra. Si danno le spalle.\n\n«Comodo» dice uno.\n\n«Un po’ duro» dice l’altro.\n\nIl sasso, sotto di loro, fa un sospiro lungo e affonda di un dito. Non si muoverà più."}]},
			{"help":"Norma ha visto tutto dalla finestra e ti aspetta con un piatto.","who":"norma",
				"say":[["+un_campo","«Hanno chiesto due posti vicini» dice Norma. «Poi Primo ha detto: non troppo vicini. Poi Secondo gli ha passato il sale.»\n\nTi riempie il piatto fino all’orlo. «Undici anni che gli tengo il sale in mezzo. Undici!»"],"«Schiena contro schiena» dice Norma. «Come da piccoli, quando facevano la guardia alle marmellate.»\n\nTi serve due volte senza chiedere. «Da lì a voltarsi manca poco. Io ho pazienza. Ho cresciuto dei maiali.»"],
				"yes":"Il sale, per favore","end":[50,3,8,true]},
		]},
	"ritorno_campi":{"title":"Odore di pane","icon":"mortar-pestle","tint":"a03a2a","giver":"","forced":true,
		"steps":[{"help":"Hanno riacceso il forno di Crispino. Spegnilo prima che a Tavolalunga avanzino le sedie.","travel":"Riprendi il forno","ways":[],"won":""}]},
}
