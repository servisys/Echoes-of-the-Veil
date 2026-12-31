extends RefCounted

# The great stories of the Sea Without Water, for heroes from level 25 on
# (how a story is written: contrada_storie.gd). With those of Largo, the Alba,
# the Nevi Mute and the Bassa they follow one thread: somebody without a name
# has bought a shore, a face, a birthday, a voice, and is not finished.
const Foe = preload("res://valbruma_foe.gd")
const Beast = preload("res://branco.gd")
const NEWS := [
	["+speranza_scesa","«Quarantuno persone in più, a Bonaccia. Asciutte! Chiedono tutte che anno è, e poi chiedono di risederci.»"],
	["+speranza_va","«La notte, se metti l’orecchio per terra, passa una nave. Amilcare segna l’ora. Non è mai in ritardo.»"],
	["+orizzonte_su","«Hai visto in fondo? C’è una riga. L’orizzonte! Era lì che mancava, e noi a dire: che strano, oggi il mondo pende.»"],
	["+orizzonte_scatola","«Corinna ha l’orizzonte in una scatola. La domenica lo apre un momento, e ci mettiamo tutti dritti.»"],
]
# What stays in the land afterwards: condition, what, where, tint, words.
const TRACES := [
	["+speranza_scesa","panche",Vector2(-39.,10.6),"c8b088","BENTORNATI"],
	["+speranza_va","cartello",Vector2(4.,42.),"7ab0c8","BANCHINA 3"],
	["+orizzonte_su","riga",Vector2(8.,-44.),"bfe4ff",""],
	["+orizzonte_scatola","scatola",Vector2(-52.,3.4),"bfe4ff",""],
]
const TALES := {
	"mare_arrivi":{"title":"Una nave in arrivo","icon":"waves","tint":"7ab0c8","giver":"amilcare","level":25,
		"soon":"Amilcare rilegge una riga, e la copre con la mano.\n\n«No, niente. Un errore di trascrizione.» Ti misura con gli occhi, come si misura una banchina. «Quando sarà più robusto gliela faccio leggere.»",
		"offer":"Amilcare ha la penna in mano da un’ora, e la penna trema.\n\n«Devo scrivere una cosa, e non mi riesce. In ventisei anni non ho mai usato questa colonna.» Ti gira il registro. In alto c’è scritto: ARRIVI. Sotto è tutto bianco.\n\n«La Speranza. Quarantuno passeggeri. Stanotte ha chiesto l’ormeggio alla banchina tre. Tre colpi di campana, regolamentari. Io mi sono affacciato e non c’era niente.»\n\nAbbassa la voce.\n\n«Non c’era niente SOPRA. La campana veniva da sotto.»",
		"yes":"Vado a vedere sotto","steps":[
			{"help":"La campana suona lungo la vecchia rotta, in mezzo al fondo del mare fra Bonaccia e il Cantiere. Cercane le tracce, da nord a sud.","travel":"Cerca la nave sotto il sale",
				"seek":[[Vector2(2.,-40.),"Ascolta","Il sale vibra sotto i piedi • Uno, due, tre colpi. Poi qualcuno tossisce"],[Vector2(12.,-12.),"Osserva","Una scia, ma al contrario: il sale si alza in mezzo e scende ai lati • Qualcosa ci passa sotto, tutte le notti"],[Vector2(4.,34.),"Raccogli","Una cima d’ormeggio esce dal sale, tesa • Dall’altra parte tirano"]],
				"won":"La Speranza naviga ancora, dentro il sale • Le manca solo qualcuno che le faccia luce"},
			{"help":"Una nave alla cieca segue la prima luce che vede. Prendi la lanterna dove suona la campana e corri verso sud, da un segnale all’altro, prima che ti passi sotto. A piedi: il cavallo ha paura.","travel":"Raggiungi la campana, a nord",
				"race":[Vector2(4.,-38.),"Alza la lanterna"],"gates":[Vector2(8.,-28.),Vector2(2.,-16.),Vector2(8.,-3.),Vector2(3.,10.),Vector2(8.,22.),Vector2(4.,34.)],"time":27.,"tint":"ffd890",
				"call":"Il sale si gonfia alle tue spalle • Corri davanti alla prua!","run":"Corri da una luce all’altra, prima che la nave ti raggiunga","lost":"La nave ti passa sotto, piano, e chiede scusa • Riprova dalla campana","won":"Uno scricchiolio lungo come una strada • La Speranza è ferma sotto la banchina tre"},
			{"help":"Hai in mano la cima. Resta nel cerchio e tira finché la nave non viene su: chi è annegato lì intorno non vuole che qualcuno arrivi, visto che loro no.","travel":"Prendi la cima, a mezzogiorno",
				"stand":[Vector2(4.,34.),"Tira la cima"],"radius":5.5,"time":42.,"every":13.,"from":Vector2(4.,24.),
				"waves":[[[Foe.BLADE,Vector2(-2.,0),"Chi non è arrivato",Beast.DROWNED],[Foe.BLADE,Vector2(2.,0),"Chi non è arrivato",Beast.DROWNED]],[[Foe.HEAD,Vector2.ZERO,"Nostromo di nessuno",Beast.FERRYMAN]],[[Foe.BURIED,Vector2(-2.,0),"Mano nel sale"],[Foe.SINGER,Vector2(2.,-1.),"Chi chiama dal fondo",Beast.WEEPER]]],
				"call":"Tira! • Il sale si crepa in una riga dritta","run":"Resta nel cerchio e tira la cima","lost":"La cima ti scappa di mano • La nave aspetta. Ormai è pratica","won":"Prima l’albero, poi il ponte, poi le facce • Quarantuno persone ti guardano, bagnate di sale"},
			{"help":"La nave non è governata da nessuno di quei quarantuno. Al timone c’è chi l’ha tenuta sotto per ventisei anni. Il remo colpisce dritto: scansati di lato. Subito dopo spazza dietro di sé: resta davanti.","travel":"Sali incontro al nocchiero",
				"at":Vector2(6.,40.),"from":Vector2(6.,34.),"verb":"Chiama il nocchiero","call":"Il Nocchiero di Sale • «Finché si naviga, nessuno è morto. Chi ha acceso quella luce?»","again":"«Torni a bordo. Tutti a bordo.»","pitch":.4,
				"fight":[[[Foe.BLADE,Vector2(-2.4,0),"Marinaio di sale",Beast.SALT],[Foe.BLADE,Vector2(2.4,0),"Marinaio di sale",Beast.SALT]],[[Foe.OFFICER,Vector2.ZERO,"Il Nocchiero di Sale",Beast.FERRYMAN,1]]],
				"boss":{"song":["Rotta costante",3],"life":1.,"stuck":"Il remo è entrato nel sale fino al manico • Colpisci!",
					"blows":[["spear",false,9.,0.,1.15,false,"Remo dritto • Scansati di lato",true],["tail",false,6.,0.,1.1,false,"Colpo di poppa • Resta davanti a lui"],["ring",false,7.8,3.,1.35,false,"Virata • Entra accanto a lui"],["ring",true,3.2,0.,1.15,true,"Remo a picco • Esci: resterà piantato"]],
					"second":{"say":"Il Nocchiero • «Uomo in mare! Tutti in mare!»   Via dalle pozze di salamoia","call":[[Foe.BLADE,Vector2(-3.2,2.),"Marinaio di sale",Beast.SALT],[Foe.BURIED,Vector2(3.2,2.),"Mano nel sale"]],"pools":3,"cold":true,"word":"Via dalla salamoia"}},
				"won":"Il nocchiero lascia il timone • Le dita restano lì, chiuse, ancora un momento"},
			{"help":"I passeggeri aspettano che qualcuno dica loro che cosa è successo. Tocca a te.","travel":"Parla ai passeggeri",
				"read":[Vector2(6.,38.),"Parla ai passeggeri"],"reach":5.,"head":"La Speranza",
				"say":"Quarantuno persone vestite a festa di ventisei anni fa. Un bambino ha ancora in mano mezza mela, e la mela è fresca.\n\n«Siamo in ritardo?» chiede una signora.\n\nSul ponte c’è il cappello del nocchiero. Dentro, scritto a matita: «Il mare sta andando via. Se arriviamo adesso, si voltano. Se si voltano, è finita. Allora non arriviamo.» E sotto, ogni anno, la stessa parola: «Ancora.»\n\n«Possiamo scendere?» chiede la signora. «Oppure…» Guarda il sale, guarda suo marito, che è giovane, e lo sarà finché sta a bordo.",
				"choices":[{"row":"«Siete arrivati. Scendete.»","fx":{"mark":["speranza_scesa"],"love":8},"then":"Scendono piano, tenendosi per mano. A ogni passo invecchiano un po’, tutto insieme, come quando si entra in casa e ci si toglie il cappotto.\n\nLa signora arriva in fondo con i capelli bianchi. Si gira verso il marito. Li ha bianchi anche lui.\n\n«Ecco» dice, sollevata. «Così è giusto.»\n\nIl bambino, che adesso ha trentaquattro anni, finisce la mela."},
					{"row":"«Andate dove volete. La rotta è libera.»","fx":{"mark":["speranza_va"],"fame":1},"then":"Si guardano. Nessuno scende.\n\n«Allora» dice la signora al bambino, «dove si va?»\n\nIl bambino indica un punto qualsiasi. È il primo che sceglie la rotta, in ventisei anni, e sceglie malissimo: dritto contro il sole.\n\nLa Speranza torna sotto, con tutte le luci accese. Dagli oblò salutano. Si divertono da morire, e poi basta."}]},
			{"help":"Amilcare aspetta di sapere che cosa scrivere.","who":"amilcare",
				"say":[["+speranza_scesa","Amilcare ha messo il cappello buono. Scrive quarantuno nomi, uno sotto l’altro, e per ognuno alza la testa e guarda la faccia.\n\nAlla fine asciuga la pagina con la manica, si accorge di averla macchiata, e non gli importa.\n\n«Arrivati» dice. «Sa quante volte ho fatto le prove, per scrivere questa parola? Con la doppia erre.»"],"«In transito» scrive Amilcare. Ci pensa. Aggiunge: «Regolare.»\n\nPoi posa la penna.\n\n«Lo sa, io li credevo morti. Tutti. Ogni sera, da solo, qui. E invece erano in ritardo.» Si soffia il naso. «Nel mio mestiere, è una differenza enorme.»"],
				"yes":"Buon lavoro, Amilcare","end":[140,5,9,true]},
		]},
	"mare_passeggero":{"title":"Il passeggero senza valigia","icon":"compass-rose","tint":"bfe4ff","giver":"corinna","if":"free","level":26,
		"soon":"Corinna guarda il fondo del mare con la testa piegata.\n\n«Non ti sembra che penda, il mondo, da quella parte?» Scuote la testa. «Lascia stare. È una cosa grossa, e tu sei ancora in crescita.»",
		"offer":"Corinna non ha il dito per aria. È la prima volta.\n\n«Vieni qui. Mettiti dove sto io. Guarda in fondo.» Guardi. Sale, sale, cielo. «Che cosa manca?»\n\nCi metti un po’. Poi ti viene il mal di mare, da fermo.\n\n«La riga» dice. «Fra il sale e il cielo c’era una riga. L’orizzonte. Una cosa che non serve a niente, finché ce l’hai.» Si tiene al palo. «È sparita la notte che hai chiuso il Cantiere. Qualcuno aveva un conto aperto, là, ed è venuto a ritirare.»",
		"yes":"Vado a vedere chi ha comprato","steps":[
			{"help":"Capitan Domani vendeva posti. Ma teneva anche un registro di spedizioni. Fruga fra quello che resta del Cantiere delle Promesse.","travel":"Cerca fra le carte del Cantiere",
				"seek":[[Vector2(60.,-20.),"Fruga","Matrici di biglietti, quaranta, tutte uguali • La quarantunesima dice: «Posto zero. Il passeggero non ha valigia. Non ha neanche il resto»"],[Vector2(38.,-22.),"Leggi","«Spedire: una riva, una. Quella di là. Imballare con cura, non piegare» • Pagato in anticipo, con moneta di nessun paese"],[Vector2(50.,-8.),"Osserva","Orme che arrivano allo sportello • Non si vede da dove. E una sola persona che le ha fatte tutte e due, sinistra e sinistra"]],
				"won":"Qualcuno ha comprato l’orizzonte • E Guido stava in coda proprio dietro di lui"},
			{"help":"Guido ha fatto nove anni di coda con la valigia in mano. Le facce se le ricorda tutte.","who":"guido",
				"say":"«Il posto zero! Certo. Un signore educatissimo.» Guido cerca di ricordarselo, e più ci prova più aggrotta la fronte. «Alto… no. Coi baffi… no. Aveva una faccia… ecco, no. Non l’aveva. Me ne sono accorto dopo, tornando a casa.»\n\n«Mi ha chiesto: com’è, aspettare qualcosa? Gli ho detto: è una rottura di scatole. E lui: sì, ma COM’È? Voleva proprio saperlo. Prendeva appunti.»\n\nRabbrividisce.\n\n«Mi ha detto: grazie, questa la compro. E da quel giorno non ho più avuto il mal di mare. Ti sembra una cosa da comprare?»",
				"yes":"Dove andava, di solito?","then":"«Di là. Verso il fondo. Lasciava una lucina, come una lumaca. Dorme vicino agli scafi, quella luce: se la svegli, torna a casa. Tutti tornano a casa, no?»"},
			{"help":"La luce che il passeggero si è lasciato dietro torna da lui, se qualcuno le cammina accanto. Stalle vicino: da sola si spegne. Lungo la strada c’è chi la vuole per sé.","travel":"Sveglia la luce fra gli scafi",
				"follow":[Vector2(45.,10.),"Sveglia la luce"],"path":[Vector2(47.,20.),Vector2(38.,24.),Vector2(26.,22.),Vector2(12.,20.),Vector2(6.,8.),Vector2(6.,-8.),Vector2(8.,-22.)],
				"ambush":{1:[[Foe.BLADE,Vector2(-2.,0),"Marinaio senza nave",Beast.DROWNED],[Foe.BLADE,Vector2(2.,0),"Marinaio senza nave",Beast.DROWNED]],4:[[Foe.HEAD,Vector2(0,-2.),"Contrabbandiere di luci",Beast.CHIEF],[Foe.BLADE,Vector2(2.4,-1.),"Spallone",Beast.TOLL]]},
				"words":{0:"La luce si stiracchia, ti gira intorno, sceglie una direzione",2:"Qui il passeggero si è fermato • Ha provato a sedersi. L’orma ha tre gambe",5:"La luce accelera • Davanti, il cielo comincia un po’ più in basso di dove dovrebbe"},
				"tint":"bfe4ff","call":"La luce si alza, grande come una noce","run":"Resta accanto alla luce","lost":"La luce si spegne senza di te • È tornata a dormire fra gli scafi","won":"La luce entra in una garitta che ieri non c’era • «DOGANA», dice il cartello"},
			{"help":"L’orizzonte è in deposito, e c’è chi lo sorveglia. Quando cala la sbarra prende tutto davanti a sé: passagli alle spalle. Quando punta la lancia, resterà incastrata: scansati di lato, poi colpisci.","travel":"Presentati alla dogana",
				"at":Vector2(8.,-28.),"from":Vector2(8.,-36.),"verb":"Bussa alla dogana","call":"La Dogana dell’Orizzonte • «Niente da dichiarare? Peccato. Dichiaro io.»","again":"«Merce sotto sequestro. Lei compreso.»","pitch":.5,
				"fight":[[[Foe.BLADE,Vector2(-2.4,0),"Finanziere del nulla",Beast.TOLL],[Foe.SINGER,Vector2(2.4,-1.),"Chi legge le tariffe",Beast.WEEPER]],[[Foe.OFFICER,Vector2.ZERO,"Il Doganiere dell’Orizzonte",Beast.CHIEF,1]]],
				"boss":{"song":["Tariffa doppia",3],"life":1.05,"stuck":"La lancia è entrata nel confine • Tira, e non viene: colpisci!",
					"blows":[["half",false,6.6,0.,1.3,false,"Sbarra abbassata • Passa alle spalle"],["ring",false,7.6,3.,1.3,false,"Giro di ronda • Entra accanto a lui"],["spear",false,9.5,0.,1.1,true,"Lancia di confine • Di lato: resterà incastrata"]],
					"second":{"say":"Il Doganiere • «Confisco il pavimento!»   Il cielo cade a pezzi: non fermarti","call":[[Foe.BLADE,Vector2(-3.2,2.),"Finanziere del nulla",Beast.TOLL]],"rain":6.,"cold":true,"word":"Via dai pezzi di cielo"}},
				"won":"Il Doganiere firma una ricevuta, per abitudine • Poi si straccia, insieme alla ricevuta"},
			{"help":"In fondo alla garitta c’è una scatola lunga e stretta. Dentro, qualcosa di sottile fa luce.","travel":"Apri la scatola",
				"read":[Vector2(8.,-34.),"Apri la scatola"],"reach":4.,"head":"Una riva, una",
				"say":"È una riga. Una riga di luce, lunga come il mondo, piegata in quattro. Quando la tocchi ti raddrizza la schiena.\n\nSopra c’è un biglietto, scritto con cura da qualcuno che ha imparato a scrivere da poco.\n\n«Gentile signore o signora. Mi serviva una cosa da guardare da lontano. Mi hanno detto che le persone ce l’hanno. Ho pagato il giusto. Se la riprende la capisco. Vuol dire che era proprio una buona cosa. Seguirò altrove i miei acquisti.»\n\nNon c’è firma. C’è lo spazio, lasciato apposta, con sotto una linea di puntini.",
				"choices":[{"row":"Rimetti l’orizzonte al suo posto","fx":{"mark":["orizzonte_su","passeggero"],"fame":1,"love":6,"sound":"gush"},"then":"La prendi per un capo e la lanci. Si srotola fino in fondo con un suono da lenzuolo pulito, e si ferma esattamente dove deve.\n\nIl mondo fa «ah», e smette di pendere.\n\nLontano, a Bonaccia, si sente un rumore di piatti che si raddrizzano sulle mensole."},
					{"row":"Portala a Corinna, nella scatola","fx":{"mark":["orizzonte_scatola","passeggero"],"love":9},"then":"La ripieghi con cura. Nella scatola c’è posto anche per il biglietto.\n\nPer tutta la strada ti sembra di camminare in discesa, e ti accorgi che è la stessa sensazione di quando si torna a casa."}]},
			{"help":"Corinna aspetta, tenendosi al palo.","who":"corinna",
				"say":[["+orizzonte_su","Corinna ha il dito per aria. Lo guarda. Guarda in fondo.\n\n«È dritta» dice. Poi strizza un occhio. «No. È un pelo storta. L’hai messa su tu, si vede.»\n\nNon te lo dice, che è più bella così. Però per tutto il pomeriggio non guarda altro.\n\n«E quello là, che compra le cose?» chiede poi. «Chi è che non ha niente da guardare da lontano?»"],"Corinna apre la scatola, si raddrizza di colpo, la richiude.\n\n«Così però ce l’ho solo io.» Ci pensa. «No. La domenica. La apro la domenica, sulla porta, e chi vuole passa.»\n\nLegge il biglietto due volte.\n\n«Mi dispiace per lui» dice. «Non so chi sia, e mi dispiace. È grave?»"],
				"yes":"No. È un buon segno","end":[160,5,9,true]},
		]},
}
