extends RefCounted

# The people of Rivastorta, the lane of the Borgo di Mira along the river, and
# the stories they give. See contrada_gente.gd and contrada_storie.gd; enemies
# and places are in borgo_vita.gd.
const Beast = preload("res://branco.gd")
const Foe = preload("res://valbruma_foe.gd")
const FEAR := ["Dentro! Dentro tutti!","Spegnete! No, accendete!","Non apro, non ho niente, non mi ricordo!","Mira! Qualcuno chiami Mira!"]
const SPOTS := {
	"fuoco":[Vector2(33.8,11.4),.5,false],"fuoco due":[Vector2(37.8,13.6),-1.6,false],"fuoco quattro":[Vector2(38.8,11.),-1.9,false],"fuoco tre":[Vector2(35.2,14.8),2.9,false],
	"soglia":[Vector2(27.6,14.8),1.4,false],"pontile":[Vector2(28.8,22.),0.,false],"maglia":[Vector2(45.6,16.4),-2.4,false],
	"posta":[Vector2(20.4,13.1),1.6,false],"banco":[Vector2(28.8,7.6),.3,false],"asta":[Vector2(37.3,22.4),0.,false],
	"lumi":[Vector2(31.,14.8),2.6,false],"riva":[Vector2(48.4,20.6),.4,false],"legna":[Vector2(43.,8.6),.4,false],
	"porta ponente":[Vector2(17.4,14.4),-1.6,false],"porta levante":[Vector2(50.,12.8),1.6,false],"porta nord":[Vector2(33.4,4.4),3.1,false],
	"casa silvana":[Vector2(24.5,15.3),0.,true],"casa fabrizio":[Vector2(33.,16.1),0.,true],"casa giacinta":[Vector2(41.5,15.7),0.,true],"casa mirella":[Vector2(24.66,11.77),0.,true],"casa guardie":[Vector2(39.17,10.48),0.,true],
	"sportello":[Vector2(-27.4,53.2),3.1,false],"strada":[Vector2(0.,17.),0.,false],
}
const CORNERS := [Vector2(18.,16.6),Vector2(21.6,14.6),Vector2(24.6,13.6),Vector2(27.4,12.6),Vector2(30.6,12.4),Vector2(30.4,9.),Vector2(31.6,6.),Vector2(33.6,15.),Vector2(36.4,16.6),Vector2(37.3,19.4),Vector2(39.6,13.4),Vector2(42.4,13.4),Vector2(43.,11.4),Vector2(46.4,12.6),Vector2(47.8,16.4),Vector2(28.8,16.4),Vector2(28.8,19.4),Vector2(22.4,11.)]
const FOLK := {
	"silvana":["Silvana","Affitta l’ultimo letto","mira",Color(.7,.46,.38),Color("5a4638"),1.02,[[6.,"soglia"],[13.,"fuoco quattro"],[14.5,"soglia"],[23.,"casa silvana"]]],
	"fabrizio":["Fabrizio","Pesca senza esca","smith",Color(.42,.52,.6),Color("8f8a80"),1.03,[[5.5,"pontile"],[12.5,"fuoco due"],[14.,"pontile"],[21.,"casa fabrizio"]]],
	"dorina":["Dorina","Tonici e promemoria","mira",Color(.45,.6,.45),Color("a05a34"),1.,[[8.,"banco"],[13.,"fuoco tre"],[14.5,"banco"],[21.,"casa mirella"]]],
	"marzia":["Marzia","Guardia, chiede il nome due volte","mira",Color(.5,.4,.36),Color("2e2622"),1.06,[[6.,"porta ponente"],[13.,"fuoco quattro"],[14.,"porta ponente"],[21.,"porta nord"],[3.,"casa guardie"]]],
	"ivana":["Ivana","Guardia, risponde per tutti","mira",Color(.38,.44,.54),Color("c0a878"),1.05,[[7.,"porta nord"],[12.5,"fuoco due"],[13.5,"porta levante"],[20.,"porta ponente"],[2.,"casa guardie"]]],
	"mirella":["Mirella","Porta la posta","mira",Color(.66,.56,.3),Color("6a4a30"),1.,[[7.,"posta"],[12.5,"fuoco tre"],[14.,"posta"],[21.5,"casa mirella"]]],
	"giacinta":["Nonna Giacinta","Fa la maglia a qualcuno","mira",Color(.62,.5,.66),Color("e4e0da"),.94,[[8.,"maglia"],[12.5,"fuoco"],[14.,"maglia"],[20.,"casa giacinta"]]],
	"wanda":["Wanda","Misura il fiume","mira",Color(.4,.56,.58),Color("4a3626"),1.04,[[6.,"asta"],[21.5,"casa giacinta"]]],
	"pinuccia":["Pinuccia","Sette anni, conta i lumi","mira",Color(.8,.62,.32),Color("8a5a34"),.71,[[8.,"lumi"],[12.,"fuoco tre"],[14.,"riva"],[17.,"lumi"],[20.5,"casa silvana"]]],
	"remigio":["Remigio","Era il pegno trecentodue","smith",Color(.6,.52,.42),Color("bfc4c8"),1.02,[[7.,"legna"],[13.,"fuoco"],[14.5,"legna"],[20.,"casa giacinta"]]],
	"candela_":["Una donna con una candela spenta","La ripara dal vento","mira",Color(.5,.48,.56),Color("6a6460"),1.,[[0.,"strada"]]],
}
const GUARDS := ["marzia","ivana"]
const THERE := {"remigio":"calm","candela_":"@candela"}
const CALLED := [["remigio","built day","sportello"]]
const MEET := {"silvana":"soglia","fabrizio":"pontile","dorina":"banco","marzia":"porta ponente","ivana":"porta nord","mirella":"posta","giacinta":"maglia","wanda":"asta","pinuccia":"lumi","remigio":"legna"}
const SERVICES := {
	"silvana":[["rest"]],
	"dorina":[["tonic",12],["brew"]],
	"wanda":[["gift",30,"Wanda sfila dall’acqua una cordicella, tira, e viene su un fagotto.\n\n«Ogni tanto il fiume mi paga l’affitto. È roba di gente che è passata di qui e non se la ricorda.» Lo strizza. «Tu almeno te la ricorderai. Prova.»"]],
	"candela_":[["alms"]],
}
const HELLO := {
	"silvana":["«Camera? Ne ho una. Il letto è buono, il cuscino è permaloso. Pagamento anticipato, colazione se mi ricordo.»","«So il compleanno di tutti, qui. Marzia il nove, Fabrizio il venti. Il mio? Mah. Sarà d’inverno: ho sempre freddo.»"],
	"fabrizio":["«Senza esca, sì. Se uno abbocca lo stesso, vuol dire che aveva voglia di parlare.»","«Shh. Ce n’è uno che mi guarda da martedì. Secondo me tra un po’ mi pesca lui.»"],
	"dorina":["«Tonico per le gambe, tonico per il petto, e questo è un biglietto: c’è scritto PRENDI IL TONICO. Il biglietto è gratis.»","«Tisana per la memoria? Finita. Devo averla messa… No, aspetta.»"],
	"marzia":["«Nome?» Glielo dici. «Nome?» Glielo ridici. «Bene. Chi viene dal Banco la seconda volta non se lo ricorda.»","«Di qua c’è la strada, di là il fiume, in mezzo noi. Mira la vedi alla piazza vecchia. Dille che Rivastorta c’è ancora: ogni tanto si dimentica.»"],
	"ivana":["«Sì. No. Dietro l’angolo. Alle otto.» Ti guarda. «Ho risposto prima, così facciamo in fretta.»","«Marzia chiede e io rispondo. Siamo una guardia sola, ma con due turni.»"],
	"mirella":["«Posta! Per te niente. Però ti posso leggere quella degli altri, se prometti di dimenticarla. Qui è facile.»","«C’è chi mi dà una lettera e poi non sa più a chi. Allora la porto a uno a caso. Nessuno si è mai lamentato: la posta fa sempre piacere.»"],
	"giacinta":["Ha una maglia lunga due metri sulle ginocchia. «È per… è per un uomo. Alto. Credo.» Aggiunge una fila. «Finché non mi ricordo le spalle, non la chiudo.»","«Siediti, che ti prendo le misure. No, tu no. Non sei tu. Però avevi quasi le braccia giuste.»"],
	"wanda":["«Oggi il fiume è alto un braccio e due dita. Ieri un braccio e tre. Lo scrivo tutti i giorni. Se un giorno manca, almeno so quanto.»","«Il fiume non dimentica niente, sai? È che porta tutto da un’altra parte.»"],
	"pinuccia":["«Trentotto, trentanove… Non mi parlare! Uffa. Uno, due…»","«Lo sai che se li conti tutti non si spengono? Me l’ha detto… Boh. Però funziona.»"],
	"remigio":["«Trecentodue. Era il mio cartellino. Ero sullo scaffale tra un fischio e un primo bacio. Si stava stretti, ma in buona compagnia.»","«Sai com’è bello essere salutato? Ciao, Remigio. Dillo. Dillo ancora.»"],
	"candela_":["«L’accendo quando arrivo. Se l’accendo prima, poi si vede che sono sola.»"],
}
const SHORT := ["pinuccia","candela_"]
const TRADE := {"warlock":"«Anche tu hai firmato qualcosa, eh? Spero che il tuo sportello sia più gentile di quello là.»","ladro":"«Le tasche qui sono vuote, ti avviso. Abbiamo impegnato anche il gusto di tenerci le mani dentro.»","bardo":"«Canta quella che faceva… Come faceva? Ecco, canta quella.»","ranger":"«Sai seguire le tracce? Seguimi le mie: stamattina sono uscita per qualcosa.»","negromante":"«I miei morti lasciali dove sono. Appena mi ricordo dove.»","druido":"«L’erba memorina spunta dove passi. Fermati un po’ davanti a casa mia.»","chierico":"«Benedicimi, e poi ripetimi che l’hai fatto.»","emomante":"«Il sangue ricorda, dicono. Il mio ricorda solo le zanzare.»"}
const ORIGIN := ["«Ti ho già visto? No? Allora mi hai ricordato qualcuno. È già una bella cosa.»","«Un elfo! Voi ricordate tutto. Dimmi: com’era qui, prima? No, anzi, non dirmelo.»","«I nani fanno i conti giusti. Vieni a farli a Ser Cauto, per piacere.»","«Col naso che hai, mi trovi la tisana? Sa di menta e di figuraccia.»","«Freddo di cimitero e buone maniere. Accomodati, che almeno tu saluti.»"]
const CAMP := [
	"«Oltre il ponte, a ponente, c’è il Banco dei Pegni. Ser Cauto ti presta dieci corone e si tiene un ricordo. Piccolo, dice. Che non ti serve. Il guaio è che poi non sai più quale.»",
	"«I bauli sono aperti. Stamattina la valle era piena di gente ferma in mezzo alla strada, con la faccia di chi ha trovato gli occhiali.»",
	"«Il Banco è chiuso. Ho ritrovato l’odore di casa di mia nonna. Era in un vasetto: cavolo e cera. Meraviglioso.»",
	"«Al Banco adesso c’è Remigio, e restituisce soltanto. C’è la fila. Qualcuno ci va senza aver perso niente, per la compagnia.»",
	"«Ha riaperto. Il nipote. Se ti offre una penna, tieni le mani in tasca.»",
]
const NEWS := [
	["+festa_oggi","«Ieri era il compleanno di Silvana. Anche oggi. Abbiamo deciso che dura finché dura la torta.»"],
	["+festa_vera","«Silvana ha scritto la data sullo stipite, grande così. Dice che se la dimentica la legge uscendo.»"],
	["+casa_ricordata","«C’è una porta in più, a nord del borgo. Non ha la casa intorno. Però la sera qualcuno la chiude, e si dorme meglio.»"],
	["+lettera_fiume","«Mirella ha dato la lettera al fiume. Wanda dice che quel giorno l’acqua si è alzata di due dita, e poi è tornata al suo posto, come una che ha sospirato.»"],
	["pineta.free","«In Pineta non si segano più gli anni. Mio suocero è ringiovanito di un mese. Non se n’è accorto nessuno, ma lui ci tiene.»"],
	["campi.free","«Nei Campi di Mira il pane pesa di nuovo. Finalmente uno sazia, invece di volare via.»"],
	["valbruma.free","«A Valbruma hanno chiuso la dogana. Adesso le notizie arrivano gratis, e infatti sono peggiorate.»"],
	["isola.free","«Sul lago c’è un’isola dove la gente si asciuga. Wanda vuole andarci a misurare.»"],
]
const BARKS := [
	["pinuccia","@pinuccia",["Il buio era tantissimo!"]],
	["pinuccia","",["Ventidue, ventitré…","Quello vale uno e mezzo.","Chi ha spento il dodici?"]],
	["*","@nebbia",["Sotto il lume! Vieni sotto il lume!","Dove stavo andando?","Dammi la mano. Chi sei? Fa niente."]],
	["guards","again",["Hanno riaperto lo sportello.","Se te lo presta, non è tuo."]],
	["marzia","",["Nome?","E il nome?","Ah, sei tu. Nome?"]],
	["ivana","",["Tutto a posto. Me l’hai chiesto? No? Meglio.","Le otto e un quarto."]],
	["giacinta","",["Un diritto, un rovescio, un forse.","Che spalle avevi, benedetto…"]],
	["*","night",["Lascia accesa la lucciola del ponte.","Sogni d’oro. Segnateli."]],
	["*","built",["Vado allo sportello. A riprendere, solo a riprendere.","Mi hanno ridato un fischio!"]],
	["*","free",["Mi è tornato in mente uno starnuto. Bellissimo.","Ho riconosciuto mio cugino. Purtroppo."]],
	["*","",["Ci siamo già salutati?","Ero uscita per qualcosa.","Se vedi Mira, dille… poi te lo dico.","Che buon odore di fiume."]],
]

const STORIES := {
	"compleanno":{"title":"Il giorno di Silvana","icon":"candelabra","tint":"e0a860","giver":"pinuccia",
		"offer":"Pinuccia ti tira per la manica e parla piano, cioè forte.\n\n«Silvana sa il compleanno di tutti. A me ha fatto la torta coi lumi. A Fabrizio la torta col pesce. Quando le ho chiesto il suo ha detto: non me lo ricordo, l’avrò dato via.»\n\nSi guarda le dita.\n\n«Ne ho contate sette, di torte che ha fatto. E zero di torte che ha avuto. Non è giusto. È proprio matematica.»",
		"yes":"Troviamo quel giorno","steps":[
			{"help":"Silvana è nata nella valle: il giorno dev’essere scritto da qualche parte. Cerca sul pianoro sopra il rione e lungo la riva.","travel":"Cerca il compleanno di Silvana",
				"seek":[[Vector2(56.,-3.),"Osserva","Un gelso piantato per una nascita. Sul cartellino: «per la nostra Silvana, il giorno che…» • Il resto l’ha mangiato una lumaca"],[Vector2(53.,-26.),"Osserva","Un campanaccio con una data incisa dentro, a metà: «…di novembre» • Aveva ragione, sul freddo"],[Vector2(18.6,21.4),"Leggi","Una ricevuta del Banco, portata dal fiume: «Un compleanno, usato poco. Dieci corone» • Le ha spese per il dottore di Pinuccia"]],
				"won":"Ha impegnato il suo giorno per curare la bambina • Il vasetto ce l’ha chi riscuote, sul pianoro"},
			{"help":"Gli esattori tengono i ricordi già scaduti sul pianoro a nord del rione. Fatti restituire quel giorno.","travel":"Raggiungi gli esattori sul pianoro",
				"at":Vector2(47.,-8.),"from":Vector2(46.,-2.),"verb":"Chiedi il vasetto","call":"«Un compleanno? È scaduto. Come tutti i compleanni.»","pitch":.7,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Esattore",Beast.TOLL],[Foe.BLADE,Vector2(2.,0),"Esattore",Beast.TOLL]],[[Foe.HEAD,Vector2.ZERO,"Chi conserva gli scaduti",Beast.CHIEF,1]]],"again":"«Non accettiamo resi»","won":"Il vasetto è piccolo, e dentro c’è una mattina di neve"},
			{"help":"Hai il giorno di Silvana. Guardalo, e decidi.","travel":"Guarda nel vasetto",
				"read":[Vector2(47.,-8.),"Apri il vasetto"],"reach":4.,"head":"Un compleanno, usato poco",
				"say":"Neve sul davanzale. Una donna che ride, stanca. Un uomo che scrive una data sullo stipite, storta per l’emozione.\n\nLa leggi. L’undici di novembre.\n\nFai il conto due volte. Era ieri.\n\nIn fondo al vasetto c’è anche il resto: la sera in cui Silvana l’ha portato al Banco, con la bambina che scottava in braccio. «Dieci corone» aveva detto lui. E lei: «È un giorno solo. Ne ho altri.»",
				"choices":[{"row":"«Facciamo che è oggi»","fx":{"mark":["festa_oggi"],"love":7,"coins":10},"then":"Con l’unghia giri il primo uno, finché sembra quasi un due.\n\nNon è una bugia grossa. È una bugia di un giorno. La neve, nel vasetto, continua a cadere lo stesso."},
					{"row":"«Le dico la verità: era ieri»","fx":{"mark":["festa_vera"],"love":7,"fame":1},"then":"Richiudi il vasetto. Ieri è ieri.\n\nPerò una donna che ha dato via il suo giorno per una bambina ha diritto di sapere qual era. Anche in ritardo. Soprattutto in ritardo."}]},
			{"help":"Pinuccia ti aspetta sotto i lumi. Ha le mani dietro la schiena.","who":"pinuccia",
				"say":[["+festa_oggi","«È oggi?» Pinuccia diventa rossa come una mela. «OGGI? Ma non ho contato le candeline!»\n\nCorre. Senti pentole. Senti Fabrizio che dice: «Ma il pesce ci va?» Senti di no.\n\nQuando Silvana esce sulla soglia ci sono quarantadue lumi in fila, e una torta che pende a sinistra. Lei guarda la torta, i lumi, la bambina.\n\n«Ma è…» dice. Conta sulle dita. Ti guarda. Sa benissimo che giorno è.\n\n«È oggi» dice. «Certo che è oggi.»"],"«Era ieri» dici.\n\nPinuccia ci resta male per tre secondi. Poi: «Allora siamo la prima cosa dell’anno nuovo!»\n\nSilvana apre il vasetto sulla soglia, seduta. La neve le cade sulle ginocchia e non si scioglie. Legge la data, legge il resto. Guarda la bambina, che sta cercando di accendere quarantadue lumi con un fiammifero solo.\n\n«Dieci corone» dice piano. «Che affare che ho fatto.»"],
				"yes":"Auguri, Silvana","end":[40,4,9,true]},
		]},
	"pegni":{"title":"Il pegno trecentodue","icon":"scale-balance","tint":"c0a050","giver":"giacinta",
		"offer":[["held","Giacinta misura la maglia contro l’aria, all’altezza di qualcuno.\n\n«La faccio per un uomo» dice. «So che era freddoloso. So che russava in re. So che toglieva le lische dal mio piatto prima che dal suo.» Riprende i ferri. «Non so chi era.»\n\nPesca nella tasca un cartellino di latta: 302.\n\n«Quell’inverno mancava la legna. Ser Cauto è stato gentilissimo. Un nome solo, ha detto, tanto lo chiama sempre “tu”. Il guaio è che lui, senza nome, è uscito a prendere l’acqua e non ha saputo dove tornare.»"],"«La campanella del Banco non suona più» dice Giacinta. Ha i ferri fermi, per la prima volta da quando la conosci.\n\n«Stamattina un uomo si è fermato davanti alla porta. Non ha bussato. Guardava la maglia.» Si liscia il grembiule. «Raccontami in fretta. Ho delle spalle da misurare.»"],
		"yes":"Vado al Banco","steps":[
			{"help":"Dal ponte, verso ponente, si vede il Banco dei Pegni senza dover firmare niente.","travel":"Osserva il Banco da lontano","skip":"calm",
				"read":[Vector2(-15.6,49.),"Osserva"],"head":"Il Banco dei Pegni",
				"say":"Un bancone all’aperto, una bilancia, e dietro tre bauli grandi come letti. Dai bauli, piano, viene un brusio: gente che ride, una porta, un cane che riconosce qualcuno.\n\nSer Cauto timbra. Quando cala il timbro resta incollato al legno, e per un momento è lui a non potersi muovere. Quando grida «Tutto in saldo!» la roba vola via dagli scaffali, e l’unico posto tranquillo è accanto a lui.\n\nSopra il bancone, in cornice, c’è uno scontrino molto vecchio. Il numero uno.",
				"yes":"Ho visto abbastanza","fx":{"reveal":[Vector2(-28,50),28.]}},
			{"help":[["+uno","Sai che cosa ha impegnato Ser Cauto, il primo giorno. Va’ al campanello all’ingresso del Banco, dalla parte del ponte, e chiamalo come lo chiamava lei."],"Tre strade: batti Ser Cauto; forza i tre bauli, e metà degli esattori si ricorderà di casa sua; oppure riscatta il pegno numero uno, che è suo. È nato a nord del borgo, a levante dell’abbazia, in una casa di cui resta il camino."],
				"travel":"Chiudi il Banco a modo tuo","skip":"calm",
				"ways":[[Vector2(22.6,-20.6),"Guarda nel camino","-uno",{"mark":["uno"],"sound":"cloth"},"Nel camino, un foglio piegato: «N. 1. La voce di mia madre che chiama per cena. Per comprare il bancone» • Sotto, a matita: «La riprendo domenica»"],
					[Vector2(-17.6,51.),"Suona il campanello","+uno",{"free":"voce","mark":["cauto_a_casa"],"sound":"bell","pitch":1.3},"Suoni. Lui non alza la testa. «Numero?»\n\n«Uno.»\n\nLa penna si ferma.\n\nAllora lo dici, forte, con la mano a imbuto, come si fa da una finestra: «Cauto! È in tavola!»\n\nIl brusio nei bauli si zittisce. Ser Cauto ha gli occhi di un bambino che ha fatto tardi.\n\n«Arrivo» dice. Gli esce da solo.\n\nPosa la penna. Si guarda le mani, sporche d’inchiostro. «Si fredda» dice. «Accidenti, si fredda.» Scavalca il bancone, si toglie il cappello, e se ne va a passo svelto lungo il fiume. Poi di corsa. Poi si sente solo che ride.\n\nDietro di lui, uno alla volta, i bauli si aprono da soli."]],
				"won":"Il brusio dei bauli è uscito all’aria • Torna da Giacinta"},
			{"help":"Giacinta è alla sua sedia. Non è sola.","who":"giacinta",
				"say":[["+voce","«È passato di qui» dice Giacinta. «Ser Cauto. Correva. Mi ha detto buonasera e mi ha chiamata per nome. Trent’anni che non lo faceva nessuno, senza guardare prima il registro.»"],["+affamati","«Un esattore ha posato la borsa sulla mia soglia» dice Giacinta. «Mi ha detto: scusi, signora, mi sono ricordato che ho una nonna. Ed è andato via in fretta, prima che facesse buio.»"],"«Hai il timbro sul mantello» dice Giacinta. Te lo toglie col pollice bagnato, come si fa coi bambini. «Era un uomo solo con tanta roba d’altri. Fa freddo anche così.»"],
				"yes":"E la maglia?","then":"Un uomo sta in piedi vicino alla legna. Alto. Si strofina le braccia.\n\nGiacinta si alza. Gli va davanti e gli appoggia la maglia sulle spalle, senza dire niente. È lunga due metri. Gli arriva ai piedi.\n\n«Ti avevo fatto più alto» dice lei.\n\n«Mi sono piegato, a cercarti» dice lui.\n\nLei apre la bocca, la chiude. Poi le viene, tutto intero, come una lisca tolta dal piatto.\n\n«Remigio» dice.\n\n«Presente.»","bye":"In re, mi raccomando","end":[55,5,12,true]},
		]},
	"soglia":{"title":"La posta della casa che non c’è","icon":"door-open","tint":"9a8fd0","giver":"mirella",
		"offer":"Mirella ha in mano una busta sola, e la tiene lontana dal corpo, come una cosa calda.\n\n«Arriva tutte le mattine. Carta buona, inchiostro fresco. “Alla famiglia, casa in fondo al sentiero, a nord del borgo”.» Guarda verso nord. «In fondo al sentiero non c’è nessuna casa. Non c’è mai stata. Ho chiesto a tutti.»\n\n«E allora?»\n\n«E allora ieri ci sono andata, e senza pensarci mi sono pulita i piedi.» Abbassa la voce. «Uno non si pulisce i piedi in un prato.»",
		"yes":"Porto io la lettera","steps":[
			{"help":"A nord del borgo, a levante dell’abbazia, qualcosa si ricorda ancora di una casa. Cerca le sue tracce.","travel":"Cerca la casa che non c’è",
				"seek":[[Vector2(24.,-12.),"Osserva","Odore di minestra, in mezzo al niente • Manca il sale. A qualcuno piaceva così"],[Vector2(17.6,-28.6),"Osserva","Un filo da stendere fra due alberi, con una molletta sola • Tiene fermo il vento"],[Vector2(24.8,-31.),"Osserva","Un rettangolo d’erba più alta, grande come una stanza • In un angolo è schiacciata: lì c’era un letto"]],
				"won":"Il Velo si è portato via la casa e si è dimenticato la minestra • La porta dev’essere vicina"},
			{"help":"Qui c’era una porta. In quella casa si bussava in un modo solo: prima piano, perché c’era chi dormiva, poi forte, perché c’era chi non sentiva, e alla fine non si bussava: si entrava.","travel":"Raggiungi la soglia",
				"puzzle":[[Vector2(20.2,-24.),"Entra","L’aria fa resistenza, poi si scosta, da padrona di casa"],[Vector2(22.6,-23.4),"Bussa piano","Tre colpetti. Qualcuno, da qualche parte, si gira nel sonno"],[Vector2(25.,-24.),"Bussa forte","«Eh? Chi è?» • Poi più niente"]],"order":[1,2,0],"sound":"bell",
				"hint":"Piano, poi forte, poi si entra.","lost":"La porta torna aria • Ricomincia","won":"Per un momento sei in un ingresso • C’è un gancio col tuo mantello già appeso"},
			{"help":"C’è chi tiene chiusa quella porta. Non ha un corpo fermo: interrompilo con 3, o spezzalo con due crepe.","travel":"Affronta chi tiene chiuso",
				"at":Vector2(22.,-27.6),"from":Vector2(22.6,-24.),"verb":"Entra","call":"La Dimenticanza • «Qui non abita nessuno. Non ha mai abitato nessuno. Chi cercavi?»","pitch":.5,
				"fight":[[[Foe.ECHO,Vector2.ZERO,"La Dimenticanza",Beast.WEEPER,1]]],"won":"La Dimenticanza non ricorda più perché era qui • La soglia è libera"},
			{"help":"La lettera è per loro. Decidi come consegnarla.","travel":"Torna alla soglia",
				"read":[Vector2(22.6,-24.),"Apri la lettera"],"reach":4.,"head":"Alla famiglia, casa in fondo al sentiero",
				"say":"«Cari tutti, qui si sta bene, ma non sappiamo dove siamo. Le stanze ci sono. Il cane c’è. Fuori dalle finestre è tutto bianco. Papà dice che è neve.»\n\n«Scriviamo a noi stessi perché è l’unico indirizzo che ci ricordiamo. Se la lettera non torna indietro, vuol dire che la casa c’è ancora, e che qualcuno passa.»\n\n«Se qualcuno passa: non serve che ci salvi. Ci basta sapere se da fuori si vede il lume.»\n\nTi volti a guardare il prato. È quasi buio.",
				"choices":[{"row":"Rimetti in piedi la porta, e accendi un lume","fx":{"mark":["casa_ricordata"],"love":8,"fame":1,"sound":"bell","pitch":.6},"then":"Ci vogliono quattro assi e un pomeriggio. Una porta sola, in mezzo a un prato, con un lume appeso di fianco.\n\nLa mattina dopo la busta non arriva. Al suo posto, sotto la porta, c’è un foglio piegato in fretta:\n\n«SI VEDE!»"},
					{"row":"Rispondi, e affida la lettera al fiume","fx":{"mark":["lettera_fiume"],"love":7,"find":true},"then":"Scrivi: «Il lume si vede. Il cane, da fuori, si sente. Non è neve, ma ci somiglia. Passiamo noi.»\n\nWanda ti indica il punto giusto. La carta gira due volte su sé stessa, come chi cerca la strada, e poi la trova.\n\nIl giorno dopo la lettera torna, con una riga in più: «Il cane ringrazia.»"}]},
			{"help":"Mirella aspetta con la borsa vuota.","who":"mirella",
				"say":[["+casa_ricordata","«Ci sono passata» dice Mirella. «C’è una porta, adesso. Ho bussato piano, poi forte, poi sono entrata.»\n\n«E?»\n\n«Un prato.» Si guarda le scarpe. «Però mi sono pulita i piedi, e qualcuno ha detto permesso. O l’ho detto io. Fa lo stesso.»"],"«Hanno risposto!» Mirella ti sventola il foglio sotto il naso. «Trent’anni che porto lettere, e non ero mai stata contenta di sapere come sta un cane.»\n\nLo infila nella borsa, dalla parte del cuore.\n\n«Domani ci vado io. Gli racconto che tempo fa.»"],
				"yes":"La posta arriva sempre","end":[50,5,9,true]},
		]},
	"ritorno_borgo":{"title":"Il Banco riapre","icon":"scale-balance","tint":"a03a2a","giver":"","forced":true,
		"steps":[{"help":"Il nipote di Ser Cauto ha riaperto il Banco oltre il guado. Chiudilo prima che a Rivastorta qualcuno firmi.","travel":"Riprendi il Banco","ways":[],"won":""}]},
}
