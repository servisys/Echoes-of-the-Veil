extends RefCounted

# The people of Buonriposo, in the hills of the cypresses, and the stories
# they give: the living work by day, the dead by night. See contrada_gente.gd
# and contrada_storie.gd; enemies and places are in colli_vita.gd.
const Beast = preload("res://branco.gd")
const Foe = preload("res://valbruma_foe.gd")
const FEAR := ["In cappella! Tutti, vivi e morti!","Fiore! Vieni dentro!","Io sono già morto, vai prima tu!","Suonate la campana!"]
const SPOTS := {
	"forno":[Vector2(271.0,92.0),1.,false],"locanda":[Vector2(266.4,93.8),1.2,false],"banco":[Vector2(268.0,100.8),1.6,false],"tavolo":[Vector2(276.4,99.8),-2.4,false],"tavolo due":[Vector2(273.4,101.6),.4,false],
	"porta nord":[Vector2(283.6,88.6),2.6,false],"porta ponente":[Vector2(260.6,96.6),-1.5,false],"porta levante":[Vector2(287.4,98.4),1.5,false],
	"registro":[Vector2(279.4,94.6),-1.4,false],"fiori":[Vector2(269.4,105.6),2.6,false],"lapidi":[Vector2(280.8,105.8),-2.2,false],"gradini":[Vector2(282.6,101.4),-1.4,false],"fontana":[Vector2(274.4,94.6),0.,false],
	"casa forno":[Vector2(274.0,91.0),0.,true],"casa eleuterio":[Vector2(265.5,91.1),0.,true],"casa vera":[Vector2(266.8,103.6),0.,true],"casa nora":[Vector2(274.6,105.2),0.,true],"cappella":[Vector2(282.1,102.5),0.,true],
	"salotto":[Vector2(304.8,69.),2.6,false],"sentiero":[Vector2(238.,57.6),-1.6,false],
}
const CORNERS := [Vector2(270.8,95.8),Vector2(277.2,96.8),Vector2(271.4,99.6),Vector2(264.4,96.6),Vector2(265.0,99.2),Vector2(279.4,99.0),Vector2(276.4,103.8),Vector2(272.4,104.4),Vector2(283.8,96.4),Vector2(281.6,91.8),Vector2(277.4,91.0),Vector2(267.2,96.4),Vector2(267.4,103.4),Vector2(278.4,103.2)]
const FOLK := {
	"nora":["Nora","Fornaia del giorno","mira",Color(.9,.7,.45),Color("5a3a2a"),1.02,[[6.,"forno"],[13.,"tavolo"],[14.5,"forno"],[19.,"casa nora"]]],
	"silvio":["Silvio","Fornaio della notte. Morto","smith",Color(.55,.68,.85),Color("a8b0bc"),1.04,[[19.,"forno"],[1.,"tavolo"],[2.5,"forno"],[6.,"cappella"]]],
	"vera":["Vera","Guardia del giorno","mira",Color(.5,.5,.4),Color("3a2a22"),1.06,[[6.,"porta nord"],[13.,"tavolo due"],[14.,"porta ponente"],[19.,"casa vera"]]],
	"orlando":["Orlando","Guardia della notte. Caduto due volte","smith",Color(.5,.62,.8),Color("98a4b4"),1.08,[[19.,"porta nord"],[1.,"tavolo due"],[2.,"porta ponente"],[6.,"cappella"]]],
	"eleuterio":["Eleuterio","Affitta ogni letto due volte","smith",Color(.75,.5,.4),Color("7a6a5c"),1.03,[[6.,"locanda"],[13.,"gradini"],[14.,"locanda"],[23.,"casa eleuterio"]]],
	"iride":["Iride","Vende fiori, uno per occasione","mira",Color(.8,.5,.65),Color("8a4a34"),1.,[[7.,"fiori"],[12.5,"fontana"],[14.,"fiori"],[19.5,"casa forno"]]],
	"piera":["Piera","Segna chi è di che turno","mira",Color(.45,.5,.6),Color("6a6060"),1.01,[[6.5,"registro"],[13.,"gradini"],[14.5,"registro"],[21.,"casa vera"]]],
	"amerigo":["Amerigo","Incide lapidi di notte. La sua è storta","smith",Color(.6,.7,.8),Color("b0b8c0"),1.,[[19.,"lapidi"],[0.,"fontana"],[2.,"lapidi"],[6.,"cappella"]]],
	"fiore":["Fiore","Morta da poco, ha dodici anni","mira",Color(.65,.75,.95),Color("c0c8d0"),.84,[[19.5,"fontana"],[23.,"gradini"],[2.,"fontana"],[6.,"cappella"]]],
	"zoe":["Zoe","Fa tutti e due i turni","mira",Color(.7,.7,.75),Color("4a4450"),1.01,[[5.,"tavolo"],[12.,"registro"],[13.,"fiori"],[17.,"tavolo"],[21.,"lapidi"]]],
	"zoegiorno":["Zoe","Dorme, finalmente","mira",Color(.95,.75,.5),Color("4a4450"),1.01,[[8.,"tavolo"],[13.,"fiori"],[17.,"tavolo"],[21.,"casa forno"]]],
	"zoenotte":["Zoe","Del turno di notte","mira",Color(.55,.65,.9),Color("a8b0bc"),1.01,[[19.,"tavolo"],[0.,"lapidi"],[3.,"tavolo"],[6.,"cappella"]]],
	"clotilde":["Clotilde","Piangeva a contratto","mira",Color(.4,.38,.42),Color("2a2628"),1.02,[[7.,"tavolo due"],[12.,"fiori"],[15.,"fontana"],[21.,"casa nora"]]],
	"viandante":["Un uomo vestito a lutto","Fischia","smith",Color(.35,.34,.38),Color("5a5450"),1.02,[[0.,"sentiero"]]],
}
const GUARDS := ["vera","orlando"]
const THERE := {"clotilde":"calm","zoe":"-zoe_giorno -zoe_notte","zoegiorno":"+zoe_giorno","zoenotte":"+zoe_notte","viandante":"@viandante"}
const CALLED := [["clotilde","built day","salotto"]]
const MEET := {"nora":"forno","silvio":"forno","vera":"porta nord","orlando":"porta nord","eleuterio":"locanda","iride":"fiori","piera":"registro","amerigo":"lapidi","fiore":"fontana","zoe":"tavolo","zoegiorno":"tavolo","zoenotte":"tavolo"}
const SERVICES := {
	"eleuterio":[["rest"]],
	"iride":[["tonic",12],["brew"]],
	"amerigo":[["gift",30,"Amerigo tira fuori una lastra da sotto il banco. Il tuo nome, inciso bene, e sotto una data sola.\n\n«L’altra la lascio in bianco. Non c’è fretta.» Solleva la lastra: sotto c’è un panno, e nel panno qualcosa. «E questo è l’acconto. Di solito si mette dentro, ma a te serve prima.»"]],
	"viandante":[["alms"]],
}
const HELLO := {
	"nora":["«Il pane di stanotte l’ha fatto Silvio. Io faccio quello di domattina. Non ci siamo mai visti: quando arrivo il forno è caldo e lui è andato.»","«Assaggia. Senti il sale? Quello è lui. Io ne metto meno.»"],
	"silvio":["«Buonasera. Non ti offrire di aiutarmi col forno, mi scotto lo stesso. È l’abitudine.»","«Io il pane non lo mangio più. Lo annuso. Ti dirò, il meglio era quello.»"],
	"vera":["«Di giorno si guardano i vivi. Sono quelli che danno problemi.»","«Orlando mi lascia scritto tutto. Stanotte: “Tre volpi, un notaio, niente di grave.”»"],
	"orlando":["«Sono caduto in battaglia. Poi sono caduto dal carro che mi riportava. La gente ricorda solo la seconda.»","«Tranquillo, di qui non passa nessuno. Se passa, lo conosco.»"],
	"eleuterio":["«Dodici letti, ventiquattro ospiti. I vivi si alzano, cambio le lenzuola, i morti si coricano. Si lamentano solo i vivi: dicono che è freddo.»","«Paga chi dorme. Riposare in pace è compreso nel prezzo.»"],
	"iride":["«Crisantemi per chi va, rose per chi resta, ortiche per i parenti.»","«Un tonico? È sempre un fiore. Solo che lo bevi.»"],
	"piera":["«Vivo o morto? È per il registro. Se non sei sicuro, scrivo “giorno” e poi vediamo.»","«L’anno scorso tre cambi di turno. Quest’anno dodici. Laggiù al Salotto non li lasciano andare a letto.»"],
	"amerigo":["«Ho inciso la mia a mano sinistra, di fretta, e si vede. Adesso avrei tutto il tempo. Ma ormai è lì.»","«“Qui riposa” si paga a lettera. “Qui” e basta è più elegante, e costa meno.»"],
	"fiore":["«Sono morta di martedì. Ci sto facendo l’abitudine. La cosa strana è che non mi viene più il singhiozzo.»","«Di giorno sento mia madre che passa sopra. Cammina più leggera. Vuol dire che sta meglio, no?»"],
	"zoe":["«Giorno. O sera? Fa lo stesso.» Ha gli occhi pesti e sorride. «Non mi viene sonno. Non mi è mai venuto, da quando sono qui.»","«Nora dice che sono pallida. Silvio dice che ho un bel colorito. Uno dei due mi vuole bene.»"],
	"zoegiorno":["«Ho dormito nove ore! NOVE! Ho sognato un gatto. Non lo avevo mai fatto, sognare.»","«Il sole scotta. Che bello. Che male. Che bello.»"],
	"zoenotte":["«La luna si vede meglio, da questa parte. Nessuno me l’aveva detto.»","«Fiore mi insegna a passare attraverso le porte. Per ora ci sbatto contro, ma con grazia.»"],
	"clotilde":["«Vent’anni che piango a ore. Ieri ho riso e mi è scesa una lacrima. L’ho guardata: era gratis.»","«Se ti serve uno che faccia “ohimè” come si deve, io ci sono. Per amicizia.»"],
	"viandante":["«Vado al funerale di uno che mi doveva dei soldi. Li ha lasciati a me, pensa. Fischio, ma sono commosso.»"],
}
const SHORT := ["fiore","viandante"]
const TRADE := {"negromante":"«Qui nessuno li sveglia, i morti: si alzano da soli, alle sette di sera. Se vuoi, impari qualcosa sulle buone maniere.»","chierico":"«Una benedizione? Falla doppia: una all’alba, una al tramonto. Sennò il turno di notte si offende.»","paladino":"«I tuoi giuri “fino alla morte” qui li dividiamo in due parti. Leggi bene il contratto.»","bardo":"«Una canzone allegra, per favore. Di quelle tristi abbiamo il magazzino pieno.»","monaco":"«Tu sì che sai stare fermo. Al corteo farai un figurone.»","emomante":"«Con metà del paese il tuo mestiere non attacca. Sono a secco.»","ladro":"«Rubare ai morti è facile. È che poi alle sette di sera vengono a chiederti com’è andata.»","onironauta":"«Zoe non dorme. Mai. Tu che ci vai dentro, ai sogni: lei dove va?»"}
const ORIGIN := ["«Umano, tutto intero. Turno di giorno, allora. Per adesso.»","«Un elfo. Voi vivete tanto che per il turno di notte vi tengo la riga in bianco.»","«Un nano! Amerigo vuole parlarti di pietre. Preparati, ne ha per una vita. La sua era corta, ma adesso recupera.»","«I nostri cani li senti? Uno abbaia, l’altro è morto da sei anni e gli risponde.»","«Morvano! Con te non so mai che turno scrivere. Fai tu, la matita è lì.»"]
const CAMP := [
	"«Al Salotto dei Lutti, a levante, la Contessa Ifigenia fa funerali che non finiscono mai. Paga la gente per piangere. Finché si piange, chi sta nella cassa non può andare a dormire. Da noi ne arrivano di stanchi, ma di stanchi… E lei, poveretta, non sa.»",
	"«Hanno rotto i lacrimatoi! Il ruscello è salato, stamattina. Le prefiche sono passate di qui con gli occhi asciutti e hanno ordinato vino.»",
	"«Stanotte sono arrivati in undici, dal Salotto. Hanno chiesto un letto. Eleuterio li ha messi a dormire e non ha voluto niente.»",
	"«Il giovedì si balla, al Salotto. Fino a mezzanotte i vivi, poi gli altri. A mezzanotte in punto, tutti insieme, un valzer solo.»",
	"«Senti? Piangono. Bene, eh, a tempo. Vuol dire che qualcuno paga di nuovo.»",
]
const NEWS := [
	["+incontro","«Nora e Silvio si sono visti. Dieci minuti, al tramonto, una volta sola. Il pane da allora ha il sale giusto. Né suo né di lui: giusto.»"],
	["+biglietti","«Nora scrive nella farina, Silvio risponde nella farina. Ieri c’era scritto “anche a me”. Non so a che cosa. Mi sono impicciata abbastanza.»"],
	["+zoe_giorno","«Zoe si è addormentata sul tavolo. Tutto il paese in punta di piedi per nove ore. Anche i morti, che pure non fanno rumore.»"],
	["+zoe_notte","«Zoe è passata al turno di notte. Amerigo le ha fatto una lapide piccola, dritta. La prima dritta della sua carriera.»"],
	["valbruma.free","«A Valbruma riaprono le finestre. La gente muore di meno e meglio. Per noi è una bella notizia, checché se ne dica.»"],
	["cenere.free","«Dalla fonderia di Cenere è arrivata una campana. Suona due volte al giorno, alle sette e alle sette. Il cambio.»"],
	["monte.free","«I corvi volano di nuovo. Chi vuole salire sale, chi vuole restare lavora di notte. Finalmente si può scegliere.»"],
	["#7","«Teodora ha rimesso i nomi in ordine. Adesso quando chiamo, risponde quello giusto.»"],
]
const BARKS := [
	["fiore","@fiore",["Quella è l’Orsa. Credo."]],
	["fiore","",["Non sento il freddo! È comodo.","Mamma è passata due volte, oggi.","Sette stelle… otto…"]],
	["*","@corteo",["Ssst. Giù il cappello.","Passa qualcuno. Fermo.","Condoglianze, chiunque tu sia."]],
	["guards","again",["Piangono. A tempo.","Stanotte ne arriveranno altri."]],
	["guards","night",["Tutto quieto. Come una tomba. Scusa.","Tre volpi. Lo scrivo a Vera."]],
	["guards","",["Vivi, solo vivi. Che noia.","Chi va là? Respira, così ti sento."]],
	["*","night",["Buona notte. Anzi, buongiorno.","Che bella luna. L’ho vista per quarant’anni e la guardo adesso.","Piano, che dormono."]],
	["*","built",["Giovedì si balla!","Ho prenotato il valzer di mezzanotte."]],
	["*","free",["Che silenzio. Un silenzio sano.","Undici letti rifatti, stamattina!"]],
	["*","",["Il cambio è alle sette.","Il letto era freddo. Come sempre.","Hai lasciato scritto a quello di notte?"]],
]

const STORIES := {
	"farina":{"title":"Scritto nella farina","icon":"heart","tint":"c08a6a","giver":"nora",
		"offer":"Nora ti fa vedere il tavolo del forno. Nella farina, col dito, qualcuno ha scritto: «Buongiorno».\n\n«Lo scrive Silvio. Quello di notte. È morto da nove anni, io sono qui da otto. Io ho risposto “buonanotte”. Così, per educazione.»\n\nDiventa rossa. «È andata avanti un po’.»\n\n«Ma da tre giorni non trovo più niente. La farina è liscia. Ho chiesto a Orlando: dice che Silvio lavora, eccome. Scrive, tutte le notti. E ogni mattina, prima di me, qualcuno passa la mano sul tavolo.»",
		"yes":"Trovo chi cancella","steps":[
			{"help":"Chi ha cancellato si è infarinato. Segui la farina, dal forno verso la strada di ponente.","travel":"Segui le tracce di farina",
				"seek":[[Vector2(258.,94.),"Osserva","Impronte bianche • Scarpe lucide, da cerimonia"],[Vector2(250.,88.),"Osserva","Un fazzoletto nero, listato a lutto, pieno di farina • Le iniziali del Salotto"],[Vector2(262.,78.),"Osserva","Un taccuino: «Fornaio e fornaia. Amore tra turni. Se finisce male: due funerali, lacrime vere, prima scelta»"]],
				"won":"Dal Salotto vengono a coltivare i dolori • Uno di loro è ancora qui vicino"},
			{"help":"Il cerimoniere aspetta tra i filari, col taccuino in mano. Vuole vedere come va a finire.","travel":"Affronta il cerimoniere",
				"at":Vector2(256.,66.),"from":Vector2(262.,62.),"verb":"Fatti ridare le parole","call":"«Non c’è niente di personale. Un cuore spezzato rende quattro fiale.»",
				"fight":[[[Foe.HEAD,Vector2.ZERO,"Cerimoniere",Beast.CHIEF],[Foe.SINGER,Vector2(2.4,-1.),"Prefica in prova",Beast.WEEPER]]],"won":"Nel taccuino ha copiato tutto quello che cancellava • Tre notti di Silvio, parola per parola"},
			{"help":"Nora legge. Le ultime tre notti dicono tutte la stessa cosa.","who":"nora",
				"say":"«“Sei stanca? Hai scritto più piccolo.”» legge Nora. «“Se non vuoi più, metti un sasso sul tavolo e capisco.” “Non c’è il sasso. Allora aspetto.”»\n\nChiude il taccuino e se lo tiene addosso.\n\n«Alle sette di sera, per dieci minuti, ci siamo tutti e due. Io sto uscendo, lui sta arrivando. In otto anni ho sempre fatto in modo di andarmene prima.» Si pulisce le mani, che sono già pulite. «Se poi non gli piaccio? Se poi lo vedo, e mi ricordo che è morto?»",
				"choices":[{"row":"«Stasera esci tardi.»","fx":{"mark":["incontro"],"love":8},"then":"Alle sette il sole è di taglio. Lui entra e lei è ancora lì.\n\nNessuno dei due trova una parola, loro che ne hanno scritte tante. Silvio le toglie un po’ di farina dalla guancia. La mano è fredda. Lei non si sposta.\n\nPoi la campana suona il cambio."},
					{"row":"«Allora scrivigli. Ma tutto.»","fx":{"mark":["biglietti"],"love":6,"fame":1},"then":"Nora stende la farina su tutto il tavolo, da un bordo all’altro. Scrive per un’ora.\n\nLa mattina dopo non c’è più posto nemmeno per una virgola. Lui ha risposto tra le righe.\n\n«Il pane oggi non si fa» annuncia Nora. «Mi serve la farina.»"}]},
			{"help":"C’è un pane per te, sul banco del forno.","who":"nora",
				"say":[["+incontro","«Una volta sola» dice Nora. «Abbiamo deciso così. Tutti i giorni, sarebbe un’attesa. Una volta, è una cosa che è successa.»\n\nIl pane ha un segno sopra, fatto col dito. Un cuore, un po’ storto. «Quello l’ha fatto lui.»"],"«Mi ha chiesto di che colore ho gli occhi» dice Nora. «Gli ho risposto di indovinare. Siamo al terzo tentativo.»\n\nIl pane ha un segno sopra, fatto col dito: un punto interrogativo."],
				"yes":"È ancora caldo","end":[60,3,8,true]},
		]},
	"funerale":{"title":"Il funerale più lungo","icon":"coffin","tint":"5a4a6a","giver":"eleuterio",
		"offer":[["held","Eleuterio abbassa la voce, anche se la locanda è vuota.\n\n«La Contessa Ifigenia. Il funerale di suo marito dura da quarant’anni. Finché si piange, lui non può andare a riposare. E con lui tutti quelli che lei raccoglie per strada, per fare numero.»\n\n«Le lacrime le tiene in tre lacrimatoi grandi come botti. Se le beve, dicono. Per restare giovane.»\n\nSi guarda intorno. «Il fatto è… nella cassa c’è lei. Quarant’anni fa, polmonite. Il marito si è risposato, sta benissimo. Nessuno ha avuto il coraggio di dirglielo.»"],"«Non piange più nessuno, laggiù.» Eleuterio si siede sul primo letto libero. «Stanotte abbiamo finito le lenzuola. Dormono, finalmente. Tutti. Lei com’è andata?»"],
		"yes":"Vado al Salotto","steps":[
			{"help":"Dalla strada della Vedetta si vede il Salotto senza essere visti.","travel":"Osserva il Salotto da lontano","skip":"calm",
				"read":[Vector2(299.6,79.),"Osserva"],"head":"Il Salotto dei Lutti",
				"say":"Un salotto all’aperto: tappeti sull’erba, poltrone di velluto, candelabri, e in fondo una cassa coperta di fiori sempre freschi.\n\nIfigenia riceve le condoglianze. Ha uno strascico lungo: quando gira, spazza tutto intorno, tranne quello che le sta vicinissimo. E quando si inchina, si inchina fino a terra. Ci mette un’eternità a rialzarsi.\n\nOgni tanto si avvicina alla cassa e fa per aprirla. Poi le viene in mente un ospite da salutare.",
				"yes":"Ho visto abbastanza","fx":{"reveal":[Vector2(309,62),32.]}},
			{"help":[["+partecipazione","Hai la partecipazione al lutto, quella vera. Leggila davanti al Salotto, a voce alta e con garbo."],"Tre strade: batti Ifigenia; rompi i tre lacrimatoi, e metà della servitù tornerà a casa; oppure diglielo. La partecipazione stampata allora, col suo nome sopra, è rimasta nella villa senza nome, tra le colonne."],
				"travel":"Chiudi il Salotto a modo tuo","skip":"calm",
				"ways":[[Vector2(279.,66.),"Raccogli la partecipazione","-partecipazione",{"mark":["partecipazione"],"sound":"page"},"Un cartoncino bordato di nero, mai spedito: «È mancata all’affetto dei suoi cari la Contessa Ifigenia» • Sotto, a matita: «Chi glielo dice?»"],
					[Vector2(303.,73.),"Leggi a voce alta","+partecipazione",{"free":"verita","mark":["ifigenia_sa"],"sound":"bell","pitch":.6},"Leggi fino in fondo, compresa la data.\n\nLe prefiche smettono, una dopo l’altra, come candele.\n\n«Che sciocchezza» dice Ifigenia. Poi si avvicina alla cassa. Questa volta la apre.\n\nGuarda dentro per molto tempo. Si sistema una ciocca di capelli: la sua, quella là.\n\n«Il vestito azzurro» dice. «Meno male. Avevo paura mi avessero messo il verde.»\n\nSi volta verso gli ospiti. «Signori, è tardissimo. Vi ho trattenuti.»"]],
				"won":"Il Salotto è chiuso • Torna da Eleuterio"},
			{"help":"A levante non piange più nessuno. Eleuterio ti aspetta alla locanda.","who":"eleuterio",
				"say":[["+verita","«Si è presentata alle sette di sera» dice Eleuterio. «Ha chiesto una stanza che desse sul giardino. Le ho detto che non abbiamo un giardino. Ha detto: “Lo pianti.”» Sospira. «Ha già cambiato le tende.»"],["+affamati","«Salato, il ruscello. Salato!» Eleuterio scuote la testa. «Quarant’anni di lacrime comprate. Iride dice che ci cresceranno le ortiche. Ma belle.»"],"«L’hai messa giù tu, con le tue mani.» Eleuterio versa due bicchieri. «Non era cattiva. Era in ritardo. Brindiamo.»"],
				"yes":"E gli ospiti?","then":"Arrivano in fila, con gli abiti buoni e le scarpe consumate. Piera chiede a ognuno: «Vivo o morto?». Qualcuno deve pensarci.\n\nI vivi tornano a casa. Gli altri si coricano, e per la prima volta da quarant’anni a Buonriposo si sente russare.\n\nUna donna in nero resta in piedi vicino alla fontana, con un fazzoletto asciutto. «Clotilde» dice. «Io piangevo e basta. Non so fare altro.» Nora le mette in mano un grembiule.","bye":"Benvenuta, Clotilde","end":[80,5,10,true]},
		]},
	"tuttiedue":{"title":"Chi fa tutti e due i turni","icon":"star-crescent","tint":"7a7ac0","giver":"piera",
		"offer":"Piera gira il registro verso di te. Due colonne: giorno e notte. Un nome solo sta in tutte e due.\n\n«Zoe. È arrivata l’inverno scorso, a piedi. Le ho chiesto: viva o morta? Ha detto: “Posso rispondere dopo?”»\n\n«Non dorme. Non mangia, però assaggia. A mezzogiorno ha l’ombra, a mezzanotte pure, ma non è la stessa ombra. E sulla sua lapide… c’è una lapide, Amerigo l’ha trovata già fatta. Il nome c’è. Le date no. Nessuna delle due.»\n\nChiude il registro. «Una persona o è da una parte o è dall’altra. Se sta in mezzo troppo a lungo, il Velo si strappa. Lì. Dove sta lei.»",
		"yes":"Parlo con chi l’ha vista arrivare","steps":[
			{"help":"Zoe è arrivata a piedi dalla parte del camposanto. Dove è passata, il Velo ha lasciato un orlo.","travel":"Risali i passi di Zoe",
				"seek":[[Vector2(256.,100.),"Osserva","Due file di impronte affiancate, dello stesso piede • Una calda, una fredda"],[Vector2(246.,72.),"Osserva","Un orologio da polso, piccolo • Le lancette vanno una avanti e una indietro"],[Vector2(228.,64.),"Osserva","Un letto d’ospedale, in mezzo all’erba, rifatto • Qui il Velo è sottile, e si sente un bip, lontano, regolare"]],
				"won":"Qualcuno, da qualche parte, la sta aspettando • Tre lumini, sulla strada, tengono aperto il passaggio"},
			{"help":"I lumini si spengono come finisce un giorno: prima quello dell’alba, poi quello di mezzogiorno, per ultimo quello della sera.","travel":"Spegni i tre lumini",
				"puzzle":[[Vector2(234.,78.),"Spegni il lumino della sera","Il lumino della sera era viola"],[Vector2(222.,66.),"Spegni il lumino dell’alba","Il lumino dell’alba era rosa"],[Vector2(230.,72.),"Spegni il lumino di mezzogiorno","Il lumino di mezzogiorno era bianco"]],"order":[1,2,0],"sound":"cloth",
				"hint":"Alba, mezzogiorno, sera.","lost":"I giorni non vanno così • I lumini si riaccendono","won":"Il bip si ferma • Dal varco esce la metà di Zoe che nessuno ha scelto"},
			{"help":"È il Forse di Zoe, e ha paura di tutte e due le risposte. I colpi gli passano attraverso: interrompilo con 3, o spezzalo con due crepe.","travel":"Affronta il Forse",
				"at":Vector2(228.,70.),"from":Vector2(236.,68.),"verb":"Chiedi","call":"Il Forse • «Dopo. Dopo. Posso rispondere dopo?»","pitch":.5,
				"fight":[[[Foe.ECHO,Vector2.ZERO,"Il Forse",Beast.WEEPER,1]]],"won":"Il Forse si scioglie • Il varco è ancora aperto, ma adesso ha due lati"},
			{"help":"Zoe ti aspetta al tavolo. Ha capito da sola.","who":"zoe",
				"say":"«Ero su un letto» dice Zoe. «C’era gente che mi teneva la mano. Ho pensato: non voglio andare, e non voglio restare così. E mi sono alzata, e sono venuta via. In mezzo.»\n\nHa due ombre, a quest’ora. Le guarda, una e poi l’altra.\n\n«È bello qui. Ho visto tutto due volte. Però sono stanca. Tu che faresti?»\n\nNon è una domanda retorica. Aspetta davvero.",
				"choices":[{"row":"«Il giorno. Il sole scotta, ma scotta te.»","fx":{"mark":["zoe_giorno"],"love":8},"then":"Zoe ci pensa. Poi mette la mano sopra la candela, piano, finché dice: «Ahi».\n\nRide. Guarda la mano come se gliel’avessero appena regalata.\n\nUna delle due ombre si alza, le fa un cenno, e se ne va per conto suo. Dieci minuti dopo Zoe dorme, con la faccia sul tavolo."},
					{"row":"«La notte. Hai già dato abbastanza.»","fx":{"mark":["zoe_notte"],"love":7,"fame":1,"sound":"bell","pitch":.8},"then":"Zoe tira un respiro lungo, lunghissimo, e poi si accorge che non ne serve un altro.\n\n«Oh» dice. «È tutto qui?»\n\nLe si sciolgono le spalle. Da qualche parte, molto lontano, qualcuno lascia andare una mano, e piange nel modo giusto: per un pomeriggio.\n\nOrlando le offre il braccio. «Le faccio vedere le stelle, signorina.»"}]},
			{"help":"Piera ha il registro aperto e la penna in mano.","who":"piera",
				"say":[["+zoe_giorno","«Giorno» scrive Piera, e soffia sull’inchiostro. Poi ti mostra la lapide, che Amerigo ha portato qui: la prima data adesso c’è. È quella di ieri.\n\n«La usiamo come tagliere» dice. «Per ora.»"],"«Notte» scrive Piera, e soffia sull’inchiostro.\n\n«È venuta a firmare lei, alle sette in punto. Aveva una faccia… Hai presente quando posi la spesa?» Chiude il libro. «Le ho dato il letto vicino alla finestra.»"],
				"yes":"Il registro torna","end":[70,5,9,true]},
		]},
	"ritorno_colli":{"title":"Lacrime a contratto","icon":"coffin","tint":"a03a2a","giver":"","forced":true,
		"steps":[{"help":"Al Salotto dei Lutti si piange di nuovo a pagamento. Fallo smettere: a Buonriposo c’è chi vuole dormire.","travel":"Riprendi il Salotto","ways":[],"won":""}]},
}
