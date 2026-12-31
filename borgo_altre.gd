extends RefCounted

# More stories for Rivastorta (how one is written: contrada_storie.gd). In a
# file of their own, joined after the others, so that nothing older is
# numbered again.
const Foe = preload("res://valbruma_foe.gd")
const Beast = preload("res://branco.gd")
const NEWS := [
	["+pesce_libero","«Fabrizio pesca ancora senza esca. Adesso però si porta due sedie.»"],
	["+pesce_secchio","«C’è un pesce in un secchio, davanti a casa di Fabrizio. La sera lui gli legge la posta.»"],
	["+marzia_due","«Marzia adesso chiede il nome una volta sola. La seconda, se lo chiede da sé, sottovoce.»"],
	["+marzia_una","«Alla porta di ponente hanno messo uno specchio. Marzia gli chiede il nome tutte le sere. Per ora risponde giusto.»"],
	["+dito_reso","«Il fiume è alto un braccio e tre dita, come ai bei tempi. Wanda ha brindato. Con l’acqua, si capisce.»"],
	["+dito_tenuto","«Al pontile c’è un gradino asciutto che prima non c’era. Ci si siedono i bambini. Il fiume passa e fa finta di niente.»"],
]
const TALES := {
	"pesce":{"title":"Quello che guarda da martedì","icon":"waves","tint":"7ab0c8","giver":"fabrizio",
		"offer":"Fabrizio non si volta. Parla con l’angolo della bocca.\n\n«Non fare movimenti. È lì. Mi guarda da martedì.»\n\nGuardi. Acqua, e sotto l’acqua, forse, un occhio.\n\n«In quarant’anni non ho mai messo l’esca, perché non mi sembrava leale. Lui stamattina mi ha lasciato un verme sul pontile. Un verme, capisci? Mi sta pescando.» Si aggiusta il cappello. «Io vorrei sapere che cosa ci vuole fare, con me.»",
		"yes":"Guardo dove va","steps":[
			{"help":"Il pesce lascia doni dove pensa che Fabrizio passi. Cercali lungo la riva, da ponente a levante.","travel":"Cerca i doni del pesce sulla riva",
				"seek":[[Vector2(18.,24.),"Osserva","Tre vermi in fila, dal più piccolo al più grande • È uno che ha studiato"],[Vector2(41.4,23.2),"Raccogli","Un bottone da camicia, lucidato a forza di bocca • È di Fabrizio: lo cercava da maggio"],[Vector2(55.,18.),"Osserva","Una conca scavata nella ghiaia, della misura di un uomo seduto • Ci ha messo anche un cuscino d’alghe"]],
				"won":"Non lo vuole mangiare • Gli ha preparato un posto"},
			{"help":"La lucciola del pontile segue il pesce sotto il pelo dell’acqua. Cammina con lei lungo la riva: ti porta dove vuole andare lui. Non tutti, in quell’acqua, sono pesci.","travel":"Segui la lucciola dal pontile",
				"follow":[Vector2(29.6,21.),"Segui la lucciola"],"path":[Vector2(38.,21.),Vector2(46.,20.6),Vector2(53.,18.6),Vector2(56.,14.)],
				"ambush":{1:[[Foe.BLADE,Vector2(-2.,-1.),"Annegato geloso",Beast.DROWNED],[Foe.BLADE,Vector2(2.,-1.),"Annegato geloso",Beast.DROWNED]]},
				"words":{0:"La lucciola va piano • Sotto, una schiena d’argento le tiene il passo",2:"Il pesce si ferma e aspetta • Si vede che è abituato a chi va lento"},
				"tint":"ffe08a","call":"La lucciola si stacca dal lume","run":"Resta accanto alla lucciola","lost":"La lucciola torna al pontile • Il pesce sospira una bolla","won":"Davanti alla conca nella ghiaia il pesce si volta a guardarti • Poi guarda verso il pontile"},
			{"help":"Fabrizio ha posato la canna. Non l’aveva mai posata.","who":"fabrizio",
				"say":"«Una conca» ripete. «Con il cuscino.»\n\nSta zitto per un tempo da pescatore.\n\n«Mia moglie diceva che ero un uomo che aspettava bene. Poi si è stancata di aspettare lei. In tutta la valle non c’è uno che stia seduto con me più di mezz’ora.» Guarda l’acqua. L’acqua guarda lui. «Quello è lì da martedì.»",
				"choices":[{"row":"«Vai a sederti con lui»","fx":{"mark":["pesce_libero"],"love":7},"end":[30,3,2,true],"then":"Si toglie le scarpe, le mette in ordine, e si siede nella conca con l’acqua alla cintola. È fredda. Non lo dice.\n\nIl pesce gli si mette accanto. Nessuno dei due parla. Restano lì finché fa buio, e poi ancora un po’.\n\n«Domani» dice Fabrizio al ritorno, gocciolando, «porto una sedia. Anzi due.»"},
					{"row":"«Invitalo tu a casa tua»","fx":{"mark":["pesce_secchio"],"love":5,"coins":20},"end":[30,3,2,false],"then":"Fabrizio riempie il secchio buono e lo posa sul bordo del pontile. Fa un passo indietro, come si fa con gli ospiti.\n\nPassa un minuto. Poi un guizzo, e il secchio è pieno.\n\n«Senza esca» dice Fabrizio, con gli occhi lucidi. «Hai visto? È venuto senza esca.»"}]},
		]},
	"doppia":{"title":"Il nome, due volte","icon":"shield","tint":"8a7aa0","giver":"marzia","if":"compleanno:100",
		"offer":"«Nome?» Glielo dici. «Nome?» Glielo ridici. Marzia annuisce, ma non ti lascia passare.\n\n«Stanotte ha bussato una. Ho chiesto il nome. Ha detto: Marzia. Ho chiesto ancora. Ha detto: Marzia.» Si passa una mano sulla faccia. «Risposta giusta. Tutte e due le volte. L’ho dovuta far entrare.»\n\nAbbassa la voce.\n\n«Adesso siamo in due, e una delle due non sono io. Il guaio è che lei sembrava più sicura.»",
		"yes":"La trovo io","steps":[
			{"help":"L’altra Marzia fa il giro delle porte, come farebbe quella vera. Chiedi in giro con gli occhi: un segno a levante, uno a nord, uno nel rione.","travel":"Cerca le tracce dell’altra Marzia",
				"seek":[[Vector2(52.6,10.),"Osserva","Impronte di stivali da guardia, perfette • Nessuna delle due è la sinistra"],[Vector2(35.6,1.),"Leggi","Il registro del turno, firmato due volte con la stessa mano • La seconda firma è più bella"],[Vector2(40.6,20.2),"Osserva","Un lume acceso da poco, il quarantatreesimo • Marzia, quella vera, i lumi non sa accenderli"]],
				"won":"Fa tutto quello che fa Marzia, un po’ meglio • Va verso le pietre a nord del borgo"},
			{"help":"L’altra Marzia sta andando a chiudere la porta da fuori. Corri dalla porta nord su per il pianoro, da un lume all’altro, prima che finisca il giro. A piedi: i cavalli non sanno il loro nome.","travel":"Raggiungi la porta nord",
				"race":[Vector2(36.4,1.6),"Rincorrila"],"gates":[Vector2(37.,-6.),Vector2(42.,-13.),Vector2(47.,-20.),Vector2(44.,-27.)],"time":16.,"tint":"c8b0ff",
				"call":"«Nome?» grida qualcuno dal buio • Corri!","run":"Corri da un lume all’altro","lost":"«Troppo tardi» dice la tua voce, da un’altra parte • Riprova dalla porta nord","won":"L’hai raggiunta • Si volta, ed è Marzia, con un’espressione che Marzia non ha mai avuto: riposata"},
			{"help":"Non ha corpo: è un nome andato in giro da solo. I colpi le passano attraverso: interrompila con 3, o spezzala con due crepe.","travel":"Affronta chi risponde giusto",
				"at":Vector2(43.,-28.),"from":Vector2(45.,-31.),"verb":"«Nome?»","call":"Chi risponde giusto • «Marzia. E tu, sei sicuro del tuo?»","pitch":.5,
				"fight":[[[Foe.ECHO,Vector2.ZERO,"Chi risponde giusto",-1,1]]],"won":"Resta per terra un cartellino di latta • «N. 88. Un nome di guardia, poco usato»"},
			{"help":"Marzia aspetta alla sua porta. Ha in mano il cartellino del Banco, e lo rigira.","who":"marzia",
				"say":"«L’ho impegnato io.» Lo dice piano. «L’inverno che ho cominciato. Avevo paura, di notte, da sola. Ho pensato: se non ho il nome, non è a me che fanno del male.»\n\nTi mostra il cartellino.\n\n«Ha fatto la guardia al posto mio per dieci anni. Senza paura. Per questo mi sembrava più brava.»",
				"choices":[{"row":"«Riprenditelo. Con la paura e tutto»","fx":{"mark":["marzia_due"],"love":8},"end":[40,4,2,false],"then":"Marzia si appunta il cartellino dentro la giacca, dove non si vede.\n\nPassa un gufo, e lei fa un salto.\n\n«Eccola» dice, con una mano sul petto. «Bentornata.» E poi, ridendo: «Nome? Marzia. Ma pensa. Marzia.»"},
					{"row":"«Lascia che ti dia il cambio»","fx":{"mark":["marzia_una"],"love":5,"fame":1},"end":[40,3,2,true],"then":"Marzia appende uno specchio allo stipite, all’altezza giusta, e ci infila il cartellino nella cornice.\n\n«Tu fino a mezzanotte» gli dice. «Poi io.»\n\nNello specchio Marzia fa il saluto. Un attimo prima di lei.\n\n«Precisa» borbotta l’altra. «Che antipatica.»"}]},
		]},
	"dito":{"title":"Il dito che manca al fiume","icon":"waves","tint":"5a8a9a","giver":"wanda","if":"calm",
		"offer":"Wanda ha il quaderno aperto su due pagine, e le confronta come due fratelli.\n\n«Trent’anni di misure. Un braccio e tre, un braccio e due, un braccio e tre. Il fiume respira, è normale.» Tocca l’ultima riga. «Da quando il Banco è chiuso tornano tutti a casa con la loro roba, no? Il fiume invece ha un dito in meno. Tutti i giorni, lo stesso dito.»\n\nTi guarda da sopra gli occhiali.\n\n«Qualcuno ha impegnato un dito di fiume. E nessuno è andato a ritirarlo.»",
		"yes":"Lo ritiro io","steps":[
			{"help":"Se il fiume aveva un conto al Banco, da qualche parte c’è la ricevuta. Cerca fra quello che resta oltre il guado.","travel":"Cerca la ricevuta al vecchio Banco",
				"read":[Vector2(-31.4,54.4),"Fruga fra le ricevute"],"head":"Ricevuta numero sette",
				"say":"«N. 7. Dito di fiume, uno, in altezza. Portato da: il fiume. In cambio di: un ponte che non crolli la notte del diciannove.»\n\nSotto, con la grafia di Ser Cauto quando era giovane e scriveva ancora volentieri:\n\n«La notte del diciannove sul ponte c’era una ragazza con una valigia, ferma a metà. Il fiume mi ha pregato. Io non sapevo che i fiumi pregassero. Il ponte ha tenuto.»\n\nIn fondo, un disegno: tre giare, sepolte a monte, dove l’acqua fa gomito.",
				"yes":"A monte, dove fa gomito"},
			{"help":"Tre giare tengono chiuso un dito d’acqua. Un fiume si sveglia dal fondo: prima la più profonda, poi la mezzana, per ultima quella a fior di terra.","hint":"Comincia da quella che rimbomba.","travel":"Raggiungi le giare lungo la riva di ponente",
				"puzzle":[[Vector2(-41.,49.),"Stappa la giara mezzana","Glu • L’acqua dentro si gira nel sonno"],[Vector2(-46.,52.),"Stappa la giara profonda","Un rimbombo lungo • Da quanto dormiva"],[Vector2(-44.,44.6),"Stappa la giara bassa","Un filo d’acqua ti gira intorno al piede"]],
				"order":[1,0,2],"sound":"gush","lost":"L’acqua si spaventa e torna giù • Ti ha bagnato fino alle ginocchia","won":"L’acqua esce tutta insieme, ordinata, e si mette in fila per tornare a casa"},
			{"help":"Il dito d’acqua va accompagnato fino al fiume. Resta nel cerchio finché non è passato tutto: chi è annegato lì vorrebbe salirci sopra.","travel":"Tieni aperta la strada all’acqua",
				"stand":[Vector2(-40.,44.),"Fa’ strada all’acqua"],"radius":5.5,"time":32.,"every":12.,"from":Vector2(-48.,45.),
				"waves":[[[Foe.BLADE,Vector2(-2.,0),"Annegato del guado",Beast.DROWNED],[Foe.BLADE,Vector2(2.,0),"Annegato del guado",Beast.DROWNED]],[[Foe.HEAD,Vector2.ZERO,"Chi è sceso dal ponte",Beast.FERRYMAN]]],
				"call":"L’acqua ti passa fra i piedi, in punta di piedi","run":"Resta nel cerchio finché l’acqua passa","lost":"L’acqua si perde nell’erba e torna alle giare • Riprova","won":"L’ultimo filo entra nel fiume • Per un momento la corrente si ferma, come chi ritrova le chiavi"},
			{"help":"Wanda è all’asta con la matita pronta. Le trema un poco.","who":"wanda",
				"say":"Wanda legge la ricevuta fino in fondo. Poi la legge ancora.\n\n«La notte del diciannove» dice. «Avevo una valigia di cartone. Guardavo giù. Ho pensato: conto fino a cento, poi decido. Ho cominciato a contare l’acqua.»\n\nChiude il quaderno.\n\n«Non ho mai smesso.» Guarda il fiume, e il fiume, per educazione, guarda altrove. «Lo misuro da trent’anni per sapere quanto gli manca. E gli mancavo io.»",
				"choices":[{"row":"«Ora siete pari»","fx":{"mark":["dito_reso"],"love":8},"end":[50,4,2,true],"then":"Wanda bagna la punta della matita e scrive: «Un braccio e tre dita.» Poi, sotto: «Grazie.»\n\nL’acqua sale fino all’orlo delle sue scarpe, le tocca, e scende.\n\n«Prego» traduce lei."},
					{"row":"«Un dito tienilo tu. Per ricordo»","fx":{"mark":["dito_tenuto"],"love":6,"tonics":1},"end":[50,4,2,false],"then":"Il fiume ci pensa. Poi si tira un poco indietro dal pontile e lascia scoperto un gradino, largo giusto per una persona.\n\nWanda ci si siede. È asciutto. È anche tiepido.\n\n«Guarda tu» dice, e non si capisce bene a chi. «Mi ha tenuto il posto.»"}]},
		]},
}
