extends RefCounted

# More stories for the Terre dell’Alba (how one is written: contrada_storie.gd).
const Foe = preload("res://valbruma_foe.gd")
const Beast = preload("res://branco.gd")
const NEWS := [
	["+litigio_fatto","«Egidio e sua moglie hanno litigato! Cent’anni di arretrati. Si sentiva dal lago. Poi hanno cenato.»"],
	["+litigio_scritto","«Egidio monta la guardia con una lettera in tasca. Dice che pesa come uno scudo, e para meglio.»"],
	["+candeline_dieci","«Milo ha dieci anni. Lo ha detto a tutti. Poi ha chiesto quando arrivano gli undici, e nessuno se l’è sentita.»"],
	["+candeline_nove","«Milo ha deciso che nove anni gli piacciono. Dice che ne ha usati pochissimi.»"],
	["+minuto_reso","«La signora che aspettava ha riavuto il suo minuto. Ha aspettato ancora un po’, ma stavolta le piaceva.»"],
	["+minuto_vetrina","«Vasco ha un minuto in vetrina, e un cartello: NON SI VENDE. È la prima volta che lo vedo contento di un cartello.»"],
]
const TALES := {
	"litigio":{"title":"Un minuto di ritardo","icon":"timer-sand","tint":"e0b0a0","giver":"egidio",
		"offer":"«Monto tra un minuto» dice Egidio. È appoggiato allo stipite da cent’anni e ha un braccio addormentato.\n\n«Quella sera mia moglie mi ha detto: Egidio, dobbiamo parlare. Io ho detto: tra un minuto. E sono uscito.» Fa una smorfia. «Poi il minuto si è fermato. Lei mi aspetta ancora per litigare. Io sento che ha già preso fiato.»\n\nGuarda la strada del lago.\n\n«Il fatto è che non so per che cosa. Cent’anni che ci penso. Se entro senza saperlo, è peggio.»",
		"yes":"Scopro che cosa hai fatto","steps":[
			{"help":"Quella sera Egidio era passato per la strada del lago, a ponente. Se ha combinato qualcosa, è ancora lì: qui non si muove niente.","travel":"Cerca che cosa ha combinato Egidio",
				"seek":[[Vector2(-122.,12.),"Osserva","Un mazzo di fiori, dimenticato su un muretto • Freschissimi. Il biglietto dice: «Buon anniversario». Non li ha mai portati"],[Vector2(-132.,14.),"Osserva","Una scommessa scritta su un sasso: «Egidio, 10 corone, sul mulo Garibaldo» • Il mulo sta ancora correndo. È ultimo"],[Vector2(-138.,6.),"Leggi","Un foglio sotto una pietra: «Signora, le segnalo che suo marito ha impegnato il minuto dell’anniversario. Il Banco»"]],
				"won":"Non un guaio: tre • E il terzo ce l’ha in tasca qualcun altro"},
			{"help":"Il minuto dell’anniversario è in giro nella borsa di un esattore, sulla strada. Fattelo ridare.","travel":"Trova l’esattore",
				"at":Vector2(-134.,2.),"from":Vector2(-142.,0.),"verb":"«Quel minuto è di una signora»","call":"«Un anniversario? Valgono il doppio. Con gli interessi, il quadruplo»","pitch":.8,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Esattore",Beast.TOLL],[Foe.BLADE,Vector2(2.,0),"Chi doveva morire ieri",Beast.FALLEN]],[[Foe.HEAD,Vector2(-1.8,0),"Chi conta i secondi",Beast.CHIEF],[Foe.SINGER,Vector2(2.2,0),"Vedova di un minuto",Beast.WEEPER]]],"again":"«Tempo!» • «Il tempo è mio, bello»","won":"Nella borsa, avvolto in carta velina, c’è un minuto intero • Dentro si sente una donna che canticchia apparecchiando per due"},
			{"help":"Riporta a Egidio il conto completo.","who":"egidio",
				"say":"Glieli elenchi. I fiori. Il mulo. Il minuto.\n\nA ogni voce Egidio si fa più piccolo dentro la corazza.\n\n«Ho impegnato l’anniversario» dice. «Per scommettere su GARIBALDO.» Chiude gli occhi. «Volevo vincere, e comprarle una cosa bella.»\n\nIl minuto canticchia, nella carta velina.\n\n«Ha ragione lei» dice. «Qualunque cosa stia per dire, ha ragione lei.»",
				"choices":[{"row":"«Entra. Porta i fiori e prenditela tutta»","fx":{"mark":["litigio_fatto"],"love":9},"end":[100,5,2,false],"then":"Egidio stacca la spalla dallo stipite. Fa male. Entra.\n\nSilenzio.\n\nPoi: «TRA UN MINUTO, EH?»\n\nVa avanti per ore, ammesso che ci siano. Volano piatti. Si fermano a mezz’aria, ma volano. A un certo punto si sente lei dire: «Garibaldo?!» E poi, piano, una risata che non riesce a trattenere.\n\n«Ultimo» dice lui. «Era ultimo.»"},
					{"row":"«Scrivile. Cent’anni aiutano a trovare le parole»","fx":{"mark":["litigio_scritto"],"love":7,"fame":1},"end":[100,5,2,true],"then":"Egidio scrive appoggiato allo scudo. Una riga. La cancella. Un’altra.\n\nAlla fine infila sotto la porta il foglio, i fiori e il minuto.\n\nPassa quello che qui passa al posto del tempo. Poi il foglio torna indietro, con una riga sotto: «Va bene. Ma parliamo lo stesso. Tra un minuto.»\n\nEgidio lo piega e se lo mette in tasca, dalla parte del cuore."}]},
		]},
	"candeline":{"title":"Dieci anni domani","icon":"candle","tint":"f0c890","giver":"milo","if":"nozze:100",
		"offer":"Milo tiene in mano una candelina spenta.\n\n«Domani compio dieci anni. Ho fatto l’elenco degli invitati, sono quaranta. Ho fatto l’elenco dei regali. Ho fatto anche la faccia contenta, guarda.» La fa. È una faccia allenatissima.\n\nPoi la toglie.\n\n«Ieri l’ho sentito. Domani, dico. Era dall’altra parte dell’arco, e respirava. Gli ho detto: vieni. Lui ha fatto un passo e poi è scappato.» Abbassa la voce. «Credo che abbia paura di me. Sono tantissimi anni che lo aspetto. Forse gli ho messo ansia.»",
		"yes":"Gli parlo io, a domani","steps":[
			{"help":"Domani è scappato a levante, verso il ruscello fermo. È giovane e lascia impronte leggere di luce.","travel":"Cerca le tracce di domani",
				"seek":[[Vector2(-44.,2.),"Osserva","Un’orma di sole, in un posto che il sole non l’ha mai visto"],[Vector2(-22.,2.),"Osserva","Una goccia di rugiada che cade • CADE. Qui non cade niente da un secolo"],[Vector2(-8.,6.),"Ascolta","Un gallo, lontanissimo, che ci prova • Si vergogna e smette"]],
				"won":"Sta nascosto fra le pietre, a levante • Non è mai arrivato in vita sua e non sa come si fa"},
			{"help":"Domani è una luce timida. Accendigli davanti la candelina di Milo e cammina piano: forse viene. Gli Attardati lo odiano: per loro, se arriva, è finita.","travel":"Mostra la candelina a domani",
				"follow":[Vector2(2.,8.),"Accendi la candelina"],"path":[Vector2(-8.,4.),Vector2(-20.,4.),Vector2(-32.,3.),Vector2(-44.,3.),Vector2(-54.,4.)],
				"ambush":{1:[[Foe.BLADE,Vector2(-2.,0),"Attardato di guardia",Beast.FALLEN],[Foe.BLADE,Vector2(2.,0),"Chi doveva morire ieri",Beast.DROWNED]],3:[[Foe.HEAD,Vector2.ZERO,"Il Ritardatario",Beast.CHIEF],[Foe.PREY,Vector2(2.6,0),"Strige dell’ultima ora",Beast.STRIGE]]},
				"words":{0:"Domani viene avanti, a piccoli passi • Dove cammina l’erba si muove",2:"«E se poi non gli piaccio?» chiede domani • Ha una voce da mattina presto"},
				"tint":"ffe8b0","call":"La candelina si accende • Fra le pietre qualcuno trattiene il fiato","run":"Cammina piano accanto a domani","lost":"Domani è scappato fra le pietre • «Ancora un po’» dice. Riprova","won":"Domani è alla porta di levante • Tosca gli chiede i documenti. Non li ha. Lo fa passare lo stesso"},
			{"help":"Milo è sotto l’arco. Non ha la faccia contenta: ha quella vera.","who":"milo",
				"say":"«È lì?» bisbiglia Milo. Non osa voltarsi.\n\nDietro l’arco, una luce di mattina si sposta da un piede all’altro.\n\n«È lì» gli dici. «Dice che se lo prendi, dopo non torna più ieri. Neanche volendo. E che di giorni come questo, fermi, con tutti qui, non ce ne saranno altri.»\n\nMilo guarda la piazza. Cleofe. Tosca. Elettra col vestito. Tutti quelli che, se domani arriva, ricominceranno a invecchiare per lui.",
				"choices":[{"row":"«Soffia. Si cresce uno alla volta»","fx":{"mark":["candeline_dieci"],"love":9},"end":[110,6,2,false],"then":"Milo prende fiato. Tutto quello che ha.\n\nSoffia.\n\nPer un istante, uno solo, a Quasigiorno è mattina. Le ombre si spostano di un dito. Una foglia cade. Cleofe starnutisce.\n\nPoi l’ora si riferma, ma Milo no. I pantaloni gli arrivano alla caviglia.\n\n«Dieci» dice. Gli si rompe la voce a metà, sulla prima sillaba. «Avete sentito? DIE-ci!»"},
					{"row":"«Puoi anche dirgli: non ancora»","fx":{"mark":["candeline_nove"],"love":8},"end":[110,5,2,true],"then":"Milo si volta. È la cosa più coraggiosa che gli hai visto fare.\n\n«Ciao» dice a domani. «Scusa se ti ho chiamato tutti i giorni. Non ero pronto neanch’io.»\n\nLa luce ride, sollevata. Si siede dall’altra parte dell’arco, con la schiena contro la pietra. Milo si siede di qua.\n\n«Facciamo che quando siamo pronti, bussiamo» dice.\n\n«Facciamo» dice domani."}]},
		]},
	"seconda_mano":{"title":"Un minuto di seconda mano","icon":"hand-coin","tint":"c8d0a0","giver":"vasco","if":"calm",
		"offer":"Vasco ha tolto la merce dal banco. Ne è rimasto uno solo, sotto una campana di vetro.\n\n«Da quando il Banco è fallito, i minuti tornano a casa da soli. Giusto. Mi va anche bene. Ho chiuso con quel genere.» Batte sul vetro. «Questo no. Questo resta. Lo metto fuori la sera e la mattina è di nuovo dentro.»\n\nTi avvicini. Dentro c’è una panchina, una donna seduta, le mani in grembo. Aspetta.\n\n«“Usato solo per aspettare”, c’era scritto. L’ho comprato per ridere. Adesso quella mi guarda.»",
		"yes":"Sentiamo chi aspetta","steps":[
			{"help":"Ottorino teneva i conti del Banco. Se quel minuto è stato venduto, c’è una firma.","who":"ottorino",
				"say":"Ottorino chiude gli occhi e gira pagine che non ha più.\n\n«Minuto 11.406. Signora Adele. Impegnato in cambio di… niente.» Riapre gli occhi. «Me lo ricordo, perché non tornava. Non ha voluto niente. Ha detto: lo tenga in un posto sicuro. È il minuto in cui lui non è ancora in ritardo.»\n\nSi pulisce gli occhiali.\n\n«Aspettava uno all’ora della meridiana. Se il minuto finiva, lui non era venuto. Finché non finiva, stava arrivando.»",
				"yes":"Lui dov’è?"},
			{"help":"L’uomo doveva arrivare dalla strada della Meridiana, a nord. Se l’ora l’ha preso per strada, corre ancora. Trovalo e corri con lui l’ultimo pezzo. A piedi.","travel":"Raggiungi la strada della Meridiana",
				"race":[Vector2(-24.,-66.),"Corri accanto a lui"],"gates":[Vector2(-24.,-56.),Vector2(-28.,-46.),Vector2(-34.,-36.),Vector2(-40.,-28.)],"time":17.,"tint":"f0e0a0",
				"call":"Un uomo di vento, col cappello in mano • «È tardi? Mi dica che non è tardi!»","run":"Corri con lui fino alla panchina","lost":"Ha perso il fiato, e il cappello • È tornato all’inizio della strada. Riprova","won":"Ecco la panchina • Lui si ferma, si pettina con le dita, e non riesce a fare l’ultimo passo"},
			{"help":"Lo hanno seguito tutti quelli a cui è toccato restare fermi. Non è giusto, dicono, che lui arrivi.","travel":"Tieni lontani gli Attardati",
				"at":Vector2(-42.,-26.),"from":Vector2(-48.,-32.),"verb":"«Fatelo passare»","call":"«NOI CHI CI ASPETTAVA?»","pitch":.5,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Attardato di guardia",Beast.FALLEN],[Foe.SINGER,Vector2(2.,0),"Vedova di un minuto",Beast.WEEPER]],[[Foe.HEAD,Vector2(-1.6,0),"Chi arrivò il giorno dopo",Beast.FERRYMAN],[Foe.BLADE,Vector2(2.,0),"Chi doveva morire ieri",Beast.DROWNED]]],"again":"«Neanche un biglietto. Neanche un biglietto!»","won":"Abbassano la testa. Uno raccoglie il cappello dell’uomo, lo spolvera, glielo porge"},
			{"help":"Vasco ha portato il minuto sotto la campana di vetro. Lo tiene con due mani.","who":"vasco",
				"say":"Dentro il vetro la donna alza la testa.\n\nFuori, a tre passi, c’è un uomo di vento col cappello in mano.\n\n«Se apro» dice Vasco, «il minuto finisce. Trenta secondi, a occhio. Lui arriva, si guardano, e poi basta. Sono cent’anni, capisci? Fuori di lì sono polvere tutti e due.» Deglutisce. «Se non apro, lei aspetta e lui sta arrivando. Per sempre. Che è una bella cosa, no? Stare per arrivare.»",
				"choices":[{"row":"Apri. Trenta secondi","fx":{"mark":["minuto_reso"],"love":9},"end":[120,6,2,true],"then":"Vasco solleva il vetro.\n\n«Sei in ritardo» dice Adele.\n\n«Di quanto?»\n\nLei guarda la meridiana. «Di niente» dice.\n\nRestano ventisei secondi. Non li usano per dire cose importanti. Lui le racconta della strada, lei gli toglie un filo dalla giacca.\n\nPoi la panchina è vuota, e tiepida."},
					{"row":"Lascialo chiuso, e mettili vicini","fx":{"mark":["minuto_vetrina"],"love":8,"fame":1},"end":[120,5,2,false],"then":"Vasco sposta la campana di vetro sulla panchina, dalla parte dove lui può vederla.\n\nL’uomo di vento si siede accanto. Appoggia il cappello sul ginocchio. Dentro il vetro lei si sistema i capelli: ha sentito qualcosa.\n\n«Arrivo» dice lui.\n\n«Lo so» dice lei.\n\nVasco scrive un cartello, e resta a guardarlo tutta la sera. Se è sera."}]},
		]},
}
