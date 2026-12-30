extends RefCounted

# The people of Nonaspiga, in the plain of the reapers, and the stories they
# give. See contrada_gente.gd and contrada_storie.gd; enemies and places are
# in piana_vita.gd. The toll took a tenth of each of them: what is missing is
# said by the people themselves, and comes back when the tower falls.
const Beast = preload("res://branco.gd")
const Foe = preload("res://valbruma_foe.gd")
const FEAR := ["Nel granaio! Tutti nel granaio!","Dino! Dove sei?","Le falci! Prendete le falci!","Non contate ad alta voce!"]
const SPOTS := {
	"forno":[Vector2(215.8,-20.1),1.,false],"pozzo":[Vector2(221.6,-25.3),-1.,false],"pozzo due":[Vector2(218.6,-27.3),.3,false],"aia":[Vector2(222.4,-19.5),-2.2,false],"aia due":[Vector2(219.8,-16.9),-2.8,false],
	"porta sud":[Vector2(217.,-12.3),.1,false],"porta levante":[Vector2(232.4,-21.3),1.4,false],"porta ponente":[Vector2(208.4,-17.1),-1.4,false],
	"registro":[Vector2(212.8,-26.3),1.2,false],"mola":[Vector2(226.4,-22.3),-1.6,false],"banco":[Vector2(214.4,-16.1),1.4,false],"pezze":[Vector2(218.,-30.9),0.,false],
	"soglia":[Vector2(225.2,-27.1),-.8,false],"covoni":[Vector2(227.6,-17.9),-2.,false],"covoni due":[Vector2(224.4,-16.1),-2.6,false],
	"casa palmira":[Vector2(211.3,-22.2),0.,true],"casa onorina":[Vector2(215.3,-28.3),0.,true],"casa flora":[Vector2(222.0,-28.1),0.,true],"casa guardie":[Vector2(226.7,-25.6),0.,true],"casa vanni":[Vector2(227.6,-15.8),0.,true],
	"torre":[Vector2(258.6,-12.4),-2.,false],"sentiero":[Vector2(248.,5.4),-1.6,false],
}
const CORNERS := [Vector2(219.2,-19.5),Vector2(216.4,-23.5),Vector2(219.,-13.5),Vector2(215.8,-18.4),Vector2(211.6,-18.3),Vector2(212.,-24.1),Vector2(216.2,-28.1),Vector2(221.,-28.5),Vector2(222.8,-22.5),Vector2(225.6,-24.5),Vector2(229.2,-22.6),Vector2(224.6,-18.5),Vector2(215.8,-14.1),Vector2(222.,-14.9)]
const FOLK := {
	"palmira":["Palmira","Inforna nove pani","mira",Color(.9,.72,.45),Color("4a3024"),1.03,[[5.,"forno"],[13.,"pozzo"],[14.5,"forno"],[22.,"casa palmira"]]],
	"onorina":["Onorina","Tiene il conto di chi manca","mira",Color(.55,.55,.68),Color("b8b0a8"),1.,[[7.,"registro"],[12.5,"aia"],[14.,"registro"],[21.,"casa onorina"]]],
	"tullia":["Tullia","Guardia, dorme nove notti su dieci","mira",Color(.6,.5,.35),Color("2a201c"),1.05,[[6.,"porta levante"],[13.,"aia due"],[14.5,"porta sud"],[21.,"porta levante"],[3.,"casa guardie"]]],
	"dora":["Dora","Guardia, le manca un dito","mira",Color(.5,.55,.4),Color("8a5a34"),1.06,[[7.,"porta sud"],[12.,"aia due"],[13.,"porta ponente"],[20.,"porta sud"],[2.,"casa guardie"]]],
	"dino":["Dino","Nove anni, da due anni","smith",Color(.8,.6,.4),Color("5a3a24"),.76,[[8.,"covoni"],[12.5,"pozzo due"],[14.,"pezze"],[17.,"covoni"],[20.5,"casa palmira"]]],
	"dieci":["Dino","Dieci anni. Finalmente","smith",Color(.8,.6,.4),Color("5a3a24"),.86,[[8.,"covoni"],[12.5,"pozzo due"],[14.,"mola"],[17.,"covoni"],[21.,"casa palmira"]]],
	"tecla":["Tecla","Veste gli spaventapasseri","mira",Color(.7,.45,.4),Color("9a8a78"),.99,[[7.5,"pezze"],[12.,"pozzo due"],[14.,"pezze"],[20.,"soglia"],[22.5,"casa flora"]]],
	"flora":["Flora","Ha perso una parola","mira",Color(.75,.7,.85),Color("6a5040"),1.02,[[7.5,"soglia"],[13.,"covoni due"],[16.,"soglia"],[21.5,"casa flora"]]],
	"vanni":["Vanni","Affila le falci","smith",Color(.45,.42,.4),Color("3a3030"),1.05,[[7.,"mola"],[13.,"covoni due"],[15.,"mola"],[20.,"aia"],[22.5,"casa vanni"]]],
	"aurelia":["Aurelia","Dodici uova, tre sono sue","mira",Color(.85,.5,.4),Color("a86a3a"),1.01,[[8.,"banco"],[13.,"aia"],[15.,"banco"],[21.,"casa vanni"]]],
	"alfio":["Alfio","Contava a dieci alla volta","smith",Color(.5,.4,.42),Color("4a4440"),1.03,[[7.,"covoni due"],[12.,"pozzo"],[15.,"aia due"],[21.5,"casa vanni"]]],
	"viandante":["Un uomo che conta i passi","È a settemila e qualcosa","smith",Color(.6,.56,.5),Color("8a7a68"),1.,[[0.,"sentiero"]]],
}
const GUARDS := ["tullia","dora"]
const THERE := {"alfio":"calm","dino":"-dieci_compiuti","dieci":"+dieci_compiuti","viandante":"@viandante"}
const CALLED := [
	["alfio","built day","torre"],
]
const MEET := {"palmira":"forno","onorina":"registro","tullia":"porta levante","dora":"porta sud","dino":"covoni","dieci":"covoni","tecla":"pezze","flora":"soglia","vanni":"mola","aurelia":"banco"}
const SERVICES := {
	"palmira":[["rest"]],
	"aurelia":[["tonic",12],["brew"]],
	"onorina":[["gift",30,"Onorina apre il registro alla fine, dove ci sono solo righe vuote. Su una c’è già il tuo nome.\n\n«Ti ho messo tra quelli che ci sono. Non tra quelli che devono.» Poi solleva la copertina: sotto c’è uno scomparto. «La decima di questa, a loro, non l’ho mai dichiarata.»"]],
	"viandante":[["alms"]],
}
const HELLO := {
	"palmira":["«Nove pani. Il decimo lo vengono a prendere ancora caldo. Tu mangi del nono, siediti.»","«Dino, scendi dal covone! Ha nove anni, che vuoi.» Una pausa. «Ha nove anni da un po’.»"],
	"onorina":["«Una spiga su dieci, un agnello su dieci, un giorno su dieci. Chiedimi che cosa ho fatto martedì. Non lo so. Era il decimo.»","«Io scrivo solo quello che manca. È un libro bello grosso.»"],
	"tullia":["«Dormo bene per nove notti. La decima sto sveglia e non so di chi sia il sonno che mi hanno tolto.»","«Dalla torre ci contano. Ogni sera. Se ti fermi qui, contano anche te.»"],
	"dora":["«Nove.» Ti mostra le mani. «Fulgenzio ha detto: scegli tu quale. È stato gentile, secondo lui.»","«Con nove dita la lancia si tiene. È il flauto, che non viene più.»"],
	"dino":["«Quanti anni hai? Io nove. Anche l’anno scorso.»","«Contiamo? Uno, due, tre… otto, nove…» Si ferma. «Poi non mi viene.»"],
	"dieci":["«Dieci! Sono DIECI. Lo sai che dopo c’è undici?»","«I pantaloni mi vanno corti. Mamma piange e ride. Boh.»"],
	"tecla":["«Uno spaventapasseri va vestito bene. Sennò i corvi ridono, e lui se ne accorge.»","«Io ne ho fatti nove. Nel campo ce ne sono di più. Gli altri portano vestiti da bambino.»"],
	"flora":["«Buongiorno. Volevo dirti di… di…» Le resta la bocca aperta. «Ecco. È quella, la parola. Non c’è.»","«Ne ho tante altre, sai. Forchetta. Temporale. Ma continuo a sbatterci contro.»"],
	"vanni":["«Falce affilata, grano contento. L’ho inventato io. Non è vero niente, ma suona bene.»","«Tre colpi di pietra e uno di sputo. Il segreto è lo sputo.»"],
	"aurelia":["«Dodici uova: una a loro, tre me le mangio io, otto te le vendo per dodici. È il commercio.»","«Compra adesso, che domani è il decimo del mese e non garantisco nemmeno il banco.»"],
	"alfio":["«Alla torre ero bravo. Contavo a dieci alla volta. Uno, due… poi un giorno ho guardato in faccia il decimo.»","«Mi hanno messo a sgranare i piselli. Li conto lo stesso. Non ne prendo.»"],
	"viandante":["«Settemiladuecentoundici. Zitto. Settemiladuecentododici… Ecco, mi hai fatto dimenticare. Ricomincio.» Sembra contento."],
}
const SHORT := ["dino","dieci","viandante"]
const TRADE := {"ladro":"«Anche tu prendi quello che non è tuo. Almeno non mi fai firmare.»","paladino":"«Hai giurato di difendere i deboli? Comincia da quelli che pagano.»","guerriero":"«Bel braccio. Vanni ha una falce che nessuno riesce ad alzare. Ti guarda da stamattina.»","mago":"«Fai di conto? Allora spiegami dove finisce il decimo di niente. Loro lo prendono anche da lì.»","cartografo":"«Sulla tua carta scrivi “Nonaspiga”. Prima si chiamava in un altro modo. Era la decima cosa della lista.»","architetto":"«Quella torre sta su per dispetto. Se trovi la pietra giusta, fammi un fischio.»","chierico":"«Le decime una volta si davano alla chiesa. Tornava indietro minestra, almeno.»","bardo":"«Dora suonava il flauto. Se hai una canzone che si fa con nove dita, diglielo piano.»"}
const ORIGIN := ["«Vieni dai mulini? Allora sai che il grano, quando lo tagli, fa un rumore. Qui no.»","«Le orecchie lunghe servono. Se senti contare, avvisa.»","«Un nano! Voi il conto lo tenete bene. Dimmi: dieci meno uno, quante lacrime?»","«Ferino. Le pecore di Livia ti fanno la festa o scappano? Da lì si capisce tutto.»","«Morvano. Tu il decimo l’hai già pagato, mi sa. Tutto in una volta.»"]
const CAMP := [
	"«La Torre del dazio è a levante, in fondo alla strada. Un tempo prendevano corone. Poi Fulgenzio ha riletto la legge: “la decima parte di ogni cosa”. Ogni cosa, capisci?»",
	"«Hanno le bilance rotte. Ieri è venuto un esattore e non sapeva quanto prendere. L’ho visto: aveva paura lui.»",
	"«Stamattina ho sfornato dieci pani. Li ho contati e poi mi sono seduta per terra.»",
	"«La torre è diventata un granaio. Sulla porta c’è scritto: “Prendine quanto basta”. E la gente ne prende poco, pensa.»",
	"«Hai sentito? Dieci rintocchi. Hanno ripreso a contare.»",
]
const NEWS := [
	["+dita","«Dora ha di nuovo dieci dita. Una mattina, così. Ha suonato fino a sera. Male. Bellissimo.»"],
	["+parola_detta","«Flora dice “aspetta” a tutti. Al gatto, alla pentola, a me. Io aspetto volentieri.»"],
	["+parola_campo","«La sera Flora va in fondo al campo e dice una parola sola. Il grano, da lì in poi, fruscia.»"],
	["+dieci_compiuti","«Dieci candeline! Ne avevamo nove in tutto il paese. La decima l’ha portata uno spaventapasseri, sull’uscio.»"],
	["+compleanno_diviso","«Gli spaventapasseri col vestito da bambino non ci sono più. Al loro posto è cresciuta la menta. E la notte, giuro, qualcuno ride.»"],
	["selva.free","«Nella Selva Alta non bruciano più. Si sente: il vento da ponente sa di resina e basta.»"],
	["valbruma.free","«A Valbruma la Dogana è vuota. Se cade una, può cadere anche un’altra.»"],
	["cenere.free","«Dal nord arriva una campana nuova. Fa un rintocco solo. Nessuno conta niente.»"],
	["#5","«Livia ha di nuovo sette pecore. Le conta apposta ad alta voce, che la sentano fino alla torre.»"],
]
const BARKS := [
	["dino","@dino",["Uno, due, tre… nove…"]],
	["dino","",["Tana per Vanni!","Sette, otto, nove…","Quando finisco nove?"]],
	["dieci","",["Undici è vicinissimo!","Guarda, salto più lontano!"]],
	["*","@controra",["Ssst. Cammina piano.","All’ombra, all’ombra."]],
	["guards","again",["Dieci rintocchi. Li ho contati.","Stanotte nessuno dorme."]],
	["guards","",["Ci stanno contando. Lo sento.","Niente sulla strada.","Quanti siamo rimasti?"]],
	["*","night",["Che silenzio, il grano.","Buonanotte. A nove giorni su dieci."]],
	["*","built",["Prendi, prendi, ce n’è.","Il decimo è per chi passa."]],
	["*","free",["Dieci! Ne ho contati dieci!","Lo senti? Il grano fruscia."]],
	["*","",["Uno a loro, nove a noi.","Hai visto il decimo?","Conta piano, che sentono."]],
]

const STORIES := {
	"parola":{"title":"La parola che manca","icon":"script-text","tint":"8a7ac0","giver":"flora",
		"offer":"Flora comincia una frase, ci sbatte contro e si ferma.\n\n«Hanno detto: una parola su dieci. Io ne avevo poche, facevo la sarta. Me ne hanno presa una sola. Il giorno dopo mio marito Berto è partito a cavallo, arrabbiato. Io ero sulla porta. Dovevo dirgli…» Le mani finiscono il gesto. La voce no.\n\n«Lui si è voltato. Ha aspettato un poco. Poi è andato.»\n\n«Berto scriveva dappertutto. Forse da qualche parte l’ha scritta, quella parola.»",
		"yes":"Cerco dove scriveva Berto","steps":[
			{"help":"Berto incideva parole dove si fermava a riposare, lungo la strada tra il pozzo e il paese.","travel":"Cerca le scritte di Berto",
				"seek":[[Vector2(181.,-26.),"Leggi","Sul bordo del pozzo: «Flora dice sempre la stessa cosa quando esco di casa»"],[Vector2(200.,-14.),"Leggi","Su un palo dell’ovile: «Oggi non l’ha detta. Mi sono voltato apposta»"],[Vector2(238.,-9.),"Leggi","Su una pietra della strada: «Se la dice ancora una volta, torno» • Le ultime lettere sono state raschiate via con un coltello"]],
				"won":"Qualcuno raschiava le parole e se le portava via • C’è una borsa da esattore, più avanti"},
			{"help":"Un esattore gira la piana con una borsa piena di parole riscosse. La tua è lì dentro.","travel":"Prendi la borsa delle parole",
				"at":Vector2(244.,-6.),"from":Vector2(250.,-4.),"verb":"Prendi la borsa","call":"«Quelle sono riscosse! Sono dello Stato!» «Quale Stato?» «Quello in cui siete!»",
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Raschiatore",Beast.TOLL],[Foe.SINGER,Vector2(2.,0),"Chi legge le quote",Beast.WEEPER]]],"won":"Nella borsa ci sono strisce di carta • Su una, con la calligrafia di Berto: «aspetta»"},
			{"help":"La parola è «aspetta». Nella borsa c’era anche un foglio della torre su Berto: caduto da cavallo, due giorni dopo, sulla via del ritorno.","who":"flora",
				"say":"Flora ti guarda le mani. Ha capito che la parola è lì.\n\nIn tasca hai anche il foglio della torre. Berto stava tornando. Non l’aveva sentita dire, quella parola, ed era tornato lo stesso.\n\nFlora non lo sa.",
				"choices":[{"row":"Le dai la parola, e le dici che stava tornando","fx":{"mark":["parola_detta"],"love":8},"then":"«Aspetta» legge Flora. Poi lo dice. Poi lo dice più forte.\n\nQuando le racconti del foglio si siede sulla soglia.\n\n«Tornava» dice. «Senza che lo chiamassi. Che testone.»\n\nPiange a lungo. È un pianto con tutte le parole."},
					{"row":"Le dai solo la parola","fx":{"mark":["parola_campo"],"love":4,"fame":1},"then":"«Aspetta.» Flora la tiene sulla lingua come un sorso d’acqua.\n\nEsce di casa, va in fondo al campo, dove la strada fa la curva. La dice una volta sola.\n\nIl grano, che non faceva rumore da anni, si muove."}]},
			{"help":"Flora è sulla soglia.","who":"flora",
				"say":[["+parola_detta","«Aspetta» ti dice Flora, quando stai per andare. E ride, perché non le serviva niente. Voleva solo vedere se ti voltavi."],"«La sera vado là e la dico» racconta Flora. «Non so se mi sente. Però si alza sempre un po’ di vento.»\n\nTu il foglio ce l’hai ancora. Pesa più di prima."],
				"yes":"Buona sera, Flora","end":[60,3,8,true]},
		]},
	"decima":{"title":"La decima di ogni cosa","icon":"scale-balance","tint":"b0703a","giver":"dora",
		"offer":[["held","Dora ti mostra nove dita.\n\n«Fulgenzio della Decima. Prima era un gabelliere come gli altri. Poi ha trovato la legge vecchia, quella di quando qui c’era un re: “la decima parte di ogni cosa”. E l’ha presa sul serio.»\n\n«Ha tre bilance. Su una pesa il grano. Sulle altre due non ti dico. Una notte ho visto che pesava il sonno di Tullia.»\n\n«Tutto quello che prende lo tiene lì. Non lo usa nemmeno. Gli piace che torni il conto.»"],"«Alla torre non c’è più nessuno.» Dora si guarda le mani come se fossero di un’altra. «Vieni. Mi si sta muovendo qualcosa.»"],
		"yes":"Vado alla torre","steps":[
			{"help":"Dalla strada, prima dell’ultima curva, si vede la Torre del dazio senza essere visti.","travel":"Osserva la torre da lontano","skip":"calm",
				"read":[Vector2(241.,-19.),"Osserva"],"head":"La Torre del dazio",
				"say":"Una torre tozza, tende, un fuoco, tre bilance alte come un uomo. Sui piatti non c’è grano: c’è un orologio, un guinzaglio, una treccia di capelli.\n\nFulgenzio pesa e detta. Quando si arrabbia usa la stadera come mazza: larga, da stargli addosso o molto lontano. Quando la cala a terra con tutto il peso, il piatto si incastra.\n\nOgni dieci uomini che passano ne ferma uno. Conta sottovoce. Quando arriva a sé stesso, salta.",
				"yes":"Ho visto abbastanza","fx":{"reveal":[Vector2(262,-17),32.]}},
			{"help":[["+primo_registro","Hai il primo registro. Leggilo ad alta voce sulla strada della torre: Fulgenzio non sa resistere a un conto che non torna."],"Tre strade: batti Fulgenzio; rovescia le tre bilance, e metà dei suoi non saprà più quanto prendere; oppure trova il primo registro, quello di quando la legge fu scritta. Onorina dice che lo seppellirono sotto lo spaventapasseri più vecchio, verso la Vedetta."],
				"travel":"Chiudi il dazio a modo tuo","skip":"calm",
				"ways":[[Vector2(308.,-8.),"Scava sotto lo spaventapasseri","-primo_registro",{"mark":["primo_registro"],"sound":"coins"},"Un registro di pelle, asciutto. Prima riga: «Chi riscuote paga per primo» • Accanto, nessuna firma • Portalo alla torre"],
					[Vector2(248.,-9.),"Leggi ad alta voce","+primo_registro",{"free":"conto","mark":["fulgenzio_via"],"sound":"bell","pitch":.8},"«Chi riscuote paga per primo.»\n\nFulgenzio smette di pesare. «Ripeti» dice. Ripeti.\n\nSi fa portare il registro, lo legge due volte, lo controlla in controluce. È in regola. È terribilmente in regola.\n\n«Dieci uomini» dice piano. «Uno, due…» Li conta tutti. Il decimo è lui. L’ha sempre saltato.\n\nPosa la stadera, piega la giacca, ci mette sopra le chiavi. Poi si incammina, perché il conto torni. Sembra quasi sollevato.\n\nGli altri nove si guardano. Il primo che ride è Alfio."]],
				"won":"Il dazio è chiuso • Torna da Dora"},
			{"help":"Dalla torre non arriva più nessun rintocco. Dora ti aspetta alla porta.","who":"dora",
				"say":[["+conto","«Si è riscosso da solo.» Dora ci mette un po’, poi le scappa da ridere, e non riesce a smettere. «Scusa. Scusa. È che era così serio.»"],["+affamati","«Le ho sentite cadere da qui, le bilance. Una, due, tre.» Dora chiude gli occhi. «La terza ha fatto un rumore… come quando ti togli gli stivali.»"],"«L’hai abbattuto. Lui.» Dora annuisce. «Ho guardato dalla porta. Avevo la lancia pronta, se cadevi. Volevo che lo sapessi.»"],
				"yes":"E il resto?","fx":{"mark":["dita"]},"then":"Il resto torna da solo, un po’ alla volta. Una mattina il gallo canta anche il decimo giorno. A Tullia arriva addosso tutto il sonno arretrato, e dorme in piedi, contro la porta, sorridendo.\n\nDora ha dieci dita. Il decimo è un po’ più bianco degli altri. Lo muove. Lo muove ancora.\n\n«Qualcuno» dice «mi va a prendere il flauto?»","bye":"Suona, Dora","end":[80,5,10,true]},
		]},
	"compleanno":{"title":"Il decimo compleanno","icon":"candle","tint":"d0a040","giver":"palmira",
		"offer":"Palmira impasta e non ti guarda.\n\n«Dino fa gli anni in primavera. Due primavere fa abbiamo messo le candeline. Nove, dieci. Ha soffiato. Se ne sono spente nove.»\n\n«L’ultima è rimasta accesa e se n’è andata, piano piano, per il campo. L’abbiamo guardata tutti. Nessuno ha detto niente. Da quel giorno i pantaloni gli stanno sempre giusti.»\n\nPicchia l’impasto. «I bambini che facevano dieci anni, prima di lui, li portavano alla torre. Uno per uno. Adesso nel campo ci sono spaventapasseri che Tecla non ha mai cucito. E io ho paura a chiederle le misure.»",
		"yes":"Riporto la candelina","steps":[
			{"help":"La candelina è passata per i campi a levante e ha lasciato gocce di cera. Seguile fino agli spaventapasseri.","travel":"Segui le gocce di cera",
				"seek":[[Vector2(270.,2.),"Osserva","Cera gialla sull’erba • Accanto, un passo piccolo, e poi più niente"],[Vector2(288.,-2.),"Osserva","Uno spaventapasseri con le bretelle • In tasca ha una biglia, ed è calda"],[Vector2(305.,12.),"Osserva","Un altro, con il grembiule di scuola • Sulla fronte di tela qualcuno ha scritto «10»"]],
				"won":"Tengono in mano una candela ciascuno, spenta • Vogliono che qualcuno finisca la festa"},
			{"help":"Tre candele, come si cresce: prima la piccola, poi la mezzana, per ultima la grande.","travel":"Accendi le candele nel campo",
				"puzzle":[[Vector2(292.,4.),"Accendi la candela grande","La candela grande fa una luce seria"],[Vector2(296.,14.),"Accendi la candela piccola","La candela piccola scoppietta e ride"],[Vector2(304.,5.),"Accendi la candela mezzana","La candela mezzana fa finta di essere grande"]],"order":[1,2,0],"sound":"gush",
				"hint":"Piccola, mezzana, grande.","lost":"Il vento le spegne tutte • Ricomincia","won":"Gli spaventapasseri si voltano tutti insieme • Dietro di loro c’è qualcuno che non è mai stato festeggiato"},
			{"help":"È il Decimo Anno: tutti i compleanni riscossi, in una voce sola. I colpi gli passano attraverso: interrompilo con 3, o spezzalo con due crepe.","travel":"Affronta il Decimo Anno",
				"at":Vector2(294.,9.),"from":Vector2(300.,15.),"verb":"Canta tanti auguri","call":"Il Decimo Anno • «Tanti auguri a me. A me. A me.»","pitch":.45,
				"fight":[[[Foe.ECHO,Vector2.ZERO,"Il Decimo Anno",Beast.WEEPER,1]]],"won":"Resta una fiammella sola, sospesa a mezz’aria • È quella di Dino, e non soltanto"},
			{"help":"La fiammella aspetta nel campo degli spaventapasseri.","travel":"Raggiungi la fiammella",
				"read":[Vector2(294.,9.),"Tendi la mano"],"reach":4.,"head":"La fiammella",
				"say":"È piccola e non trema.\n\nIntorno, gli spaventapasseri. Quelli vestiti da bambino sono sette. Non fanno paura. Hanno la faccia di chi aspetta che si tagli la torta.\n\nUna fiamma sola è un compleanno solo. Puoi riportarla a Dino, che domattina avrà dieci anni, e poi undici, e poi tutti gli altri. Oppure puoi darne un poco a ciascuno. A loro basterebbe per andare. Dino resterebbe così ancora un anno, in attesa del prossimo.",
				"choices":[{"row":"La riporti a Dino","fx":{"mark":["dieci_compiuti"],"love":8},"then":"Tieni la mano a coppa per tutta la strada.\n\nDino soffia. Si spegne.\n\nPer un momento non succede niente. Poi si sente uno strappo: le maniche."},
					{"row":"La dividi tra i sette","fx":{"mark":["compleanno_diviso"],"love":5,"fame":2},"then":"Una candela, un’altra, un’altra ancora. Ognuno soffia sulla sua.\n\nSi accasciano piano, come panni quando si stacca la molletta. Dentro non c’era che paglia, e sette risate che se ne vanno di corsa verso il fiume.\n\nA casa Dino dorme. Ha ancora nove anni. Sorride come se avesse giocato tutto il giorno con qualcuno."}]},
			{"help":"Palmira è al forno. C’è odore di torta.","who":"palmira",
				"say":[["+dieci_compiuti","«Tre dita» dice Palmira. «È cresciuto tre dita in una notte. Ho dovuto allargare tutto.» Ha un ago in bocca e gli occhi lucidi. «Mi ha già risposto male. Una volta. È stato bellissimo.»"],"Palmira ha saputo. Qui si sa tutto.\n\n«Sette» dice. «Li conoscevo per nome.» Ti taglia una fetta grossa. «Il mio può aspettare una primavera. È qui. Si aspetta bene, quando uno è qui.»"],
				"yes":"Buona, la torta","end":[70,5,9,true]},
		]},
	"ritorno_piana":{"title":"Dieci rintocchi","icon":"scale-balance","tint":"a03a2a","giver":"","forced":true,
		"steps":[{"help":"Alla Torre del dazio hanno ripreso a contare. Fermali prima che arrivino a dieci.","travel":"Riprendi la torre","ways":[],"won":""}]},
}
