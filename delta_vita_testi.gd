extends RefCounted

# The people of Tornacqua, in the delta, and the stories they give. See
# contrada_gente.gd and contrada_storie.gd; enemies and places are in
# delta_vita.gd.
const Beast = preload("res://branco.gd")
const Foe = preload("res://valbruma_foe.gd")
const FEAR := ["All’asciutto! Tutti all’asciutto!","Teo! Fuori dall’acqua!","I rastrelli! Prendete i rastrelli!","Non voltate le spalle al fiume!"]
const SPOTS := {
	"cucina":[Vector2(-280.6,102.4),2.2,false],"tavolo":[Vector2(-275.2,102.6),-2.6,false],"tavolo due":[Vector2(-272.6,100.6),-2.,false],"banco":[Vector2(-283.6,95.4),1.4,false],
	"porta levante":[Vector2(-263.4,95.6),1.5,false],"porta ponente":[Vector2(-290.6,95.8),-1.5,false],"porta nord":[Vector2(-276.6,84.8),3.1,false],
	"rese":[Vector2(-271.4,93.6),-1.,false],"rese due":[Vector2(-269.4,96.4),-1.4,false],"barca":[Vector2(-286.4,99.8),1.6,false],"reti":[Vector2(-278.8,91.4),.2,false],"pontile":[Vector2(-275.4,88.8),3.1,false],
	"candele":[Vector2(-272.2,90.6),-2.6,false],
	"casa ginevra":[Vector2(-282.1,90.7),0.,true],"casa sira":[Vector2(-273.0,91.1),0.,true],"casa oddo":[Vector2(-269.6,103.6),0.,true],"casa guardie":[Vector2(-277.7,105.4),0.,true],"casa lea":[Vector2(-285.5,103.0),0.,true],
	"chiusa":[Vector2(-226.,96.),1.,false],"sentiero":[Vector2(-272.,57.6),1.6,false],
}
const CORNERS := [Vector2(-278.0,94.8),Vector2(-274.2,96.8),Vector2(-280.4,98.6),Vector2(-283.6,101.4),Vector2(-276.8,99.8),Vector2(-270.8,102.8),Vector2(-267.2,98.6),Vector2(-287.0,95.6),Vector2(-280.6,88.2),Vector2(-274.4,92.2),Vector2(-267.2,94.2),Vector2(-284.2,92.6),Vector2(-277.4,105.2)]
const FOLK := {
	"ginevra":["Ginevra","Conta le scarpe di suo figlio","mira",Color(.45,.62,.7),Color("4a3024"),1.03,[[7.,"reti"],[12.5,"tavolo"],[14.,"reti"],[20.,"tavolo due"],[22.,"casa ginevra"]]],
	"teo":["Teo","Otto anni, pesca cose","smith",Color(.8,.65,.35),Color("5a3a24"),.72,[[8.,"pontile"],[12.5,"tavolo due"],[14.,"pontile"],[20.,"casa ginevra"]]],
	"sira":["Sira","Centodue anni, non ha fretta","mira",Color(.7,.6,.75),Color("e8e4de"),.93,[[8.,"candele"],[13.,"tavolo"],[15.,"candele"],[22.5,"casa sira"]]],
	"oddo":["Oddo","Registro delle cose rese","smith",Color(.5,.5,.45),Color("9a9088"),1.02,[[7.,"rese"],[13.,"tavolo due"],[14.5,"rese"],[21.,"casa oddo"]]],
	"lea":["Lea","Cucina quello che arriva","mira",Color(.85,.5,.35),Color("6a3a24"),1.02,[[5.5,"cucina"],[22.5,"casa lea"]]],
	"marzio":["Marzio","Guardia, rastrello lungo","smith",Color(.4,.5,.55),Color("2a2622"),1.06,[[6.,"porta levante"],[13.,"cucina"],[14.,"porta nord"],[21.,"porta levante"],[3.,"casa guardie"]]],
	"morena":["Morena","Guardia, nuota meglio di te","mira",Color(.35,.45,.5),Color("1e1a1c"),1.06,[[7.,"porta ponente"],[12.,"cucina"],[13.,"porta ponente"],[20.,"porta nord"],[2.,"casa guardie"]]],
	"nico":["Nico","Fa barche con quello che trova","smith",Color(.6,.45,.35),Color("7a5a3a"),1.04,[[7.,"barca"],[12.5,"tavolo"],[14.,"barca"],[20.5,"tavolo"],[23.,"casa oddo"]]],
	"pina":["Pina","Vende cose già bagnate","mira",Color(.75,.7,.4),Color("8a4a2a"),1.,[[8.,"banco"],[13.,"rese due"],[14.5,"banco"],[21.,"casa lea"]]],
	"learco":["Learco","Tirava le reti","smith",Color(.45,.42,.5),Color("4a4440"),1.05,[[7.,"rese due"],[12.5,"cucina"],[15.,"reti"],[21.5,"casa oddo"]]],
	"viandante":["Una donna che guarda l’acqua","Ha perso una cosa a monte","mira",Color(.55,.6,.7),Color("8a7a70"),1.,[[0.,"sentiero"]]],
}
const GUARDS := ["marzio","morena"]
const THERE := {"learco":"calm","sira":"-sira_andata","viandante":"@viandante"}
const CALLED := [["learco","built day","chiusa"]]
const MEET := {"ginevra":"reti","teo":"pontile","sira":"candele","oddo":"rese","lea":"cucina","marzio":"porta levante","morena":"porta ponente","nico":"barca","pina":"banco"}
const SERVICES := {
	"lea":[["rest"]],
	"pina":[["tonic",12],["brew"]],
	"oddo":[["gift",30,"Oddo sfoglia il registro all’indietro, poi in avanti, poi si ferma su una pagina ancora bianca.\n\n«Questa è arrivata a primavera. Non sapevo di chi fosse. Poi sei arrivato tu.» Prende una scatola dallo scaffale più alto. «Non l’hai ancora persa, per questo non ti manca. Firma qui.»"]],
	"viandante":[["alms"]],
}
const HELLO := {
	"ginevra":["«Una, due. Tutte e due ai piedi.» Alza gli occhi. «Scusa. È un’abitudine, da ieri.»","«Le reti le rammendo per pescare pesci. Lo dico perché, qui vicino, c’è chi pesca altro.»"],
	"teo":["«Ieri ho preso una teiera! Lo so che non si mangia. Però è mia finché non viene uno a dire che è sua.»","«Lo sai che il fiume restituisce tutto? Anche i sassi. Però ci mette tanto, perché sono timidi.»"],
	"sira":["«Centodue. Gli altri sono morti tutti. Che maleducati.»","«Una candela sul pontile, tutte le sere. Non è per devozione, è per educazione.»"],
	"oddo":["«Persa una cosa? Quando? Dove? Di che umore eri?» Scrive. «L’umore conta. Le cose perse per rabbia arrivano prima.»","«Trecento ombrelli. Nessuno viene mai a prenderli. Piove, se ne comprano un altro, perdono anche quello.»"],
	"lea":["«Oggi zuppa. Ieri zuppa. Ma ieri è arrivata una cassa di limoni, e allora zuppa allegra.»","«Mangia. Se ci trovi un bottone è di Oddo, gli serve per il registro.»"],
	"marzio":["«Col rastrello tiro su una culla o tengo giù un annegato. Cambia solo il verso.»","«L’acqua è bassa. Non è la stagione. È quello là.» Indica levante."],
	"morena":["«Se cadi, non agitarti. Tanto arrivi qui.»","«Nuoto fino alla Vedetta e ritorno, tutte le mattine. Il ritorno è più lungo. C’è sempre qualcuno che mi tiene per i piedi.»"],
	"nico":["«Questa prua era di un armadio. Questa poppa era di una chiesa. Galleggia e fa anche un po’ miracoli.»","«Il legno che ha già viaggiato non ha paura. È quello nuovo, che affonda.»"],
	"pina":["«Tutto bagnato, tutto a metà prezzo. Asciutto te lo faccio pagare intero.»","«I tonici no, quelli sono miei. Il tappo tiene. Quasi sempre.»"],
	"learco":["«Tiravo le reti. Una volta è venuta su la culla di mio figlio. Vuota, eh, lui ha trent’anni. Ma quel giorno ho smesso di vendere.»","«Oddo mi fa scrivere “reso” sul registro. L’ho scritto duecento volte. Mi piace ogni volta.»"],
	"viandante":["«Sai com’è fatta la voce di uno, quando l’hai persa? No, eh. Neanch’io. Per questo guardo tutto.»"],
}
const SHORT := ["teo","viandante"]
const TRADE := {"warlock":"«Hai firmato qualcosa vicino all’acqua? Perché mi è arrivato un foglio che ti somiglia.»","ladro":"«Quello che rubi, prima o poi lo perdi. E quando lo perdi, arriva qui. Io aspetto.»","bardo":"«È arrivato un liuto senza corde. Suona lo stesso, se piove.»","ranger":"«Cerchi tracce in un delta? Auguri. Qui le orme si leggono nell’acqua, ma a testa in giù.»","negromante":"«I tuoi, se li mandi a prendere le loro cose, falli mettere in fila.»","druido":"«L’acqua ti ha fatto posto, passando. A me schizza.»","chierico":"«Benedici il pontile, se hai un minuto. L’ultima benedizione è scesa a valle.»","emomante":"«Di sangue l’acqua ne riporta, sì. Non so mai a chi intestarlo.»"}
const ORIGIN := ["«Dal mulino di Berta ci arriva sempre un cucchiaio di legno al mese. Diglielo, che li ho messi da parte.»","«Un elfo. Voi non perdete mai niente, vero? Beato te. O povero te, non so.»","«Dalla montagna scendono sassi con delle scritte. Sono della tua gente? Pesano.»","«Se ti scrolli, fallo di là. Ho appena asciugato i libri.»","«Morvano. Ho una bara, di là, senza nessuno dentro. Per caso è tua?»"]
const CAMP := [
	"«Il fiume passa prima dalle Reti, a levante. Osvaldo Tramaglio l’ha chiuso. Quello che la gente perde a monte lo ferma lui, e glielo rivende. Una donna ha ricomprato la fede di suo marito. Il marito era attaccato, e per quello ha chiesto un extra.»",
	"«Le reti sono tagliate. Stamattina sono arrivate undici scarpe e una porta. Una porta! Era un anno che non si vedeva una porta.»",
	"«L’acqua è tornata alta. Oddo ha finito l’inchiostro.»",
	"«Alle Reti adesso c’è un traghetto. Learco ti porta di là e non vuole niente. Se insisti, si offende.»",
	"«L’acqua cala. Di colpo, come l’altra volta. Hanno rimesso le reti.»",
]
const NEWS := [
	["+scarpa_finta","«Teo gira con una scarpa sola. L’altra l’ha data al fiume lui, per scherzo. Il fiume, zitto, se l’è tenuta.»"],
	["+teo_nuota","«Hai visto Teo? Nuota come una lontra. Come una lontra sgraziata. Ma nuota.»"],
	["+sira_andata","«La sera, sul pontile, la candela la accendiamo a turno. La barca non è più venuta. Aveva fatto quello che doveva.»"],
	["+sira_resta","«Sira ha detto alla barca di ripassare tra un anno. A centotré, dice, ci pensa.»"],
	["selva.free","«Dalla selva scendevano pezzi di carbone. Adesso scendono foglie. È un altro mangiare.»"],
	["palude.+ventiquattro","«Giù alla Bassa hanno ritrovato il loro barcaiolo. Le barche tornano. Bisogna solo lasciargli la luce.»"],
	["sale.free","«Dal sale non arriva più niente di bianco. Meglio così, scricchiolava.»"],
	["#6","«Fausto ha riacceso le tre lanterne. Da allora le cose arrivano più tranquille.»"],
]
const BARKS := [
	["teo","@teo",["Tirami su, ombrello."]],
	["teo","",["Ho preso qualcosa! È un’alga.","Un’altra teiera!","Fiume, fiume, che mi porti?"]],
	["*","@piena",["Sugli argini!","Legate tutto, che scappa.","Senti come tira."]],
	["guards","again",["L’acqua cala. Non mi piace.","Reti. Le sento tirare."]],
	["guards","",["Una cassa a sinistra… no, un tronco.","Tutto scorre.","Chi galleggia? Fatti vedere!"]],
	["*","night",["Hai acceso la candela?","Buonanotte. Porta su le scarpe."]],
	["*","built",["Learco ha portato di là una mucca!","Oggi tre persone hanno ritrovato una cosa."]],
	["*","free",["Una porta! È arrivata una porta!","L’acqua è di nuovo alta, senti?"]],
	["*","",["Di chi è questo?","Asciugalo, prima di dirlo a Oddo.","Oggi scende poca roba.","Ne manca una, di queste."]],
]

const STORIES := {
	"scarpa":{"title":"La scarpa di domani","icon":"waves","tint":"6a9ab0","giver":"ginevra",
		"offer":"Ginevra ti mostra una scarpa da bambino. Fradicia, col fango nelle cuciture.\n\n«L’ha portata il fiume ieri sera. È di Teo. Guarda: il nodo gliel’ho fatto io, e qui c’è il segno del chiodo.»\n\nPoi ti indica Teo, sul pontile. Ha tutte e due le scarpe ai piedi. Quella destra ha lo stesso nodo e lo stesso segno.\n\n«Il fiume riporta quello che si è perso» dice piano. «Da un po’ di giorni lo riporta prima.»",
		"yes":"Vedo da dove arriva","steps":[
			{"help":"Se la scarpa è arrivata prima, sarà arrivato prima anche altro. Risali la strada verso i relitti e guarda che cosa ha lasciato l’acqua.","travel":"Cerca altre cose arrivate prima",
				"seek":[[Vector2(-258.,90.),"Osserva","Un giornale di bordo, bagnato • L’ultima pagina porta la data di dopodomani"],[Vector2(-244.,84.),"Osserva","Una mela morsa, ancora bianca • Il morso ha la forma dei denti di un bambino che ne ha perso uno"],[Vector2(-268.,66.),"Osserva","Una lenza spezzata, e piccole impronte che entrano nell’acqua • Non ce ne sono che escono • L’erba, sotto, non è ancora piegata"]],
				"won":"Domani, qui, qualcuno prenderà Teo per la lenza • Meglio incontrarlo oggi"},
			{"help":"Quello che domani tirerà la lenza è già in acqua e aspetta.","travel":"Tira la lenza",
				"at":Vector2(-270.,62.),"from":Vector2(-274.,58.),"verb":"Tira la lenza","call":"Dall’altra parte della lenza qualcuno tira • «Non sei tu. Dovevi essere più piccolo.»","pitch":.6,
				"fight":[[[Foe.HEAD,Vector2.ZERO,"Chi aspetta domani",Beast.DROWNED,1],[Foe.BLADE,Vector2(2.4,1.),"Annegato in anticipo",Beast.DROWNED]]],"won":"L’acqua si richiude • Ma la scarpa, in mano a Ginevra, è ancora bagnata"},
			{"help":"Il fiume ha già consegnato la scarpa. Vuole che il conto torni.","who":"ginevra",
				"say":"«È ancora bagnata» dice Ginevra. «L’ho messa accanto al fuoco. Non si asciuga.»\n\nOddo si gratta la testa. «Il fiume ha dato. Adesso aspetta di prendere. È un registro anche quello.»\n\nTeo vi ascolta, seduto sul pontile, dondolando i piedi sull’acqua. Tutti e due calzati.",
				"choices":[{"row":"Butta tu la scarpa di Teo. Vuota","fx":{"mark":["scarpa_finta"],"love":7},"then":"Gliela sfili dal piede. Teo ride, crede sia un gioco.\n\nLa scarpa galleggia, gira su sé stessa, va sotto. Nello stesso momento quella in mano a Ginevra si asciuga di colpo.\n\n«Reso» scrive Oddo. Poi ci pensa, e aggiunge: «pari».\n\nTeo adesso ha una scarpa sola. L’altra è di domani, ma gli sta."},
					{"row":"Insegna a Teo a nuotare. Adesso","fx":{"mark":["teo_nuota"],"love":6,"fame":1},"then":"L’acqua è gelata. Teo beve, tossisce, si aggrappa alle tue orecchie.\n\nVerso sera fa sei bracciate di fila. Alla settima perde una scarpa.\n\nVi guardate. La scarpa va giù, piano. Teo invece resta su.\n\n«Tutto qui?» dice."}]},
			{"help":"Ginevra ti aspetta con le reti in grembo.","who":"ginevra",
				"say":[["+scarpa_finta","«Una sola» conta Ginevra. «Una ai piedi e una a posto.» Ride per la prima volta. «Non pensavo che un fiume si potesse imbrogliare.»"],"«Ieri era domani» dice Ginevra. «Ha perso la scarpa, ed è tornato a casa a dirmelo.» Si asciuga gli occhi con la rete. «Aveva una fame.»"],
				"yes":"Buona pesca","end":[60,3,8,true]},
		]},
	"reti":{"title":"Il fiume chiuso","icon":"hand-coin","tint":"3f7f8a","giver":"marzio",
		"offer":[["held","Marzio pianta il rastrello nel fango.\n\n«Osvaldo Tramaglio. Prima pescava, come tutti. Una mattina nella rete gli è venuto su un cofanetto, e il giorno dopo è arrivato un tizio disperato a cercarlo. Gliel’ha venduto. Ha capito che rende più del pesce.»\n\n«Adesso ha tre reti da una riva all’altra. Lettere, anelli, gente. A una vedova ha chiesto venti corone per il marito, e altre dieci per gli stivali.»\n\n«Qui non arriva più niente. E chi ha perso qualcosa non sa più dove venire.»"],"«L’acqua è salita da sola, stanotte.» Marzio tocca il palo delle piene. «Alle Reti non c’è più nessuno. Sei stato tu, vero? Hai ancora un’alga sulla spalla.»"],
		"yes":"Riapro il fiume","steps":[
			{"help":"Dalla curva della strada si vedono le Reti senza essere visti.","travel":"Osserva le Reti da lontano","skip":"calm",
				"read":[Vector2(-238.,87.),"Osserva"],"head":"Le Reti",
				"say":"Una lingua di terra in mezzo all’acqua, pali, tre reti tese. Dentro le reti c’è di tutto: una sedia, un violino, qualcuno che dorme.\n\nOsvaldo cammina tra i pali con una pertica da traghetto. Quando la pianta nel fango con tutto il peso, ci mette un momento a tirarla via. Con la gomena, invece, spazza largo: o gli stai addosso, o molto lontano.\n\nAttacca un cartellino a ogni cosa. C’è scritto quanto costa. Mai di chi è.",
				"yes":"Ho visto abbastanza","fx":{"reveal":[Vector2(-222,98),32.]}},
			{"help":[["+manovella","Hai la manovella della vecchia chiusa. La chiusa è a monte delle Reti, vicino alle Secche: aprila, e il fiume passerà da un’altra parte."],"Tre strade: batti Osvaldo; taglia le tre reti, e metà dei suoi seguirà la corrente; oppure manda il fiume altrove. A monte c’è una vecchia chiusa. La manovella la teneva l’ultimo barcaiolo, e la sua barca è tra i relitti."],
				"travel":"Riapri il fiume a modo tuo","skip":"calm",
				"ways":[[Vector2(-255.6,77.4),"Prendi la manovella","-manovella",{"mark":["manovella"],"sound":"coins"},"Una manovella di ferro lunga un braccio, avvolta in una cerata • «Chiusa delle Secche. Un giro per volta»"],
					[Vector2(-190.,57.),"Gira la manovella","+manovella",{"free":"chiusa","mark":["osvaldo_via"],"sound":"gush","pitch":.5},"Tre giri. Al quarto la terra trema.\n\nL’acqua ci pensa un attimo, poi sceglie la strada nuova. A valle il letto si svuota: resta fango, qualche pesce offeso, e tre reti appese all’aria come panni stesi.\n\nOsvaldo è in piedi in mezzo, con la pertica in mano.\n\n«Senz’acqua» gli dice uno dei suoi, dopo un po’ «siamo solo gente seduta.»\n\nSi siedono, infatti. Poi si alzano, uno alla volta, e vanno a casa. Osvaldo è l’ultimo. Stacca un cartellino da una sedia e se la porta via. Era la sua."]],
				"won":"Il fiume passa • Torna da Marzio"},
			{"help":"L’acqua è alta al pontile. Marzio ti aspetta alla porta.","who":"marzio",
				"say":[["+chiusa","«Il fiume lo hai spostato.» Marzio guarda l’acqua, guarda te. «Spostato. Come un mobile.» Scuote la testa. «Nico vuole già farci un mulino.»"],["+affamati","«Sono arrivate le reti intere, con dentro tutto. E dietro, a nuoto, due dei suoi.» Marzio sogghigna. «Morena li ha tirati su per il colletto. Adesso asciugano libri.»"],"«Osvaldo è passato» dice Marzio. «Galleggiando. L’abbiamo messo a registro, come tutti. Se viene qualcuno a cercarlo, è qui.»"],
				"yes":"E le cose?","then":"Arrivano a piedi, a dorso di mulo, in barca. Una fila lunga fino alla strada. Oddo legge i nomi, Pina porta le ceste, Lea fa zuppa per cento.\n\nUna donna trova un violino. Un vecchio trova una lettera, la legge, la rimette in acqua.\n\nUn uomo grosso, che tirava le reti fino a ieri, resta in piedi davanti a una culla. «Learco» dice Oddo, senza alzare gli occhi dal registro. «Firma qui. È tua.»","bye":"Firma, Learco","end":[80,5,10,true]},
		]},
	"barca":{"title":"La barca che torna vuota","icon":"candle","tint":"c0b070","giver":"sira",
		"offer":"Sira accende una candela sul pontile e la protegge con la mano.\n\n«Da trent’anni, tutte le sere, arriva una barca. Vuota. Si ferma qui, sta un poco, e riparte. Gli altri fanno finta di non vederla. Sono gentili.»\n\n«Io ho capito quasi subito per chi viene. Ho settantadue anni, mi dicevo, è presto. Le ho messo una candela, così aveva qualcosa da guardare, e se n’è andata. Il giorno dopo, un’altra.»\n\nTi guarda con gli occhi chiari. «Adesso ne ho centodue e le candele costano. Vorrei sapere chi la manda. Non mi va di salire con uno sconosciuto.»",
		"yes":"Scopro chi la manda","steps":[
			{"help":"La barca vuota tocca altri posti prima del paese. Cerca dove si è fermata, risalendo il delta.","travel":"Cerca dove si ferma la barca",
				"seek":[[Vector2(-292.,76.),"Osserva","Un solco di chiglia, uno solo, sempre lo stesso da trent’anni • Accanto, una rosa secca"],[Vector2(-300.,64.),"Osserva","Un nodo da barcaiolo su un palo • È fatto con la sinistra"],[Vector2(-278.,56.),"Osserva","Su un’asse della riva, incise, trentuno tacche e una frase: «Neanche stasera. Bene»"]],
				"won":"Un mancino, paziente, contento di tornare vuoto • Sul fiume c’erano tre gavitelli che chiamavano le barche"},
			{"help":"I gavitelli si suonano seguendo l’acqua: prima quello a monte, poi quello di mezzo, per ultimo quello a valle.","travel":"Suona i tre gavitelli",
				"puzzle":[[Vector2(-314.,76.),"Suona il gavitello a valle","Il gavitello a valle ha un suono lungo"],[Vector2(-290.,69.),"Suona il gavitello di mezzo","Il gavitello di mezzo ha un suono rotondo"],[Vector2(-272.,63.),"Suona il gavitello a monte","Il gavitello a monte ha un suono alto"]],"order":[2,1,0],"sound":"bell",
				"hint":"Come scende l’acqua: monte, mezzo, valle.","lost":"L’acqua non torna indietro • Ricomincia","won":"La barca arriva in pieno giorno • E dietro la barca arriva chi non vuole che qualcuno aspetti"},
			{"help":"È la Fretta, e ha una voce sola per tutti. I colpi le passano attraverso: interrompila con 3, o spezzala con due crepe.","travel":"Affronta la Fretta",
				"at":Vector2(-309.,72.),"from":Vector2(-302.,78.),"verb":"Sali a bordo","call":"La Fretta • «Trent’anni. TRENTA. C’è gente in coda.»","pitch":.5,
				"fight":[[[Foe.ECHO,Vector2.ZERO,"La Fretta",Beast.WEEPER,1]]],"won":"La Fretta si zittisce • Sul sedile di poppa c’è una giacca piegata, con una rosa all’occhiello"},
			{"help":"La barca ti ha seguito fino al paese. Sira è sul pontile.","who":"sira",
				"say":"«Mancino» ripete Sira. «Contento di tornare vuoto.»\n\nTocca la rosa. Le trema solo un dito.\n\n«È Nanni, mio marito. È morto a settant’anni. Faceva il barcaiolo. Mi ha detto: “Ti vengo a prendere io, ma tu fai con comodo.”» Si siede sulle assi. «Trent’anni. E io gli mettevo le candele per mandarlo via.»\n\nLa barca aspetta. Non dondola nemmeno.",
				"choices":[{"row":"«Stasera non accendere la candela.»","fx":{"mark":["sira_andata"],"love":7,"fame":1,"sound":"bell","pitch":.7},"then":"Sira si pettina. Regala le candele a Lea, il letto a Pina, e a Teo una teiera che non perde.\n\nSale da sola, senza farsi aiutare. Si siede a poppa, dalla parte destra: a sinistra rema lui.\n\nLa barca, per la prima volta in trent’anni, è un po’ più bassa sull’acqua."},
					{"row":"«Digli che fai ancora con comodo.»","fx":{"mark":["sira_resta"],"love":7,"tonics":1},"then":"Sira si china sul bordo e parla all’orecchio della barca. Non senti che cosa dice. Senti che ride.\n\nPosa sul sedile una fetta di torta e la candela accesa. «Per il viaggio.»\n\nLa barca riparte. Vuota, e contenta."}]},
			{"help":"Lea ha apparecchiato sul pontile.","who":"lea",
				"say":[["+sira_andata","Lea ha messo un posto in più, con una candela davanti.\n\n«Non è triste» ti avverte. «Me l’ha fatto promettere. Ha detto: zuppa allegra.» Ci sono i limoni, infatti. Lea si soffia il naso. «Sono i limoni.»"],"«Ha detto che ripassa» fa Lea, indicando Sira. «Lui. Tra un anno.»\n\nSira, in fondo al tavolo, si serve due volte.\n\n«Adesso che so chi è» dice a bocca piena «mi metto anche il vestito buono. Ma l’anno prossimo.»"],
				"yes":"Zuppa allegra","end":[70,5,9,true]},
		]},
	"ritorno_delta":{"title":"L’acqua cala","icon":"hand-coin","tint":"a03a2a","giver":"","forced":true,
		"steps":[{"help":"Alle Reti hanno chiuso di nuovo il fiume. Riaprilo prima che a Tornacqua si asciughi il pontile.","travel":"Riprendi le Reti","ways":[],"won":""}]},
}
