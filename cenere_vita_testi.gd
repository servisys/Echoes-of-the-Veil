extends RefCounted

# The people of the living ash lands: where they stand and when, what they say
# and the stories they give. How it all works is in contrada_gente.gd and
# contrada_storie.gd; the enemies and the places are in cenere_vita.gd.
const Beast = preload("res://branco.gd")
const Foe = preload("res://valbruma_foe.gd")
const FEAR := ["Dentro, dentro!","Spegnete il fuoco!","Non guardate la cenere!","Alle case!"]
const SPOTS := {
	"fuoco":[Vector2(207.4,-102.2),-2.2,false],"fuoco due":[Vector2(211.4,-105.4),.9,false],"pozzo":[Vector2(212.3,-99.6),-2.,false],
	"forno":[Vector2(217.6,-101.6),1.2,false],"banco":[Vector2(218.6,-98.8),1.4,false],"porta ovest":[Vector2(199.6,-98.6),1.57,false],
	"porta est":[Vector2(225.4,-99.8),-1.57,false],"soglia":[Vector2(206.6,-104.2),-.6,false],"soglia sud":[Vector2(208.8,-96.6),0.,false],
	"casa ovest":[Vector2(206.2,-104.6),0.,true],"casa nord":[Vector2(213.6,-106.4),0.,true],"casa sud":[Vector2(209.2,-96.2),0.,true],
	"zaira":[Vector2(206.6,-99.4),.8,false],"scalpello":[Vector2(-40.6,-108.4),.6,false],"casa scalpellino":[Vector2(-44.6,-110.),0.,true],
	"fornace":[Vector2(-111.6,-86.4),.5,false],"fossa":[Vector2(-105.4,-89.6),.7,false],"strada":[Vector2(38.,-79.),1.57,false],
}
const CORNERS := [Vector2(203.6,-99.2),Vector2(207.6,-99.4),Vector2(210.4,-98.2),Vector2(214.8,-97.8),Vector2(217.4,-99.8),Vector2(220.8,-99.8),Vector2(212.6,-103.2),Vector2(215.6,-104.)]
const FOLK := {
	"matilde":["Matilde","Capo della guardia di vetro","mira",Color(.62,.5,.5),Color("8a8480"),1.06,[[6.,"porta ovest"],[12.5,"fuoco"],[14.,"porta est"],[19.,"fuoco"],[23.,"porta ovest"]]],
	"berardo":["Berardo","Guardia, una volta campione","smith",Color(.5,.48,.56),Color("5a4a44"),1.1,[[7.,"porta est"],[13.,"pozzo"],[15.,"porta ovest"],[20.,"porta est"],[1.,"casa nord"]]],
	"amos":["Amos","Fornaio, prima fonditore","ferry",Color(.95,.85,.72),Color("b8b0a8"),1.02,[[5.,"forno"],[12.,"fuoco due"],[13.5,"forno"],[20.,"fuoco due"],[22.5,"casa nord"]]],
	"casimira":["Casimira","Tiene il conto","mira",Color(.4,.38,.44),Color("e4e0dc"),.95,[[8.,"soglia"],[11.,"pozzo"],[13.,"soglia"],[18.,"fuoco"],[21.5,"casa ovest"]]],
	"orso":["Orso","Compra e vende quello che resta","smith",Color(.8,.6,.35),Color("2a2020"),1.08,[[8.,"banco"],[19.,"fuoco due"],[22.,"casa nord"]]],
	"lucetta":["Lucetta","Sette anni, quasi otto","mira",Color(1.05,.6,.42),Color("a86a3a"),.7,[[8.,"pozzo"],[11.,"soglia sud"],[14.,"banco"],[17.,"pozzo"],[20.,"casa sud"]]],
	"nilo":["Nilo","Figlio di Zaira","ferry",Color(.6,.55,.7),Color("2a1c18"),1.,[[7.,"zaira"],[12.,"forno"],[14.,"zaira"],[21.,"casa sud"]]],
	"tobia":["Tobia","Garzone della scalpellina","smith",Color(.7,.7,.74),Color("8a6a4a"),.98,[[7.,"scalpello"],[20.5,"casa scalpellino"]]],
	"viandante":["Una pellegrina","Cammina verso il mare","mira",Color(.6,.66,.72),Color(1.6,1.6,1.6),1.,[[0.,"strada"]]],
}
const GUARDS := ["matilde","berardo"]
const THERE := {"nilo":"calm","viandante":"@pellegrina"}
const CALLED := [
	["amos","built day","fornace"],["nilo","built day","fossa"],
	["lucetta","@pioggia","casa sud"],["casimira","@pioggia","casa ovest"],["*","@pioggia","casa nord"],
]
# Where somebody waits at night for whoever has something to tell.
const MEET := {"matilde":"fuoco","berardo":"porta est","amos":"fuoco due","casimira":"soglia","orso":"banco","tobia":"scalpello"}
const SERVICES := {
	"amos":[["rest"],["brew"],["gift",30,"Amos fruga sotto il banco del pane, dove nessuno cercherebbe del ferro.\n\n«L’ho fuso io, prima. Quando fondere era ancora un mestiere e non una penitenza. Tienilo tu, che a me pesa.»"]],
	"orso":[["tonic",10],["brew"]],
	"viandante":[["alms"]],
}
const HELLO := {
	"matilde":["«Siamo in undici e abbiamo due spade. Non dirlo in giro: fuori credono che siamo venti.»","«Il vetro taglia da tutte le parti. Per questo ci stiamo in mezzo.»"],
	"berardo":["«Una volta la gente pagava per vedermi combattere. Adesso guardo la strada, gratis.»","«Se senti il vento che si ferma, abbassati.»"],
	"amos":["«La cenere lievita male. Però il pane di ieri lo mangi volentieri, se oggi non c’è.»","«Ho lasciato la fonderia il giorno in cui hanno portato la campana del mio paese.»"],
	"casimira":["«Trecentododici. Oggi nessuno nuovo. È una buona giornata.»","«Io conto. Qualcuno deve farlo, se no diventano un mucchio.»"],
	"orso":["«Tutto usato. Anche io.»","«Se trovi una scarpa, portamela. L’altra ce l’ho.»"],
	"lucetta":["«Lo sai che il colosso russa? Io l’ho sentito.»","«Zaira dice che il vetro è sabbia che ha avuto paura.»"],
	"nilo":["«Le mani mi tremano ancora. Mia madre dice che è il freddo. Fa caldissimo.»","«In fonderia non ci chiamavano. Fischiavano.»"],
	"tobia":["«Ersilia scrive i nomi. Io porto le pietre. I nomi pesano meno, dice lei.»","«Le pietre bianche sono per chi non sa ancora di averne bisogno.»"],
	"viandante":["«Il mare è a sud. Lo riconoscerò: è l’unica cosa che non brucia.»"],
}
# These talk of themselves only.
const SHORT := ["lucetta","viandante"]
const TRADE := {"negromante":"«Qui di morti ce ne sono già abbastanza svegli. Lascia stare.»","paladino":"«Un paladino. Il vetro ti riflette meglio degli altri, hai visto?»","ladro":"«Se cerchi da rubare, sei arrivato tardi di due anni.»","chierico":"«Se preghi, prega piano. Lassù ci sentono.»","druido":"«Dicono che sotto la cenere ci siano ancora i semi. Tu li senti?»","emomante":"«Tieni il sangue lontano dal vetro. Resta la macchia.»","bardo":"«Una canzone! No, aspetta. Prima chiudo la porta, che mi vergogno a piangere.»","guerriero":"«Quella spada l’hai usata oggi. Si vede dal polso.»","mago":"«Il fuoco no. Tutto, ma il fuoco no.»","warlock":"«Anche quelli della fonderia avevano fatto un patto. Non lo avevano letto.»","forgiatore":"«Hai mani da fonditore. Qui è un complimento e un’offesa.»","barbaro":"«Se devi urlare, urla verso ovest.»","ranger":"«Le tracce qui durano un’ora. Poi il vento le conta e le butta via.»"}
const CAMP := [
	"«Vedi quel fumo a ovest, oltre la strada? Fondono campane. Ne fanno maschere, per chi in città non ha più la faccia.»",
	"«I mantici della fonderia non soffiano più. Mastro Ilario adesso urla, e urlare si sente da più lontano.»",
	"«Stanotte niente fumo a ovest. Non mi ricordavo che ci fossero le stelle.»",
	"«Alla fonderia fondono di nuovo campane. Nel verso giusto: dal bronzo alla campana.»",
	"«È tornato il fumo. Non quello buono.»",
]
const NEWS := [
	["#13","«Il Fonditore del forte non batte più. Adesso di notte sento il mio cuore, e non mi piace.»"],
	["#12","«Zaira ha rimesso una finestra. Una. Ci passiamo davanti tutti, con una scusa.»"],
	["+caduto_200","«Madre Fuliggine è morta? Allora i lupi adesso hanno solo fame. È già qualcosa.»"],
	["+nomi_nascosti","«I nomi sulle porte non sono tornati. Eppure tutti dormono meglio. Strano, no?»"],
	["+nomi_scritti","«Ho riscritto il mio nome sulla porta. L’ho sbagliato la prima volta: era tanto che non lo usavo.»"],
	["+volto_dato","«Il colosso ha una faccia! Assomiglia a tutti. Orso dice a lui.»"],
	["+volto_sepolto","«Il re di pietra dorme. Lucetta gli ha lasciato una coperta.»"],
	["+lucetta_salva","«Lucetta gioca a perdersi. Adesso però lascia le briciole.»"],
	["valbruma.free","«Dicono che a Valbruma la Dogana sia vuota. Se è vero, forse un giorno passa di qui un carro.»"],
	["valbruma.again","«A Valbruma i Gabellieri sono tornati. Certe erbe le strappi e ricrescono.»"],
	["valbruma.+voce_nome","«Da Valbruma è arrivato un suono. Quattro rintocchi. Qui le campane non le abbiamo più, e le ho contate lo stesso.»"],
	["sale.free","«A sud, nelle saline, qualcuno ha riaperto le chiuse. Orso dice che il prezzo del sale scende. Orso piange.»"],
]
const BARKS := [
	["lucetta","@lucetta",["Non mi sono persa. Mi sono messa via.","Il vento sa il mio nome?"]],
	["lucetta","",["Il pavimento è lava!","Io sono il colosso. Fermi tutti.","Trecento… trecentouno…"]],
	["*","@pioggia",["Tieni la bocca chiusa.","Un’altra pioggia…"]],
	["guards","again",["Occhi a ovest.","Stanotte non si dorme."]],
	["guards","",["Niente all’orizzonte.","Passo leggero, qui.","Chi va là? Ah."]],
	["*","night",["Senti? Vetro.","Spegni quel lume.","Buona notte, se viene."]],
	["*","built",["Senti che bel bronzo.","Domani tetto nuovo.","Odore di pane, quasi."]],
	["*","free",["Guarda: le stelle!","Nilo è tornato, hai saputo?"]],
	["*","again",["Di nuovo quel fumo…","Bastava così poco."]],
	["*","weak",["Hai sentito? I mantici tacciono."]],
	["*","",["Quanta cenere.","Acqua ce n’è?","Non toccare il vetro.","Che ore saranno?"]],
]

const END := "La cenere, per una volta, scende piano."
const STORIES := {
	"nomi":{"title":"Chi raschia i nomi?","icon":"key","tint":"8a7a9a","giver":"matilde",
		"offer":"Matilde ti mostra una porta. Dove c’era un nome, adesso il legno è chiaro e liscio.\n\n«Ogni notte una. Raschiano il nome di chi ci abita. Il mattino dopo quella persona ha freddo, e non si gira quando la chiami.»\n\n«Io ho il coraggio per i lupi. Per questo mi serve qualcuno che faccia domande.»",
		"yes":"Trovo chi è stato",
		"steps":[
			{"help":"Ogni notte qualcuno raschia un nome da una porta del villaggio di vetro. Guarda le tre case: la polvere di legno dice da che parte è andato.","travel":"Osserva le porte raschiate",
				"seek":[[Vector2(206.8,-103.6),"Osserva","Trucioli sottili, tagliati da destra a sinistra • Una mano vecchia, che non trema"],[Vector2(213.4,-105.8),"Osserva","Non è stato forzato niente • Chi raschia ha bussato, e gli hanno aperto"],[Vector2(209.6,-97.),"Osserva","Dentro la polvere c’è un filo grigio • Lana. Uno scialle"]],
				"won":"Uno scialle grigio, una mano vecchia • Parla con Casimira"},
			{"help":"Solo una persona al villaggio porta uno scialle grigio, e conta i morti ad alta voce.","who":"casimira",
				"say":"Casimira non finge neanche.\n\n«Trecentododici. Tutti gente che aveva il nome sulla porta. Loro vengono di notte e leggono, sai? Leggono, e la mattina dopo uno si alza e cammina verso ovest.»\n\nApre la mano: è piena di trucioli.\n\n«Se non c’è scritto niente, non sanno chi chiamare.»",
				"choices":[{"row":"«E chi hai già nascosto?»","then":"Ti guarda come si guarda un gradino, prima di fidarsi.\n\n«Dietro la chiesa rossa. Il pavimento suona vuoto. Bussa tre volte, piano: hanno paura di chi bussa forte.»","fx":{"love":2}},
					{"row":"«Senza nome si muore lo stesso.»","then":"«Sì» dice. «Ma più tardi.»\n\nPoi, perché ha ottant’anni e nessuno con cui litigare: «Dietro la chiesa. Vai a dirlo a loro.»"}]},
			{"help":"Sotto la chiesa crollata, a sud del villaggio, Casimira nasconde qualcuno. Attento a chi prega ancora lì davanti.","travel":"Raggiungi la chiesa e cerca dove il pavimento suona vuoto",
				"read":[Vector2(107.6,-117.4),"Bussa tre volte"],"head":"Sotto il pavimento",
				"say":"Nove persone, un lume, una fila di ciotole. Sul muro, col carbone, nove nomi scritti piccolissimi.\n\n«Li abbiamo scritti qui dove non passa nessuno» dice una donna. «Per non dimenticarceli noi.»\n\nUn ragazzo tocca il suo. «Se torniamo su, li rimettiamo sulle porte? O restiamo gente senza porta?»",
				"choices":[{"row":"Restate nascosti. Il segreto è mio.","fx":{"mark":["nomi_nascosti"],"lasting":1.4,"love":3},"then":"Spegni tu il lume, uscendo.\n\nChi viene di notte a leggere non troverà niente. La fonderia, se cadrà, ci metterà di più a riempirsi di nuovo: senza nomi non sa chi chiamare."},
					{"row":"Tornate, e scrivete più grande.","fx":{"mark":["nomi_scritti"],"love":9},"then":"Il ragazzo prende il carbone e se lo mette in tasca, come un coltello.\n\nLa sera, sulle porte di vetro, i nomi sono alti una spanna. Da qualche parte, a ovest, qualcuno li leggerà. Che legga."}]},
			{"help":"Matilde aspetta di sapere chi raschiava i nomi.","who":"matilde",
				"say":[["+nomi_nascosti","Le dici che non c’è nessun colpevole da arrestare. Matilde guarda la porta liscia, poi la finestra di Casimira.\n\n«Capisco.» Un silenzio. «Allora il pane in più che chiede ogni sera non è per i gatti.»\n\nSi toglie un guanto e ti stringe la mano."],"Matilde legge le porte, una per una, muovendo le labbra.\n\n«Nove. Ne credevo morti sette.»\n\nSi passa il guanto sulla faccia e ci lascia la cenere. «Da stanotte raddoppio la guardia. Finalmente so per chi.»"],
				"yes":"Fa’ buona guardia","end":[60,3,8,false]},
		]},
	"fonderia":{"title":"La fonderia delle maschere","icon":"castle","tint":"a04a26","giver":"matilde",
		"offer":[["held","«Oltre la strada delle lapidi c’è la vecchia fonderia. Ci facevano campane per tre valli.» Matilde sputa cenere. «Adesso le portano lì per fonderle. Mastro Ilario Mantice ne cola maschere: per quelli di Senzavolto, che non hanno più una faccia da metterci sotto.»\n\n«A lavorare ci manda gente senza nome. C’è anche il figlio di Zaira. Lei non lo sa. Io sì, e non dormo.»\n\n«Guarda dall’alto, prima. Poi fai come ti viene meglio.»"],"«La fonderia tace. Eri tu, vero? Siediti.»"],
		"yes":"Vado a vedere","steps":[
			{"help":"Dalla duna a est della fonderia si vede il cortile. Guarda prima di entrare.","travel":"Sali sulla duna a est della fonderia","skip":"calm",
				"read":[Vector2(-93.4,-90.4),"Osserva"],"head":"La duna",
				"say":"Il forno respira. Tre mantici lo tengono vivo, lontani uno dall’altro, e intorno a ciascuno c’è gente che non alza la testa.\n\nMastro Ilario gira con un mestolo di bronzo fuso lungo quanto te. Quando lo rovescia, per un momento resta sbilanciato.\n\nIn un angolo, una campana ancora intera. Le manca il batacchio. Uno degli uomini, passando, la tocca con due dita, come si tocca un santo.",
				"yes":"Ho visto abbastanza","fx":{"reveal":[Vector2(-112,-92),30.]}},
			{"help":[["+batacchio","Hai il batacchio. Appendilo alla campana nella fossa della fonderia, a est del forno, e suonala: chi lavora lì ricorderà di avere un nome."],"Tre strade: batti Ilario Mantice; spegni i tre mantici, e metà degli uomini se ne andrà; oppure fai suonare l’ultima campana. Il suo batacchio è finito nella chiesa crollata, a est della strada."],
				"travel":"Libera la fonderia a modo tuo","skip":"calm",
				"ways":[[Vector2(103.4,-116.6),"Prendi il batacchio","-batacchio",{"mark":["batacchio"],"sound":"bell","pitch":.5},"Un batacchio di bronzo, annerito • Portalo alla campana della fonderia"],
					[Vector2(-105.8,-91.6),"Appendi e suona","+batacchio",{"free":"campana","mark":["ilario_via"],"sound":"bell","pitch":.8},"La campana suona una volta sola.\n\nGli uomini si fermano. Uno dice piano: «Nilo». È il suo nome: lo prova in bocca, come un dente nuovo. Un altro dice il suo. Poi tutti insieme.\n\nMastro Ilario urla di riprendere il lavoro. Nessuno sa più a chi stia parlando. Resta solo col mestolo, poi lascia cadere anche quello.\n\nIl forno, senza nessuno che soffi, ci mette un’ora a morire."]],
				"won":"La fonderia è libera • Torna da Matilde"},
			{"help":"La fonderia è libera. Dillo a Matilde, al villaggio di vetro.","who":"matilde",
				"say":[["+campana","«L’ho sentita da qui. Una campana.» Matilde ha gli occhi rossi e dà la colpa al fumo, che non c’è. «Se ne sono andati a piedi, e ognuno sapeva dove. Ilario è vivo?»\n\n«Vivo.»\n\n«Allora un giorno torna. Ma quel giorno loro sapranno come si chiamano.»"],["+affamati","«Prima un mantice, poi l’altro. Il fuoco è morto di fame.» Annuisce. «Metà di quei disgraziati è scappata prima che tu entrassi. Li ho visti passare. Uno mi ha salutata.»"],"«Dal cancello, con l’arma in mano.» Matilde ti gira intorno, come per contare i buchi. «Ilario era il più grosso di tutti noi, sai? Da ragazzi. Poi ha trovato qualcuno più grosso a cui obbedire.»"],
				"yes":"E Zaira?","then":"«Guarda tu stesso.»\n\nVicino alla finestra di Zaira c’è un ragazzo magro, seduto. Lei gli parla di vetro, di pane, del tempo. Di qualunque cosa. Non gli lascia la manica.","bye":"Li lascio in pace","end":[90,5,10,true]},
		]},
	"volto":{"title":"Il re senza volto","icon":"skull","tint":"7a6ab0","giver":"casimira",
		"offer":"«Trecentododici li conosco. Uno no.»\n\nCasimira indica a est, dove il colosso guarda il cielo senza occhi.\n\n«Nessuno sa chi fosse. Gli hanno tolto la faccia a colpi di scalpello, e poi hanno tolto la faccia anche a quelli che se la ricordavano. È cominciato da lui, capisci? Il primo Senzavolto è di pietra.»\n\n«Di notte chiede. Io sono vecchia, sento bene solo quello che non vorrei.»",
		"yes":"Vado ad ascoltarlo","steps":[
			{"help":"Il colosso è caduto a est del villaggio di vetro, in fondo alle terre spaccate. Avvicinati alla testa.","travel":"Raggiungi la testa del colosso",
				"read":[Vector2(293.2,-124.4),"Ascolta"],"reach":4.,"head":"Il colosso",
				"say":"Appoggi l’orecchio dove dovrebbe esserci una guancia.\n\n«Avevo una bocca» dice la pietra. «L’hanno portata dove si taglia il nero. Avevo degli occhi: li hanno buttati dove la terra brucia. Avevo una fronte, e qualcuno l’ha messa al sicuro vicino a un altare. Poi si è dimenticato perché.»\n\n«Non voglio tornare re. Voglio sapere chi guardava.»",
				"yes":"Cercherò i pezzi"},
			{"help":"La bocca è alla cava nera, gli occhi sono sull’orlo della fenditura, la fronte è nella chiesa crollata.","travel":"Trova i pezzi del volto",
				"seek":[[Vector2(271.8,-66.8),"Raccogli","La bocca • È socchiusa. Stava per dire qualcosa"],[Vector2(166.4,-80.6),"Raccogli","Gli occhi • Sono caldi, e guardano sempre te"],[Vector2(103.2,-122.8),"Raccogli","La fronte • C’è una ruga sola, profonda. Una preoccupazione vera"]],
				"won":"Hai il volto intero • Riportalo al colosso"},
			{"help":"Rimetti i pezzi sulla testa del colosso, nell’ordine giusto. «Prima ho pensato. Poi ho visto. Poi ho parlato, e mi hanno zittito.»","travel":"Torna alla testa del colosso",
				"puzzle":[[Vector2(291.2,-122.4),"Posa la bocca","La bocca trova il suo posto"],[Vector2(294.6,-122.),"Posa gli occhi","Gli occhi si chiudono, e poi si aprono"],[Vector2(292.2,-127.6),"Posa la fronte","La fronte aderisce alla pietra"]],"order":[2,1,0],"sound":"open",
				"hint":"Comincia dalla fronte, finisci con la bocca.","lost":"I pezzi scivolano via • Non era quello l’ordine","won":"Il volto è completo • Qualcosa si stacca dalla pietra"},
			{"help":"Il Volto non ha un corpo: i colpi gli passano attraverso. Interrompi il suo canto con 3, o spezzalo con due crepe, e per qualche secondo si potrà ferire.","travel":"Affronta il Volto",
				"at":Vector2(290.4,-116.),"from":Vector2(290.4,-111.6),"verb":"Chiama il Volto","call":"Il Volto • «Se non sono stato nessuno, allora nemmeno tu»","pitch":.35,
				"fight":[[[Foe.ECHO,Vector2.ZERO,"Il Volto",Beast.WEEPER,1]]],"won":"Il Volto torna nella pietra • Parlagli"},
			{"help":"Il colosso ha di nuovo una faccia. Che cosa ne sarà, lo decidi tu.","travel":"Torna alla testa del colosso",
				"read":[Vector2(293.2,-124.4),"Parla al re"],"reach":4.,"head":"Il re di pietra",
				"say":"Adesso ha un viso. Non è bello, non è fiero. È il viso di uno che non ha dormito.\n\n«Ricordo. Mi chiesero di cancellare un villaggio dalla mappa, e dissi di no. Così cancellarono me.»\n\n«Se mi lasci questa faccia, chi passa saprà che si poteva dire di no. E quelli laggiù, nella città, verranno a riprendersela. Se mi copri di cenere, dormo, e nessuno verrà.»",
				"choices":[{"row":"Lascia che tutti vedano","fx":{"mark":["volto_dato"],"love":6},"then":"Pulisci la fronte con la manica. Il sole, o quello che ne resta, ci si ferma sopra.\n\nIl giorno dopo qualcuno ha lasciato un pezzo di pane accanto alla guancia."},
					{"row":"Coprilo, e lascialo dormire","fx":{"mark":["volto_sepolto"],"lasting":1.3},"then":"Ci vuole un’ora, con le mani. Alla fine sembra solo una duna.\n\n«Grazie» dice la cenere. O il vento. Da queste parti non fa differenza."}]},
			{"help":"Casimira vuole sapere se può contare trecentotredici.","who":"casimira",
				"say":[["+volto_dato","«Trecentotredici» dice Casimira, e lo scrive. Poi posa il carbone.\n\n«No. Lui no. Lui lo tolgo: quello non è morto, è tornato.» Ride, e la risata la sorprende."],"«Trecentotredici» dice Casimira, e lo scrive piccolo.\n\n«Ci sono morti che vogliono essere ricordati e morti che vogliono riposare. Il guaio è che chiedono a noi.» Ti sistema il colletto, come si fa coi figli."],
				"yes":"Riposa anche tu","end":[70,5,10,true]},
		]},
	"campione":{"title":"L’ultimo incontro","icon":"shield","tint":"b0703a","giver":"berardo","trade":"guerriero",
		"offer":"Berardo ti guarda i piedi, prima delle mani.\n\n«Stai in piedi come uno che ha imparato. Ero campione, a Senzavolto, quando aveva ancora un volto. Ho vinto quaranta volte. La quarantunesima non mi sono presentato: dovevo battermi con mio fratello.»\n\n«Lui adesso porta una maschera di bronzo, e ogni tanto viene alla porta ovest. Chiama me. Io mando Matilde a dire che dormo.»",
		"yes":"Vado io al tuo posto","steps":[
			{"help":"Prima dell’incontro il campione tocca tre cose: il ferro, la terra, l’acqua. Berardo ci tiene.","travel":"Prepara l’incontro",
				"seek":[[Vector2(219.,-100.4),"Tocca il ferro","Il ferro • Un vecchio scudo d’arena, con quaranta tacche"],[Vector2(200.8,-96.6),"Tocca la terra","La terra • Cenere, e sotto, ancora calda, la terra vera"],[Vector2(212.6,-100.2),"Tocca l’acqua","L’acqua • Ti guarda uno che non ha paura. O che la sa portare"]],
				"won":"Sei pronto • Aspettalo alla porta ovest"},
			{"help":"Il fratello di Berardo non viene mai solo. Prima i suoi, poi lui. Tieni la porta: se la perdi, si ricomincia.","travel":"Tieni la porta ovest del villaggio",
				"at":Vector2(198.6,-98.4),"from":Vector2(176.,-93.),"verb":"Chiama l’avversario","call":"Un corno da arena • Arrivano dalla strada","again":"«Basta coi garzoni» • La Maschera di bronzo entra in campo","pitch":1.2,"hold":true,
				"fight":[[[Foe.BLADE,Vector2.ZERO,"Garzone d’arena",Beast.TOLL],[Foe.BLADE,Vector2(2,2.4),"Garzone d’arena",Beast.TOLL]],[[Foe.HEAD,Vector2.ZERO,"La Maschera di bronzo",Beast.CHIEF,1]]],
				"won":"La Maschera cade in ginocchio • La porta ha tenuto"},
			{"help":"L’uomo con la maschera è ancora in ginocchio davanti alla porta ovest.","travel":"Torna alla porta ovest",
				"read":[Vector2(198.6,-98.4),"L’uomo in ginocchio"],"reach":4.,"head":"La maschera di bronzo",
				"say":"La maschera si è crepata. Da sotto esce un respiro corto.\n\n«Finiscila» dice. «È la regola.»\n\nDalla porta, dietro di te, qualcuno tossisce. Berardo è uscito. Non dormiva.",
				"choices":[{"row":"Togligli la maschera","fx":{"mark":["fratello_salvo"],"love":6},"then":"Il bronzo si stacca con un rumore di pane spezzato. Sotto c’è una faccia uguale a quella di Berardo, con più paura.\n\n«Non sei venuto» dice al fratello. «Quarantunesima volta. Non sei venuto.»\n\n«No» dice Berardo. «Meno male.»"},
					{"row":"Rispetta la regola","fx":{"mark":["fratello_caduto"],"fame":3},"then":"È veloce. Berardo guarda fino in fondo, perché anche questo è una regola.\n\nPoi raccoglie la maschera e la butta nel pozzo. Non la sentite toccare l’acqua."}]},
			{"help":"Berardo ha qualcosa da darti.","who":"berardo",
				"say":[["+fratello_salvo","«Dorme in casa mia. Russa. L’avevo dimenticato.»\n\nTi dà lo scudo con le tacche. Ne ha aggiunta una, storta. «Quarantuno. Questa è tua.»"],"«Hai fatto quello che non sapevo fare io. Non so se ringraziarti.»\n\nTi dà lo scudo con le tacche. «Quaranta. L’altra lasciamola dov’è.»"],
				"yes":"Al prossimo incontro","end":[60,5,8,true]},
		]},
	"colata":{"title":"L’ultima colata","icon":"flare","tint":"c08030","giver":"amos","trade":"forgiatore",
		"offer":"Amos ti prende una mano e la gira, come si guarda una forma prima di versare.\n\n«Forgiatore. Allora capisci. Quando ho lasciato la fonderia ho rubato la ricetta: rame, stagno, e una cosa che non si scrive. Con quella una campana parla. Senza, fa solo rumore.»\n\n«Ho ancora un crogiolo, dietro il forno. Mi manca il bronzo buono, e mi manca qualcuno che non tremi.»",
		"yes":"Coliamo","steps":[
			{"help":"Serve bronzo che abbia già suonato. Tre pezzi: ai carri bruciati, al forte caduto, sull’orlo della trincea.","travel":"Raccogli bronzo di campana",
				"seek":[[Vector2(56.6,-68.4),"Raccogli il bronzo","Mezza campanella da carro • Suonava per far spostare i bambini"],[Vector2(-284.8,-79.8),"Raccogli il bronzo","Una scheggia di campana grande • Ha ancora dentro una nota"],[Vector2(-228.6,-109.6),"Raccogli il bronzo","Una campana da capra • Pesa niente, e pesa"]],
				"won":"Hai il bronzo • Torna al forno di Amos"},
			{"help":"Al forno di Amos: prima il rame, che ha pazienza; poi lo stagno, che ha fretta; per ultima la cosa che non si scrive.","travel":"Torna al forno, nel villaggio di vetro",
				"puzzle":[[Vector2(219.4,-103.),"Versa lo stagno","Lo stagno entra e il metallo si schiarisce"],[Vector2(217.4,-103.6),"Versa il rame","Il rame si scioglie piano, rosso come una mela"],[Vector2(216.2,-101.8),"Di’ un nome","Dici un nome. Il bronzo smette di bollire e ascolta"]],"order":[1,0,2],"sound":"gush",
				"hint":"Rame, stagno, e alla fine il nome.","lost":"Il metallo si rapprende • Amos lo rimette sul fuoco senza dire niente","won":"La colata è riuscita • Parla con Amos"},
			{"help":"Il bronzo è pronto, nella sua terra. Amos chiede che forma dargli.","who":"amos",
				"say":"«Senti? Si raffredda e canticchia.» Amos ha gli occhi lucidi e la faccia nera.\n\n«Ce n’è per una cosa sola. Una campana per il villaggio, che chiami la gente a tavola e la svegli se arrivano. O una lama per te, che faccia lo stesso lavoro da un’altra parte.»",
				"choices":[{"row":"Una campana","fx":{"mark":["campana_nuova"],"love":10,"lasting":1.2},"end":[40,4,0,false],"then":"La appendete la sera stessa. Lucetta la suona sette volte, quasi otto.\n\nAmos si toglie il grembiule e piange con metodo, come fa il pane.\n\nDa oggi, se qualcuno si avvicina, il villaggio lo saprà prima."},
					{"row":"Una lama","fx":{"mark":["lama_nuova"]},"end":[40,4,2,true],"then":"Amos batte fino al mattino, e tu con lui.\n\n«Non è la mia arma migliore» dice alla fine. «È la prima che non mi vergogno di dare via.»"}],},
		]},
	"fuliggine":{"title":"Madre Fuliggine","icon":"forest","tint":"5a6a4a","giver":"orso","trade":"ranger",
		"offer":"Orso alza un orlo del mantello. Sotto, una cicatrice in quattro righe.\n\n«La chiamano Madre Fuliggine. È grande come un vitello e non lascia impronte: lascia impronte vecchie. Cammina sulle tracce di ieri, sempre. Capisci? Sempre. È più furba di me.»\n\n«Tu leggi la terra, si vede da come non la guardi. Ti pago per la pelle. O per una buona storia.»",
		"yes":"Seguo le tracce","steps":[
			{"help":"Chi cammina sulle proprie tracce prima o poi sbaglia. Tre punti: il bosco arso, la strada per la trincea, la duna sotto il forte.","travel":"Leggi le tracce",
				"seek":[[Vector2(-179.4,-84.8),"Leggi la terra","Impronte doppie • La seconda è più profonda: porta qualcosa in bocca"],[Vector2(-216.,-99.6),"Leggi la terra","Qui si è fermata • Peli piccoli, chiari. Non sono i suoi"],[Vector2(-252.6,-88.6),"Leggi la terra","Quattro cuccioli, uno zoppo • Ecco che cosa portava"]],
				"won":"Ha dei piccoli • La tana è a nord del forte, dove la duna è cava"},
			{"help":"Madre Fuliggine è una predatrice di rango: aggira, morde da dietro, e a metà vita si allontana per riprendere fiato. Non lasciarla riposare.","travel":"Raggiungi la tana, tra la trincea e il forte",
				"at":Vector2(-261.6,-100.4),"from":Vector2(-261.,-106.),"verb":"Fischia","call":"Il vento si ferma • Madre Fuliggine esce dalla cenere","pitch":.4,"sound":"howl",
				"fight":[[[Foe.PREY,Vector2.ZERO,"Madre Fuliggine",Beast.ALPHA,2],[Foe.PREY,Vector2(3,2),"Figlio di Fuliggine",Beast.WOLF]]],"won":"Madre Fuliggine è a terra • Respira ancora"},
			{"help":"È ferita, davanti alla tana. Dietro di lei qualcosa guaisce.","travel":"Avvicinati alla tana",
				"read":[Vector2(-261.6,-100.4),"Avvicinati"],"reach":4.,"head":"La tana",
				"say":"Non ringhia più. Si è messa di traverso, tra te e il buco nella duna.\n\nDentro ci sono otto occhi. Due non ti guardano: guardano lei.",
				"choices":[{"row":"Abbassa l’arma","fx":{"mark":["fuliggine_viva"],"love":3},"then":"Ti allontani camminando all’indietro, sulle tue stesse impronte.\n\nDa quella notte, attorno al villaggio, si trovano tracce vecchie di un giorno. E nessun’altra."},
					{"row":"Finisci il lavoro","fx":{"mark":["fuliggine_morta"],"coins":60},"then":"È un lavoro, e lo finisci.\n\nI piccoli li senti fino alla strada. Poi il vento copre anche quello."}]},
			{"help":"Orso aspetta una pelle, o una buona storia.","who":"orso",
				"say":[["+fuliggine_viva","Gli racconti tutto. Orso ascolta col mento sulle mani, come Lucetta.\n\n«E lei dov’è adesso?»\n\n«Dove siamo stati ieri.»\n\nOrso ride fino a tossire. «Questa vale più della pelle. La rivendo a dieci corone a testa.»"],"Orso accarezza la pelle contropelo. Poi si ferma.\n\n«Quattro righe» dice. «Le avrei fatte uguali, per i miei.» La piega, e non la mette sul banco."],
				"yes":"Buoni affari","end":[70,5,5,true]},
		]},
	"ritorno":{"title":"Il forno è di nuovo acceso","icon":"castle","tint":"a03a2a","giver":"","forced":true,
		"steps":[{"help":"Alla fonderia qualcuno ha riacceso il forno e cerca altri nomi. Finché soffia, nessuno lavora più al bronzo.","travel":"Riprendi la fonderia","ways":[],"won":""}]},
}
