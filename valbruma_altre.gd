extends RefCounted

# More stories for living Valbruma, written as data like those of the other
# lands (contrada_storie.gd). The older ones are by hand in valbruma_storie.gd.
const Foe = preload("res://valbruma_foe.gd")
const Beast = preload("res://branco.gd")
# Where who is needed waits after dark.
const MEET := {"fosco":"banco","lapo":"legnaia","tino":"scuola","ines":"scuola"}
const NEWS := [
	["+chiodi_tetti","«Sai i lucchetti dei Gabellieri? Adesso tengono su il mio tetto. Fosco dice che è il lavoro più onesto che abbiano mai fatto.»"],
	["+chiodi_campanella","«Alla scuola c’è una campanella nuova. L’ha fatta Fosco coi lucchetti. Suona un po’ chiuso, ma suona.»"],
	["+compiti_finiti","«La maestra ha dato dieci. A tutti! Sulla lavagna, da sola. Poi il gessetto si è posato e non si è più mosso.»"],
	["+compiti_continua","«Tino tiene la scuola aperta. Lui detta, il gessetto corregge. Ines dice che impara anche lei.»"],
	["+albero_targa","«Il novantaduesimo albero ha una targa, e sulla targa non c’è scritto niente. Ines ci passa davanti tutti i giorni, piano.»"],
	["+albero_ombra","«Sotto l’albero nuovo hanno messo una panca. Oria dice: finché nessuno se lo prende, fa ombra a tutti.»"],
]
const TALES := {
	"lucchetti":{"title":"Trecento lucchetti","icon":"lock","tint":"c08a5a","giver":"fosco",
		"offer":"Fosco batte un colpo sull’incudine, poi un altro, più piano del dovuto.\n\n«Il ferro è onesto. Io no. Non sempre.» Prende un lucchetto dal cesto dei rottami. Sul fondo c’è un punzone: una F.\n\n«Trecento ne ho fatti, per i Gabellieri. Ho detto: sono lucchetti. Chi compra un lucchetto chiude quello che vuole.» Lo posa. «Poi un giorno è passato un carro, e il mio lucchetto era sulla porta di dietro. E da dentro qualcuno tossiva.»\n\nNon ti guarda.\n\n«Ce ne sono ancora in giro. Sulla strada delle vigne. Io li riconosco dal rumore.»",
		"yes":"Li apro tutti","steps":[
			{"help":"I Gabellieri hanno abbandonato casse e catene lungo la strada delle vigne, a levante. Cerca i lucchetti con la F.","travel":"Cerca i lucchetti sulla strada a levante",
				"seek":[[Vector2(34.,83.),"Apri il lucchetto","Una cassa di scarpe, spaiate • Sotto, un biglietto: «pegno»"],[Vector2(52.,83.),"Apri il lucchetto","Una catena lunga dodici passi, con dodici anelli • Vuoti, e larghi quanto un polso"],[Vector2(72.,84.),"Apri il lucchetto","Una gabbia piccola • Dentro un merlo impagliato male, e una penna da scrivano"]],
				"won":"Tre lucchetti, tre F • E sulla strada qualcuno che li rivuole"},
			{"help":"Gli uomini della Dogana tengono al loro ferro. Riprenditi la strada.","travel":"Affronta chi rivuole i lucchetti",
				"at":Vector2(62.,83.5),"from":Vector2(70.,84.),"verb":"Butta i lucchetti nel fosso","call":"«Quella è roba della Dogana! Li ha fatti il vostro fabbro, chiedeteglielo!»","pitch":.8,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Gabelliere"],[Foe.BLADE,Vector2(2.,0),"Gabelliere"]],[[Foe.HEAD,Vector2(-1.6,0),"L’Uomo delle Chiavi"],[Foe.PREY,Vector2(2.4,0),"Cane da carro"]]],"again":"Un mazzo di chiavi suona nella polvere • Ne arrivano altri","won":"L’Uomo delle Chiavi lascia cadere il mazzo • Trecento chiavi, e su ognuna una F"},
			{"help":"Riporta a Fosco i lucchetti e le chiavi.","who":"fosco",
				"say":"Fosco apre e chiude il primo lucchetto. Clic. Clic. Non si inceppa.\n\n«Lavoro ben fatto» dice. Lo dice come si dice una brutta notizia.\n\nLi butta nella forgia, uno per volta. Ci mettono molto a cedere.\n\n«È buon ferro» dice. «Non ha colpa. Adesso però deve diventare qualcosa, e non mi fido di me. Dimmelo tu.»",
				"choices":[{"row":"«Chiodi. Per i tetti di chi hai chiuso fuori»","fx":{"mark":["chiodi_tetti"],"love":8},"end":[40,4,2,false],"then":"Trecento lucchetti, novecento chiodi.\n\nFosco li porta casa per casa, di sera, e li pianta lui. Non dice perché. Qualcuno lo sa e gli offre da bere, qualcuno lo sa e non glielo offre. Lui pianta lo stesso.\n\n«Uno per ogni notte» ti dice. «Finisco fra due anni e mezzo. Va bene così.»"},
					{"row":"«Una campanella per la scuola»","fx":{"mark":["chiodi_campanella"],"love":7,"fame":1},"end":[40,4,2,true],"then":"La cola quella notte. Il suono è un po’ sordo, come una voce dietro una porta.\n\n«Le è rimasto il vizio» dice Fosco.\n\nTino la suona per primo. Una volta, due, dieci. A ogni colpo il suono è un po’ più aperto.\n\n«Ecco» dice Fosco, e si volta verso la forgia, dove c’è fumo. «Deve solo abituarsi.»"}]},
		]},
	"compiti":{"title":"Paura della maestra","icon":"script-text","tint":"a8b8d8","giver":"tino","if":"notte:100",
		"offer":"Tino controlla che non ci sia nessuno, poi ti tira per la manica.\n\n«Tu che hai trovato chi suonava di notte. C’è un’altra cosa. Alla scuola.» Deglutisce. «La maestra è andata via con la nebbia, prima che nascessi. Ma i compiti ci sono lo stesso. Tutte le mattine. Scritti sulla porta, col gesso.»\n\nTi mostra un foglietto tutto stropicciato.\n\n«Oggi c’è scritto: TINO, SEI IN RITARDO. Io non le ho mai detto come mi chiamo.»",
		"yes":"Facciamo i compiti","steps":[
			{"help":"Il gessetto scrive in giro per il villaggio. Trova gli altri compiti: vicino alla scuola, al mulino e verso la strada a nord.","travel":"Cerca le scritte di gesso",
				"seek":[[Vector2(3.4,91.6),"Leggi","«Tino: conta fino a cento. Senza saltare il settanta»"],[Vector2(-3.4,101.),"Leggi","«Ines: finisci la frase. Quando sarò grande»  • Il gesso è vecchio di trent’anni"],[Vector2(0.,76.5),"Leggi","«Oria: smetti di suggerire» • Questo è vecchissimo"]],
				"won":"Ha insegnato a tutti, qui • E non ha mai finito l’ultima lezione"},
			{"help":"Il gessetto ha scritto tre parole per terra, intorno alla scuola. Ines le ricorda da bambina: «La campanella dice sempre: entrare, stare, andare». Toccale nell’ordine di una lezione.","hint":"Prima entrare, poi stare, per ultimo andare.","travel":"Torna alle parole intorno alla scuola",
				"puzzle":[[Vector2(2.6,94.6),"Tocca «ANDARE»","La parola trema • Come chi non vuole"],[Vector2(-2.6,88.4),"Tocca «ENTRARE»","Un rumore di zoccoli piccoli, tanti"],[Vector2(2.6,86.),"Tocca «STARE»","Silenzio. Il silenzio di quando la maestra si volta"]],
				"order":[1,2,0],"sound":"cloth","lost":"Una riga di gesso, severa, sotto i tuoi piedi: «RIFARE»","won":"Il gessetto si alza da terra e scrive in aria: «BENE. SEDUTI»"},
			{"help":"La nebbia che si portò via la maestra è tornata a prendersi anche il gessetto. Resta davanti alla scuola finché la lezione non finisce.","travel":"Difendi la lezione",
				"stand":[Vector2(0.,90.),"Siediti e ascolta"],"radius":6.,"time":32.,"every":12.,"from":Vector2(0.,78.),
				"waves":[[[Foe.PREY,Vector2(-2.,0),"Lupo di nebbia"],[Foe.PREY,Vector2(2.,0),"Lupo di nebbia"]],[[Foe.HEAD,Vector2.ZERO,"Chi portò via la maestra"],[Foe.SINGER,Vector2(2.4,0),"Chi cancella"]]],
				"call":"Il gessetto comincia: «Tema. Che cosa è rimasto»","run":"Resta davanti alla scuola","lost":"La nebbia ha cancellato la lavagna • Il gessetto ricomincia da capo, paziente. Riprova","won":"La campanella non c’è, ma suona • Fine dell’ora"},
			{"help":"Tino è vicino alla scuola. Il gessetto gli gira intorno alla testa, e aspetta.","who":"tino",
				"say":"Sulla porta, col gesso, c’è scritto: DOMANDE?\n\nTino alza la mano. La tiene su con l’altra, perché trema.\n\n«Signora maestra» dice. «È morta?»\n\nIl gessetto resta fermo. Poi scrive, piccolo: SÌ. E sotto: NON SI DICEVA MAI, IN CLASSE. BRAVO.\n\nTino ti guarda. «Vuole sapere se può andare» dice. «Io non lo so se si può dire di sì a una maestra.»",
				"choices":[{"row":"«Dille che avete imparato»","fx":{"mark":["compiti_finiti"],"love":9},"end":[45,4,2,true],"then":"«Abbiamo imparato» dice Tino. «Quasi tutto. Il settanta ancora no.»\n\nSulla porta i nomi compaiono uno per uno. Oria, Ines, Lapo, Fosco. Accanto a ciascuno: dieci. Accanto a Tino: dieci, e una stellina.\n\nPoi: PUOI TENERE IL GESSO.\n\nGli cade in mano. È tiepido."},
					{"row":"«Chiedile di restare a correggere»","fx":{"mark":["compiti_continua"],"love":7},"end":[45,4,2,false],"then":"«Può restare?» chiede Tino. «Ma senza sgridare.»\n\nIl gessetto ci pensa. Scrive: POCO.\n\nIl giorno dopo Tino è in piedi davanti a cinque sedie. Detta. Ines scrive, Lapo scrive, e ogni tanto sul foglio di Lapo compare una correzione. «Ma l’ho scritto giusto!» dice Lapo.\n\nSEI SICURO?, dice il gesso.\n\nNo, non era sicuro."}]},
		]},
	"novantadue":{"title":"Il novantaduesimo albero","icon":"tree","tint":"90c890","giver":"lapo","if":"campana:100",
		"offer":"Lapo ha l’ascia sulla spalla, girata col taglio verso di sé.\n\n«Oria ha piantato novantun alberi. Uno per ogni nato. Io li conosco tutti, ci giro intorno per lavoro. E stamattina ce n’era uno in più.»\n\nSi gratta la barba.\n\n«Non un germoglio. Un albero. Alto come me. Senza targa. Io gli alberi senza nome li taglio, è il patto. Ho alzato l’ascia, e…» Abbassa la voce. «Ha tirato indietro i rami. Come un bambino che si copre la faccia.»",
		"yes":"Vengo a vedere","steps":[
			{"help":"L’albero nuovo è vicino al bosco dei nati, a ponente. Prima guarda intorno: la legnaia, la soglia del bosco, la quercia grande.","travel":"Cerca nel bosco, a ponente",
				"seek":[[Vector2(-34.,92.),"Osserva","Orme di radici • Ha camminato. Poco, per notte, per non farsi vedere"],[Vector2(-36.,87.),"Osserva","Un nido caduto, rimesso su un ramo basso • Con molta cura e poca esperienza"],[Vector2(-41.,104.6),"Osserva","Fra le radici della quercia, una buca vuota • Qualcuno ha dormito qui molti anni, prima di decidersi"]],
				"won":"Non l’ha piantato nessuno • È venuto da solo, a mettersi in fila con gli altri"},
			{"help":"Se è un albero dei nati, Oria deve saperlo.","who":"oria",
				"say":"Oria conta sulle dita. Arriva a novantuno e si ferma.\n\n«Non è mio» dice. Poi piega la testa, come quando ascolta la campana. «Ma una volta mia madre me lo disse. Io piantavo dopo che erano nati. Prima di me, in tempi più pazienti, l’albero arrivava PRIMA. E il villaggio lo sapeva, e preparava la culla.»\n\nGuarda dall’altra parte della piazza, dove Ines tesse. Tesse una cosa piccola.\n\n«Ah» dice Oria. «Ah, ma guarda.» E poi, brusca: «I lupi lo sentono, un albero così. Che fai ancora qui?»",
				"yes":"Corro"},
			{"help":"I lupi del fondo hanno sentito odore di cosa nuova. Tienili lontani dall’albero.","travel":"Difendi l’albero nuovo",
				"at":Vector2(-52.,103.),"from":Vector2(-62.,103.),"verb":"Mettiti davanti all’albero","call":"L’albero ti posa un ramo sulla spalla • Dal bosco, occhi","pitch":.6,
				"fight":[[[Foe.PREY,Vector2(-2.,0),"Lupo del fondo"],[Foe.PREY,Vector2(2.,0),"Lupo del fondo"]],[[Foe.HEAD,Vector2(-1.6,0),"La Vecchia Lupa",Beast.ALPHA],[Foe.PREY,Vector2(2.4,0),"Lupo del fondo"]]],"again":"Un ramo si allunga e fa lo sgambetto a uno • Impara in fretta","won":"La Vecchia Lupa annusa l’albero, a lungo • Poi annusa verso il villaggio, e se ne va. Una madre sa"},
			{"help":"Lapo aspetta, con una targa di legno in mano e nessuna idea di che cosa scriverci.","who":"lapo",
				"say":"«Allora è per il figlio di Ines» dice Lapo. Si siede su un ceppo. «Ines lo sa?»\n\nLo sa. Non l’ha detto a nessuno: il primo nato dopo la nebbia. Ha paura che a dirlo si spaventi e torni indietro.\n\nLapo rigira la targa.\n\n«Io i nomi li ho sempre trovati già scritti. Questa è vuota. E se la appendo, lo sanno tutti. E se non la appendo, e un giorno passo di qui distratto…» Guarda l’ascia.",
				"choices":[{"row":"«Appendila vuota. È già qualcuno»","fx":{"mark":["albero_targa"],"love":9},"end":[50,5,2,true],"then":"Lapo la appende con un chiodo piccolo, chiedendo permesso.\n\nVuota.\n\nIl giorno dopo, sotto l’albero, c’è una mela. Il giorno dopo un sonaglio, un paio di scarpine, un cucchiaio di legno fatto con l’accetta e quindi enorme.\n\nInes passa, vede tutto, e si mette una mano sulla pancia. Nessuno ha detto niente. Lo sanno tutti."},
					{"row":"«Niente targa. Una panca, e un segreto»","fx":{"mark":["albero_ombra"],"love":8},"end":[50,4,2,false],"then":"Lapo fa la panca. Ci mette tre giorni, e la fa larga: «per quando saranno in due».\n\nInes ci si siede la sera, a tessere. L’albero sposta i rami per farle luce.\n\n«Sai mica perché questo non l’hai tagliato?» gli chiede.\n\n«Era storto» dice Lapo.\n\n«È drittissimo, Lapo.»\n\n«Allora me ne sarò dimenticato» dice lui, e le porta un cuscino."}]},
		]},
}
