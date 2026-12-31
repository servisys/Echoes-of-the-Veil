extends RefCounted

# More stories for the Isola dei Sei (how one is written: contrada_storie.gd).
const Foe = preload("res://valbruma_foe.gd")
const Beast = preload("res://branco.gd")
const NEWS := [
	["+trota_pesca","«Narciso ha ripreso a pescare. Butta l’amo senza verme e aspetta. Dice che è una visita.»"],
	["+trota_barca","«Narciso ha affondato la barca apposta. Due palmi. Le trote ci hanno messo su casa e lui passa il pomeriggio.»"],
	["+nuotata","«Nonna Fiorenza ha fatto il giro della riva a nuoto. Col cappello. Il cappello non si è bagnato.»"],
	["+tinozza_resta","«Fiorenza tiene la scuola di nuoto in tinozza. Uno alla volta. C’è la fila, e portano l’asciugamano da casa.»"],
	["+bolla_detta","«Nestore ha finito una frase! Tutta. Cesira ha chiuso la porta e non sono usciti fino a sera.»"],
	["+bolla_vaso","«C’è un vaso di vetro alla porta di levante, con una bolla dentro. Nestore dice che la apre quando se la sente.»"],
]
const TALES := {
	"trota":{"title":"La trota grande ha due figli","icon":"waves","tint":"90c0d0","giver":"narciso",
		"offer":"Narciso tiene la barca in secco e ci si siede dentro.\n\n«Non pesco. Lì sotto, per cent’anni, sono stato il vicino di casa di una trota. Mai uno screzio. Quando è andata via l’acqua ci siamo guardati, io sono salito, lei è scesa. Senza salutarci.»\n\nPiega e ripiega una lenza.\n\n«Da ieri i figli girano a riva da soli. Piccoli così. Fanno su e giù, su e giù. Io lo so che cosa vuol dire, su e giù. Vuol dire che la mamma non è tornata.»",
		"yes":"Cerco la trota","steps":[
			{"help":"La trota grande aveva i suoi posti, lungo il sentiero a nord. Narciso li sa a memoria: controllali.","travel":"Controlla i posti della trota",
				"seek":[[Vector2(-33.,-39.),"Osserva","Un mulinello lento, con in mezzo una foglia • Qui lei dormiva. Non c’è"],[Vector2(-12.,-42.),"Osserva","Scaglie d’argento sui sassi, grandi come monete • Si è dibattuta"],[Vector2(4.,-41.),"Osserva","Una lenza spessa come una fune, tesa dalla riva all’acqua • Non è di Narciso. Tira"]],
				"won":"La lenza vibra • Dall’altra parte c’è qualcuno di molto grosso e molto stanco"},
			{"help":"Chi ha teso la lenza è annegato pescando e non ha mai smesso. Fagli mollare la canna.","travel":"Raggiungi il pescatore",
				"at":Vector2(4.,-39.),"from":Vector2(12.,-41.),"verb":"Afferra la lenza","call":"«È MIA! Sono cent’anni che la sto tirando su!»","pitch":.7,
				"fight":[[[Foe.PREY,Vector2(-2.,0),"Oca del lago",Beast.STRIGE],[Foe.BLADE,Vector2(2.,0),"Chi non sa di essere annegato",Beast.DROWNED]],[[Foe.HEAD,Vector2.ZERO,"Il Pescatore Ostinato",Beast.FERRYMAN],[Foe.BLADE,Vector2(2.4,0),"Chi tiene il secchio",Beast.DROWNED]]],"again":"«Era COSÌ! Ve lo giuro, era COSÌ!»","won":"La lenza si spezza. Una schiena d’argento, lunga come una porta, gira una volta e resta lì • Ti guarda"},
			{"help":"Racconta tutto a Narciso. È già in piedi nella barca, in secco, con i remi in mano.","who":"narciso",
				"say":"«Sta bene?» chiede. «L’amo? Dove? Sul labbro? Ah, poveretta.»\n\nSi siede. I remi non gli servono, ma li tiene.\n\n«Non so come si fa» dice. «Prima eravamo tutti e due sotto. Adesso io respiro e lei no. Voglio dire: lei sì. Io… ecco. Come ci si frequenta, così?»",
				"choices":[{"row":"«Una lenza senza amo. Lei capirà»","fx":{"mark":["trota_pesca"],"love":8},"end":[60,4,2,false],"then":"Narciso lega in fondo alla lenza un sughero. Niente amo.\n\nLa butta. Aspetta.\n\nIl sughero va giù. Due colpetti. Torna su.\n\n«Ha detto buonasera» dice, e tira la lenza: due colpetti. «E io uguale.» Poi il sughero ballonzola tutto, senza ritmo. «Quelli sono i piccoli. Maleducati. Come la madre alla loro età.»"},
					{"row":"«Affonda la barca. Dagliela come casa»","fx":{"mark":["trota_barca"],"love":7},"end":[60,4,2,true],"then":"Narciso toglie il tappo.\n\nLa barca scende piano, dignitosa, in due palmi d’acqua. Lui resta seduto dentro, bagnato fino alla cintola, e non sembra seccato.\n\nUna trota piccola entra dal buco del tappo. Poi l’altra. Poi si fa ombra, e lui si sposta per farle posto.\n\n«Entra, entra» dice. «È aperto.»"}]},
		]},
	"nonna_nuota":{"title":"Ottantun anni, dorso","icon":"feather","tint":"b0d8e0","giver":"fiorenza","if":"fiato:100",
		"offer":"Nonna Fiorenza esce dalla tinozza, si strizza il cappello e ti guarda come si guarda un avversario.\n\n«So nuotare. Il dorso, il delfino, quella a cagnolino. In tinozza non mi batte nessuno.» Una pausa. «In tinozza.»\n\nIndica il lago senza voltarsi.\n\n«Quello lì mi ha fregato una volta. Voglio farmi la riva, da un capo all’altro. Ma sul fondo c’è ancora la mia vecchia paura: l’ho lasciata là quando sono salita. E la sera la sento che mi chiama per nome. Per intero! Fiorenza Adalberta. Mi chiamava così mia madre quando ero nei guai.»",
		"yes":"Facciamo questa nuotata","steps":[
			{"help":"Prima di nuotare una riva bisogna conoscerla. Guarda dove l’acqua a nord nasconde un pericolo.","travel":"Controlla la riva a nord",
				"seek":[[Vector2(-38.,-28.),"Osserva","Alghe lunghe, che si pettinano da sole • «Quelle fanno il solletico» ha detto Fiorenza. «Il solletico no.»"],[Vector2(-22.,-38.),"Osserva","Una corrente fredda, larga un passo • Ci si passa svelti, a bocca chiusa"],[Vector2(-2.,-42.),"Ascolta","Sotto, qualcuno chiama: «Fiorenza Adalberta. Vieni via di lì»"]],
				"won":"La paura sta dove l’acqua è più nera • Ha la voce della mamma, ma la grammatica di un’altra"},
			{"help":"Tira fuori la paura di Fiorenza prima che si tuffi lei. Non ha un corpo fermo: interrompila con 3 quando parla, o spezzala con due crepe.","travel":"Chiama la paura dalla riva",
				"at":Vector2(-6.,-39.),"from":Vector2(2.,-40.),"verb":"«Fiorenza non viene. Vieni tu»","call":"«SI È MESSA LA MAGLIA DI LANA?»","pitch":.55,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Chi non sa di essere annegato",Beast.DROWNED],[Foe.BLADE,Vector2(2.,0),"Chi non sa di essere annegato",Beast.DROWNED]],[[Foe.ECHO,Vector2.ZERO,"La Paura di Fiorenza",-1,1]]],"again":"La paura si gonfia, e prende fiato • Lei sì, che lo spreca","won":"Della paura resta una pozzanghera, e una maglia di lana per bambina"},
			{"help":"Fiorenza è in acqua, e nuota. Corri lungo la riva insieme a lei: chi nuota vuole vedere qualcuno che va alla stessa velocità. A piedi.","travel":"Vai dove Fiorenza si tuffa",
				"race":[Vector2(9.,-38.),"«Via!»"],"gates":[Vector2(-2.,-38.),Vector2(-14.,-38.),Vector2(-26.,-38.),Vector2(-35.,-32.)],"time":18.,"tint":"b0e0f0",
				"call":"Splash • Il cappello parte per primo, lei subito dietro","run":"Tieni il passo di Fiorenza","lost":"«Così mi deprimo!» grida dal lago • Torna indietro a dorso e riparte","won":"Fiorenza tocca la riva con due dita, come a dire: presa"},
			{"help":"Fiorenza è alla tinozza e gocciola di gloria.","who":"fiorenza",
				"say":"«Hai visto? Hai VISTO? Il delfino alla fine! Non era previsto!»\n\nSi siede sul bordo della tinozza. Riprende fiato. Le piace, si vede, riprenderlo.\n\n«E adesso?» dice, più piano. «Una passa cent’anni a dire: la prossima volta so nuotare. La prossima volta era oggi.»\n\nGuarda la tinozza. Guarda il lago. Santo, dal barile, guarda lei.",
				"choices":[{"row":"«Adesso l’altra riva»","fx":{"mark":["nuotata"],"love":8,"fame":1},"end":[65,4,2,false],"then":"«Quella di là?» Strizza gli occhi. «Saranno due miglia.»\n\nSi rimette il cappello.\n\n«Due miglia» ripete, con la voce di chi legge un menù.\n\nLa maglia di lana la dà a Santo. Gli va lunga. «Quando mi raggiungi» gli dice, «me la riporti.»"},
					{"row":"«Adesso insegna agli altri»","fx":{"mark":["tinozza_resta"],"love":8},"end":[65,4,2,true],"then":"«Io? Maestra?» Guarda le sedie vuote di Eufemia, dall’altra parte del paese.\n\nIl mattino dopo c’è un cartello sulla tinozza: NUOTO. ORE NOVE. PORTARE CORAGGIO, IL CAPPELLO LO METTO IO.\n\nIl primo della fila è Santo. Ha le guance normali. «Allora» dice Fiorenza. «Per prima cosa: si respira.»"}]},
		]},
	"bolla":{"title":"Finire una frase","icon":"water","tint":"a8c8e8","giver":"nestore","if":"calm",
		"offer":"«Io devo… blup» dice Nestore. Si asciuga il mento. «Scusa. Devo dire una cosa a Ces… blup.»\n\nPianta la lancia, si concentra.\n\n«La mattina che è venuta l’acqua gliela stavo dicendo. Avevo preso coraggio. Ho aperto la bocca, e…» Una bolla gli esce, sale, scoppia. Dentro si sente mezza sillaba. «Ecco. È così. La frase è finita in una bolla e la bolla è andata su.»\n\nTi guarda.\n\n«Cent’anni sott’acqua, a guardarla passare. Lei mi strizza tutte le mattine. Io ogni mattina dico: grazie. Che è vero. Ma non è QUELLO.»",
		"yes":"Ritrovo la tua frase","steps":[
			{"help":"Una bolla così non scoppia: resta impigliata dove l’acqua è andata via. Elide sente i suoni piccoli: chiedile da che parte.","who":"elide",
				"say":"Elide ti fa segno di aspettare la fine della campanella.\n\n«Una frase in tre pezzi» dice. «La sento da mesi, pensavo fosse umidità. Un pezzo è a levante, sul collo di terra. Uno al cerchio. Uno a nord, tra i giunchi.»\n\nArrossisce un po’.\n\n«Non ho ascoltato le parole. Solo il tono. È un bel tono. Prendile nell’ordine in cui si dicono le cose: prima il nome, poi il verbo, poi il coraggio.»",
				"yes":"Nome, verbo, coraggio"},
			{"help":"Tre bolle, impigliate intorno al cerchio dei Sei. Una dice un nome, una un verbo, una sta zitta e trema: quella è il coraggio. Raccoglile in quest’ordine.","hint":"Prima il nome, poi il verbo, poi il coraggio.","travel":"Raggiungi le bolle",
				"puzzle":[[Vector2(-3.,-32.),"La bolla che trema","Dentro non c’è niente • Però batte, come un cuore"],[Vector2(3.,-34.),"La bolla che dice «Cesira»","La dice piano, con la zeta buona"],[Vector2(9.,-32.),"La bolla che dice «vorrei»","Un condizionale. Cent’anni di condizionale"]],
				"order":[1,2,0],"sound":"cloth","lost":"Le bolle si mescolano: «vorrei Cesira…» • Così però è sgarbato. Ricomincia","won":"Le tre bolle si toccano e diventano una sola • Grande come una mela, e pesa quanto una promessa"},
			{"help":"La Scuola è chiusa, ma il Correttore gira ancora con la matita rossa: vuole sistemare la frase. Difendi la bolla finché non si è asciugata.","travel":"Fai asciugare la bolla",
				"stand":[Vector2(14.,-33.),"Tieni alta la bolla"],"radius":5.,"time":34.,"every":12.,"from":Vector2(26.,-36.),
				"waves":[[[Foe.BLADE,Vector2(-1.8,0),"Allievo ripetente",Beast.TOLL],[Foe.BLADE,Vector2(1.8,0),"Allievo ripetente",Beast.TOLL]],[[Foe.HEAD,Vector2.ZERO,"Il Correttore",Beast.CHIEF],[Foe.SINGER,Vector2(2.4,0),"Chi detta",Beast.WEEPER]]],
				"call":"«“Vorrei”? VORREI? Si dice “voglio”! Quattro!»","run":"Non allontanarti dalla bolla","lost":"Hanno segnato la bolla di rosso • Si pulisce, ma devi ricominciare","won":"Il Correttore resta senza punta • «Però» borbotta, «come tema, non era male»"},
			{"help":"Nestore è alla porta di levante. Cesira, per caso, sta strizzando qualcosa lì vicino, e sta zitta.","who":"nestore",
				"say":"Gli dai la bolla.\n\nLui la tiene con due mani. Dentro si vede una mattina di cent’anni fa, un secchio, una donna più giovane che si volta perché ha sentito il suo nome.\n\n«Se scoppia, si sente» dice. Non fa neanche una bolla. «Tutta. Con lei lì.»\n\nCesira strizza lo stesso panno da un quarto d’ora. È asciuttissimo.",
				"choices":[{"row":"«Falla scoppiare. Adesso»","fx":{"mark":["bolla_detta"],"love":9},"end":[75,5,2,false],"then":"Pop.\n\n«Cesira, vorrei passare con te tutto il tempo che c’è» dice un Nestore di cent’anni fa, tutto d’un fiato.\n\nSilenzio.\n\n«Ce n’era poco» dice Cesira. «Sarà stato un quarto d’ora.»\n\n«Adesso ce n’è di più» dice Nestore. Fino in fondo. Senza bolle.\n\nLei gli prende il braccio e comincia a strizzargli la manica, che è già asciutta."},
					{"row":"«Dilla tu, con parole nuove. Quando vuoi»","fx":{"mark":["bolla_vaso"],"love":8},"end":[75,5,2,true],"then":"Nestore mette la bolla in un vaso, e il vaso sul muretto.\n\n«Cesira» dice.\n\n«Sì?»\n\n«Oggi hai i capelli… asciutti.»\n\nÈ la frase più brutta che tu abbia mai sentito, ma è intera. Cesira se la tiene tutta la sera, e domani, dice, ne vuole un’altra."}]},
		]},
}
