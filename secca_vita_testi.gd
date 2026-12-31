extends RefCounted

# The people of Sottovento, who came down from the windows of Secca and built
# on stilts all the same, and the stories they give. See contrada_gente.gd and
# contrada_storie.gd; enemies and places are in secca_vita.gd. "acqua",
# "secco" and "marea" say how the story of Saverna ended.
const Beast = preload("res://branco.gd")
const Foe = preload("res://valbruma_foe.gd")
const FEAR := ["Tutti su! Tirate su la scala!","Prima le nonne, poi il pane!","Lo sapevo che non dovevamo scendere!","Alla finestra! Alla finestra!"]
const SPOTS := {
	"fuoco":[Vector2(50.2,13.2),2.4,false],"fuoco due":[Vector2(45.4,12.4),-1.4,false],"fuoco tre":[Vector2(48.6,8.2),.2,false],
	"locanda":[Vector2(60.8,8.6),-1.2,false],"sportello":[Vector2(43.6,20.6),3.,false],"ombrelli":[Vector2(36.4,17.4),-1.2,false],
	"panni dritta":[Vector2(32.4,9.8),1.4,false],"panni manca":[Vector2(59.4,18.6),-1.7,false],"in mezzo":[Vector2(46.4,17.2),.6,false],"in mezzo due":[Vector2(48.6,18.),-2.4,false],
	"panca":[Vector2(38.6,9.),1.,false],"pozza":[Vector2(53.6,17.4),2.2,false],"molo":[Vector2(68.6,10.),1.6,false],
	"porta riva":[Vector2(27.,25.2),-2.2,false],"porta prua":[Vector2(49.,-5.6),0.,false],"porta strada":[Vector2(12.,32.6),-1.6,false],
	"prua":[Vector2(50.4,-28.6),.3,false],
	"casa imelde":[Vector2(63.5,3.7),0.,true],"casa fedora":[Vector2(41.6,25.4),0.,true],"casa guardie":[Vector2(42.7,.5),0.,true],"casa dritta":[Vector2(34.5,4.7),0.,true],"casa manca":[Vector2(62.4,16.6),0.,true],"casa callisto":[Vector2(53.4,22.5),0.,true],"casa zosimo":[Vector2(55.2,-2.6),0.,true],
	"mutua":[Vector2(-44.,18.),-2.4,false],"passeggiata":[Vector2(-4.,38.),1.,false],
}
const CORNERS := [Vector2(20.,29.),Vector2(27.,22.),Vector2(33.,20.),Vector2(36.,13.),Vector2(40.,6.6),Vector2(44.,5.),Vector2(49.4,2.4),Vector2(54.,3.),Vector2(58.4,5.),Vector2(56.,12.),Vector2(57.4,15.6),Vector2(51.,20.),Vector2(46.,23.),Vector2(39.4,21.6),Vector2(41.6,14.),Vector2(64.6,10.4),Vector2(44.4,9.)]
const FOLK := {
	"imelde":["Imelde","Locanda Sotto il Livello","mira",Color(.7,.48,.4),Color("7a3e28"),1.04,[[6.,"locanda"],[13.,"fuoco"],[14.,"locanda"],[23.,"casa imelde"]]],
	"fedora":["Fedora","Reclami contro il mare","mira",Color(.4,.5,.6),Color("d8d4cc"),.97,[[7.,"sportello"],[13.,"fuoco due"],[14.,"sportello"],[21.,"casa fedora"]]],
	"prisca":["Prisca","Guardia, tiene la scala pronta","mira",Color(.44,.5,.42),Color("3a2a22"),1.06,[[6.,"porta riva"],[13.,"fuoco"],[14.,"porta strada"],[21.,"porta prua"],[3.,"casa guardie"]]],
	"olindo":["Olindo","Guardia, soffre a terra","smith",Color(.52,.44,.5),Color("5a5048"),1.05,[[7.,"porta prua"],[12.5,"fuoco due"],[13.5,"porta prua"],[20.,"porta riva"],[2.,"casa guardie"]]],
	"dalia":["Dalia","Della nave di dritta","mira",Color(.8,.56,.5),Color("a8763a"),1.,[[7.,"panni dritta"],[13.,"fuoco tre"],[14.5,"panni dritta"],[21.,"casa dritta"]]],
	"arturo":["Arturo","Della nave di manca","smith",Color(.46,.58,.7),Color("2e2620"),1.02,[[7.,"panni manca"],[12.5,"fuoco due"],[14.,"panni manca"],[21.,"casa manca"]]],
	"zosimo":["Zosimo","Palombaro, sta risalendo","smith",Color(.72,.56,.34),Color("8a8478"),1.06,[[7.,"panca"],[13.,"fuoco tre"],[14.,"panca"],[22.,"casa zosimo"]]],
	"callisto":["Callisto","Tonici e ombrelli","smith",Color(.5,.6,.5),Color("6a4a30"),.99,[[8.,"ombrelli"],[13.,"fuoco"],[15.,"ombrelli"],[21.,"casa callisto"]]],
	"cino":["Cino","Sette anni, aspetta la pioggia","smith",Color(.86,.72,.4),Color("4a3222"),.7,[[8.,"pozza"],[12.,"fuoco tre"],[14.,"molo"],[17.,"pozza"],[20.5,"casa imelde"]]],
	"livia":["Livia Sorgo","Gabbiera, sta contando","mira",Color(.62,.78,.8),Color("9ab0b4"),1.,[[0.,"prua"]]],
	"ombrello":["Un uomo con l’ombrello","Sotto, piove","smith",Color(.4,.44,.5),Color("5a5650"),1.,[[0.,"passeggiata"]]],
}
const GUARDS := ["prisca","olindo"]
const THERE := {"ombrello":"@ombrello","livia":"!+cento"}
const CALLED := [["fedora","built day","mutua"],["dalia","+vicini day","in mezzo"],["arturo","+vicini day","in mezzo due"]]
const MEET := {"imelde":"locanda","fedora":"sportello","prisca":"porta riva","olindo":"porta prua","dalia":"panni dritta","arturo":"panni manca","zosimo":"panca","callisto":"ombrelli","cino":"pozza","livia":"prua"}
const SERVICES := {
	"imelde":[["rest"]],
	"callisto":[["tonic",12],["brew"]],
	"fedora":[["gift",30,"Fedora sfoglia i reclami e ne tira fuori uno accolto. «Il numero quattrocentosei. Motivo: \"il mare mi ha preso una scarpa\". Esito: favorevole.»\n\nTi consegna un pacchetto. Dentro c’è una scarpa, e dentro la scarpa trenta corone.\n\n«Il signore è venuto a prendere la scarpa e non le corone. Era un uomo di principio. Le tenga lei.»"]],
	"ombrello":[["alms"]],
}
const HELLO := {
	"imelde":["Serve la zuppa dal terzo piolo della scala. «Io a terra ci sto. Però un piede lo tengo su, che non si dica.»","«Locanda Sotto il Livello. Del mare, si capisce. Se torna, il primo giro lo offre lui.»"],
	"fedora":["«Ufficio reclami contro il mare. Prenda il numero.» Il numero è l’uno. «Oggi c’è poca fila.»","«Ventisei anni di reclami, tutti protocollati. Quando il mare ha tempo, io sono qui.»"],
	"prisca":["Ha una scala a pioli legata alla schiena. «Guardia. Se arriva l’acqua, apro la scala. Se arrivano i banditi, la uso per dargliela in testa.»","«Nove anni alla finestra. Da lassù sembravate tutti piccoli. Alcuni lo siete rimasti.»"],
	"olindo":["Si tiene a un palo. «Non si muove niente. Capisci? La terra. Sta ferma. Come fate a non vomitare?»","«Sono nato su una nave ferma, e ho il mal di terra. Il dottore dice che passa con le onde.»"],
	"dalia":["Parla a voce altissima. «BUONGIORNO! Scusa. Sono abituata a parlare con quelli di fronte. Otto metri.»","«Alla finestra ero spiritosa. Qui giù non so dove mettere le mani. Lassù avevo il davanzale.»"],
	"arturo":["Ti saluta con tutt’e due le braccia, da un metro. Poi se ne accorge, e le abbassa una alla volta.","«Dalia ha gli occhi verdi. Per nove anni ho creduto marroni. Ho dovuto rifare tutte le poesie.»"],
	"zosimo":["Da dentro l’elmo la voce arriva con il ritardo di un piano di scale. «Buongiorno. Non ho ancora finito di risalire.»","«Ventisei anni per ventinove metri. Chi risale in fretta si riempie di bolle. Io ho calcolato tutto. Mi mancano tre metri.»"],
	"callisto":["«Ombrelli! Resistenti, mai usati! Nessun cliente si è mai lamentato di essersi bagnato!»","«Il tonico è salato perché l’acqua è salata. L’acqua è salata perché ci piangiamo dentro. È un ciclo. Dodici corone.»"],
	"cino":["Sta con la bocca aperta verso il cielo. «Aaah.» Aspetta. «Aaah.» Richiude. «Niente. Però ho mangiato un moscerino.»","«Imelde dice che la pioggia fa plin. Il nonno dice plic. Io voglio sentirla, e poi decido.»"],
	"livia":["È seduta sulla prua con gli occhi coperti dalle mani. Attraverso le mani si vede la nave. «Novantasei. Novantasette.» Una pausa. «Novantasei.»","«Non farti vedere, sto contando. Se ti vedo sei preso.»"],
	"ombrello":["Sotto l’ombrello piove, piano, soltanto su di lui. «Me lo sono portato dietro io, questo tempo. Mi dispiaceva lasciarlo solo.»"],
}
const SHORT := ["cino","ombrello","livia"]
const TRADE := {"warlock":"«La Mutua offre uno sconto a chi ha già un patto. Il tuo socio ha letto le condizioni e si è commosso.»","ladro":"«Se apri la cassaforte della Mutua, guarda se c’è un violino. È di mio cugino. Suona male, ma è suo.»","bardo":"«Una canzone! Di quelle con il mare, che poi ti spiego dove sbagli.»","ranger":"«Le frecce qui volano dritte. Anche i cormorani, purtroppo: non hanno dove andare.»","negromante":"«La gabbiera sulla prua non dà fastidio a nessuno. Conta. Lasciala finire.»","druido":"«Se cresce qualcosa anche qui, dicci che cos’è. Noi per sicurezza lo innaffiamo a parole.»","chierico":"«Una benedizione alle palafitte? Ai pali, soprattutto. Il resto si arrangia.»","emomante":"«Nel pozzo i riflessi si facevano avanti per meno di quello che perdi tu a colazione.»"}
const ORIGIN := ["«Vieni da terra? Si vede. Appoggi il piede come se te lo tenessero.»","«Un elfo! Mia nonna ne vide passare uno dalla finestra, trent’anni fa. Dicci se eri tu, che c’è una scommessa.»","«Un nano, e noi abitiamo sui pali. Ti teniamo la scala, non fare complimenti.»","«Bel pelo. Quando pioverà ci metterai una settimana ad asciugare. Ti invidiamo già.»","«Sei pallido come chi è stato alla finestra nove anni. Accomodati, sei di casa.»"]
const CAMP := [
	"«La Mutua assicura contro il ritorno del mare. Paghi con una cosa a cui tieni, e loro la mettono in cassaforte perché non ti si bagni. Mio cognato ha assicurato l’allegria. È al sicuro. Lui no.»",
	"«Senza sirene si dorme. E chi dorme la mattina non firma. Era così semplice che ci siamo vergognati.»",
	"«La Mutua ha chiuso, e ognuno si è ripreso il suo. Mio cognato ha riso per due ore. Poi ha riso anche mia cognata, ma di lui.»",
	"«Fedora fa una sala da ballo dove c’erano gli sportelli. Storta. Dice che se il pavimento pende, la gente si incontra in basso.»",
	"«Hanno ricominciato con le sirene. Mio cognato si è messo la mano in tasca e ci ha tenuto dentro l’allegria.»",
]
const NEWS := [
	["acqua","«L’acqua è tornata alla caviglia, e le palafitte servono. Per nove anni ci hanno preso in giro. Adesso affittano.»"],
	["secco","«Il mare non torna, e noi sui pali ci siamo rimasti. Si vede meglio chi arriva. E si butta giù la spazzatura con più soddisfazione.»"],
	["marea","«Alta alle sei, bassa alle sei. Ho comprato due scale: una per salire e una per scendere. Il commerciante era molto convincente.»"],
	["+rimborso","«Hanno rimborsato tutti! Per una tazza d’acqua! Salvo Errore ha dovuto firmare centododici volte, e alla fine firmava volentieri.»"],
	["+vicini","«Dalia e Arturo si sono sposati, e adesso litigano sottovoce. Prima li sentivano da tutte e due le navi. Ci manca un po’.»"],
	["+otto_metri","«Dalia e Arturo si sono sposati a otto metri di distanza, con la corda in mezzo. Lui ha detto sì, lei ha detto COSA?, lui ha detto SÌ. Abbiamo pianto tutti.»"],
	["+senza_elmo","«Zosimo gira senza elmo. Ha le orecchie bianchissime. Dice che il mondo fa un rumore tremendo e che non lo cambierebbe.»"],
	["+tre_metri","«Zosimo è arrivato in superficie. Ci ha messo ventisei anni e una scala a pioli. In cima ha detto: be’, carino.»"],
	["+cento","«La notte non si sente più contare, dalla prua. È bello. Però qualcuno di noi si sveglia lo stesso, a novantasette.»"],
	["+da_capo","«La sera i bambini vanno a nascondersi alla prua. Quella che conta è bravissima. Nessuno chiede chi sono gli altri due.»"],
	["+pioggia","«È piovuto! Cinque gocce, e una l’ha presa un forestiero. Le altre quattro se le contendono da ieri.»"],
	["mare.free","«Il Cantiere di Domani ha chiuso? Ci avevo un cugino in lista d’attesa. Adesso è in lista per il ritorno.»"],
	["largo.free","«Al largo, quello vero, hanno smesso di vendere i pezzi del mare. Ne avevo comprato uno. Fa un rumore bellissimo, ma solo se lo scuoti.»"],
]
const BARKS := [
	["cino","@gocce",["Plin! No: plic! No: PLOFF!"]],
	["*","@gocce",["Piove! Chi ha un bicchiere?","È bagnata! È proprio bagnata!"]],
	["cino","",["Aaaah.","Quella nuvola ha detto di sì.","Plin o plic?"]],
	["guards","again",["Le sirene. Di nuovo.","Tenete la penna in tasca."]],
	["prisca","",["Scala pronta.","Uno, due, e su. Uno, due, e su."]],
	["olindo","",["Non si muove. Aiuto.","Mi siedo un momento."]],
	["dalia","",["ARTURO! Scusa. Arturo."]],
	["livia","",["Novantasei. Novantasette. Novantasei.","Non vale spostarsi."]],
	["*","night",["Ritira la scala.","La senti, quella che conta?"]],
	["*","acqua",["Alza il piede, che c’è la corrente.","Mi è passato un granchio nella manica."]],
	["*","marea",["Alle sei! Tutti su alle sei!","Il mio sgabello è partito. Domani torna."]],
	["*","free",["Ho di nuovo paura. Che bellezza, è mia.","Oggi non firmo niente."]],
	["*","",["Ancora non mi fido, di questo per terra.","Da lassù si vedeva di più, ma si toccava meno.","Il quinto piolo scricchiola. Vuol bene."]],
]

const STORIES := {
	"polizza":{"title":"Tutti i rischi","icon":"script-text","tint":"a0b0b8","giver":"fedora",
		"offer":[["held","Fedora timbra un foglio, lo gira, timbra anche il retro.\n\n«Reclamo numero quattrocentosette. Contro la Mutua del Naufragio.» Si toglie gli occhiali. «È mio.»\n\nCi mette un po’.\n\n«Ogni notte suonano una sirena, dicono che il mare arriva, e la gente firma. Io ho assicurato la risata di mio marito. Lui non c’è più, e avevo paura di perderla. Mi hanno detto: in cassaforte non si bagna.» Rimette gli occhiali. «Non si bagna. Non si sente nemmeno.»"],"Fedora ha davanti il reclamo numero quattrocentosette, con la firma ancora aperta.\n\n«La Mutua ha chiuso» dice. «E io qui ho un reclamo senza controparte. Non so archiviarlo. Mi racconta com’è andata, per il verbale?»\n\nHa la penna in mano, ma non la tiene come una che vuole scrivere."],
		"yes":"Vado a protestare","steps":[
			{"help":"Dalla strada di ponente si vedono gli sportelli della Mutua del Naufragio.","travel":"Osserva la Mutua da lontano","skip":"calm",
				"read":[Vector2(-20.,29.4),"Osserva"],"head":"La Mutua del Naufragio",
				"say":"Tre sirene a manovella, una fila di sportelli, una cassaforte grande come una cappella. Sopra, in lettere gentili: «E SE TORNA?»\n\nSalvo Errore, perito, passeggia con un timbro alto quanto un uomo. Quando traccia la riga rossa colpisce dritto: basta un passo di lato. Quando timbra, il timbro si incolla, e per un momento il documento è lui.\n\nA uno sportello una vecchia assicura il nome del suo cane. L’agente scrive, serio. Fuori dalla porta il cane aspetta, e quando lei lo chiama non si gira più.",
				"yes":"Ho visto abbastanza","fx":{"reveal":[Vector2(-49,11),30.]}},
			{"help":[["+sinistro","Hai una tazza di mare vero. Lo sportello dei sinistri è in fondo alla Mutua, verso mezzogiorno: depositala, e dovranno pagare tutti."],"Tre strade: batti il Perito; zittisci le tre sirene, e metà degli agenti andrà a casa; oppure denuncia un sinistro. La polizza paga se il mare arriva davvero: ne basta una tazza. Sotto la nave di Saverna, a levante, il legno gocciola ancora."],
				"travel":"Chiudi la Mutua a modo tuo","skip":"calm",
				"ways":[[Vector2(56.,-28.),"Raccogli il mare","-sinistro",{"mark":["sinistro"],"sound":"gush","pitch":1.6},"Una tazza d’acqua di mare, goccia a goccia • Trema anche se la tieni ferma"],
					[Vector2(-54.,21.4),"Denuncia il sinistro","+sinistro",{"free":"rimborso","mark":["pagati"],"sound":"bell","pitch":1.3},"Posi la tazza sullo sportello. L’agente la guarda, ci mette un dito, se lo porta alla bocca. Impallidisce.\n\n«Signor perito» chiama. «È mare.»\n\nSalvo Errore si avvicina, annusa, legge la polizza numero uno, la gira, la rilegge. «Una tazza» dice.\n\n«Non c’è scritto quanto.»\n\nSi sente soltanto la penna che cade. Poi si apre la cassaforte, e per primo ne esce il nome di un cane.\n\nCi mettono tutto il pomeriggio. Allegria, violini, un modo di dire, la paura del buio di un bambino che adesso la rivuole. Alla fine resta in fondo una scatola piccola. Il Perito legge l’etichetta e si siede per terra.\n\n«Questa era la mia» dice."]],
				"won":"Le sirene scendono di tono, e finiscono in uno sbadiglio • Torna da Fedora"},
			{"help":"Fedora è al suo sportello, a Sottovento.","who":"fedora",
				"say":[["+rimborso","Fedora prende la scatola con tutt’e due le mani. Firma la ricevuta, perché è fatta così. Poi la apre.\n\nÈ una risata bassa, che parte tardi, da uno che ha capito la battuta dopo gli altri. Dura quattro secondi. Fedora la ascolta con la testa piegata.\n\n«Ecco» dice. «Rideva sempre quando avevo già cambiato argomento.»"],["+affamati","«Me l’ha riportata un agente» dice Fedora. «Un ragazzo. Si è scusato, e poi ha chiesto se poteva fare un reclamo anche lui. Contro sé stesso.» Mette la scatola nel cassetto, non lo chiude. «Gli ho dato il quattrocentootto. Il quattrocentosette lo archivio: accolto.»"],"«Alla fine l’avete preso a spadate» dice Fedora. «Non è una procedura.» Apre la scatola, e una risata bassa, in ritardo, fa il giro dello sportello.\n\nLei non dice niente fino alla fine. Poi mette un timbro.\n\n«Ma è una procedura che accetto.»"],
				"yes":"E adesso?","then":"Lascia lo sportello aperto, che non l’ha mai fatto, e va a sedersi vicino al fuoco.\n\nA cena Callisto racconta quella dell’ombrello e del vescovo. Ridono tutti. Poi, quando si è già passati ad altro, dalla tasca di Fedora ride uno.","bye":"Buona serata, Fedora","end":[95,7,15,true]},
		]},
	"nozze":{"title":"Otto metri","icon":"ring","tint":"d0909a","giver":"dalia",
		"offer":"«IO E ARTURO CI SPOSIAMO!» grida Dalia. Poi si guarda intorno. «Scusa. Volevo dirtelo piano.»\n\nSi avvicina, e non sa quanto.\n\n«Nove anni da finestra a finestra. Otto metri. Abbiamo parlato di tutto. So che cosa sogna. So come tossisce.» Si guarda le mani. «Poi siamo scesi. E da vicino ha le orecchie. E un odore. Buono, ma nessuno me l’aveva detto. Lui dice che io respiro.»\n\nAbbassa ancora la voce, che per lei è un mestiere nuovo.\n\n«Le nonne non si parlano, la torta è senza strada, e noi due appena siamo vicini diventiamo muti. Ci dai una mano?»",
		"yes":"Ci penso io","steps":[
			{"help":"Per nove anni si sono mandati le cose con una cordicella fra le finestre. Qualcuna è caduta fuori dal paese: cercane tre, sulle strade intorno alle navi.","travel":"Cerca i regali caduti",
				"seek":[[Vector2(-10.,31.4),"Raccogli","Un anello fatto con un chiodo da nave • Dentro c’è inciso «8 m»"],[Vector2(16.,30.),"Raccogli","Una lettera legata a un sasso, per farla arrivare • «Ti avrei detto di più, ma pesava»"],[Vector2(3.,46.),"Raccogli","Due bicchieri uniti da uno spago teso • Se ne accosti uno all’orecchio senti ancora qualcuno che sta zitto"]],
				"won":"Un anello, una lettera, un telefono di spago • Restano le nonne, e la torta"},
			{"help":"La torta è di Imelde, ed è di quattro piani di sale e zucchero. Si scioglie in fretta: portala di corsa dalla locanda fino all’incrocio delle due navi, dove aspettano le nonne.","travel":"Prendi la torta alla locanda",
				"race":[Vector2(57.6,10.4),"Solleva la torta"],"gates":[Vector2(44.,16.4),Vector2(31.,24.),Vector2(20.,28.6),Vector2(10.,32.),Vector2(0.,35.)],"time":21.,"tint":"ffd8e0",
				"call":"Il quarto piano pende • Corri, e non guardarla!","run":"Porta la torta all’incrocio prima che si sciolga","lost":"È diventata una zuppa dolce • Imelde ne aveva fatta un’altra. «Conosco i miei clienti.»","won":"Le nonne la assaggiano nello stesso momento • «Troppo sale» dicono insieme, e si guardano"},
			{"help":"C’è chi vive dello spazio fra due persone, e queste nozze gliene tolgono. Non ha un corpo fermo: interrompilo mentre canta, o spezzalo con due crepe.","travel":"Aspetta all’incrocio delle due navi",
				"at":Vector2(0.,36.),"from":Vector2(0.,44.),"verb":"Chiama gli sposi","call":"La Distanza • «Un po’ più in là. Ancora. Ecco: così vi vedete meglio.»","pitch":.5,
				"fight":[[[Foe.ECHO,Vector2.ZERO,"La Distanza",Beast.WEEPER,1]]],"won":"La Distanza si accorcia, si accorcia, e finisce fra due dita • Adesso tocca agli sposi"},
			{"help":"Dalia e Arturo sono arrivati all’incrocio, uno per parte, e non sanno dove mettersi.","travel":"Torna all’incrocio",
				"read":[Vector2(0.,36.),"Sposali"],"reach":4.,"head":"Le nozze",
				"say":"Ci sono tutti, sulle due navi e sotto. Le nonne dividono una sedia.\n\nDalia è da una parte, Arturo dall’altra. Hanno provato a mettersi vicini e hanno smesso di parlare. Hanno provato a mettersi lontani e si sono messi a gridare benissimo.\n\n«Che cosa facciamo?» grida Arturo.\n\n«Decidi tu!» grida Dalia.\n\nGuardano te.",
				"choices":[{"row":"«Vicini. Le parole arriveranno»","fx":{"mark":["vicini"],"love":8,"fame":1,"sound":"bell","pitch":.8},"then":"Fanno un passo. Un altro. All’ultimo, quello corto, chiudono gli occhi tutti e due.\n\nNon dicono niente per un tempo che imbarazza le nonne.\n\nPoi Dalia dice una cosa così piano che non la sente nessuno. Sulle due navi si sporgono tutti. «Cosa ha detto?»\n\nArturo si volta, rosso fino a quelle orecchie. «È per me» dice."},
					{"row":"«A otto metri. È la vostra misura»","fx":{"mark":["otto_metri"],"love":7,"find":true,"sound":"bell"},"then":"Tendono la cordicella. Lui da una parte, lei dall’altra, e in mezzo tutto il paese, per una volta, tutto da una parte sola.\n\n«SÌ!» grida Arturo.\n\n«COSA?»\n\n«SÌ!»\n\n«ANCH’IO!»\n\nL’anello parte lungo il filo, scintillando, e ci mette il tempo di una vita piccola. Poi, senza che nessuno glielo dica, si mettono tutti e due ad arrotolare la corda, ognuno dalla sua parte. Piano. C’è tempo."}]},
			{"help":"Arturo è vicino ai panni della nave di manca.","who":"arturo",
				"say":[["+vicini","«Russa» dice Arturo, incantato. «In nove anni non me l’aveva mai detto. Che altro mi nasconde?»\n\nTi stringe la mano, e la distanza è quella giusta."],"«Oggi siamo a sei metri» dice Arturo. Ti mostra la corda, con i nodi. «Un nodo al giorno. Dalia dice che a quattro si sente già il profumo del pane che tengo in tasca.»\n\nSi tocca la tasca. «Ce l’ho messo apposta.»"],
				"yes":"Auguri, Arturo","end":[75,6,9,true]},
		]},
	"fondo_secco":{"title":"Il palombaro all’asciutto","icon":"water-well","tint":"c0a060","giver":"zosimo",
		"offer":"Zosimo è seduto dritto, con l’elmo di rame avvitato e le scarpe di piombo unite. Dall’elmo esce un tubo, passa sotto la panca e se ne va verso ponente.\n\n«Ero sul fondo quando il mare è andato via» dice. «Ho sentito tirare. Poi non c’era più la risalita. Però il regolamento è chiaro: un metro alla volta, e soste lunghe, o il sangue bolle.»\n\nAlza un dito di tela cerata.\n\n«Su, in barca, alla pompa, c’è Evasio. È lui che mi dà l’aria. Da un po’ la sento stanca.» Una pausa col fiato dentro. «Non è che mi vai a vedere se sta bene? Segui il tubo. Io non posso alzarmi. Mi mancano tre metri.»",
		"yes":"Seguo il tubo","steps":[
			{"help":"Il tubo dell’aria parte dalla panca di Zosimo ed esce dal paese. Ci corre dentro un respiro, che si vede come una luce: restagli accanto.","travel":"Trova il tubo alla panca",
				"follow":[Vector2(33.6,13.4),"Segui il respiro"],"path":[Vector2(31.,21.),Vector2(20.,28.),Vector2(6.,33.),Vector2(0.,42.),Vector2(-6.,49.)],
				"ambush":{2:[[Foe.BLADE,Vector2(-2.,0),"Chi vende l’aria",Beast.TOLL],[Foe.BLADE,Vector2(2.,0),"Chi vende l’aria",Beast.TOLL]]},
				"words":{0:"Il respiro va e viene • Quando viene, spinge",1:"Qui il tubo è rattoppato con un calzino • Un lavoro fatto bene",3:"Il terreno scende • È il punto più basso di tutto il porto"},
				"tint":"ffe0a0","call":"Un respiro entra nel tubo e parte • Seguilo","run":"Resta accanto al respiro","lost":"Il respiro torna indietro • Non si va avanti senza chi ti aspetta","won":"La pompa è qui, su una barca posata sul fondo • Si muove da sola"},
			{"help":"Accanto alla pompa c’è un quaderno.","travel":"Avvicinati alla pompa",
				"read":[Vector2(-6.,49.),"Leggi il quaderno"],"reach":4.,"head":"Il quaderno di Evasio",
				"say":"«Giorno 1. Il mare è andato via con la barca e tutto. Zosimo è giù. Pompo.»\n\n«Giorno 40. Potrebbe togliersi l’elmo, l’aria c’è. Ma se glielo dico io, dal tubo, sente solo soffiare. Pompo.»\n\n«Anno 6. Ho provato ad andare da lui. Dopo dieci passi la pompa rallenta. Sono tornato.»\n\n«Anno 19. Sono stanco. Però quando pompo mi sembra che lui canti.»\n\nL’ultima pagina non ha data. «Ho chiesto a qualcuno di darmi il cambio. Ha detto di sì una cosa grossa, che sta qui sotto. Pesa molto. Non mi piace come guarda il tubo.»\n\nSulla leva ci sono due impronte di mani, lucide. Le mani non ci sono più.",
				"yes":"Prendi il posto di Evasio"},
			{"help":"Quello che ha dato il cambio a Evasio è la pressione: tutto il mare che c’era sopra, e che non sa di essersene andato. Resta nel cerchio e tieni la pompa in moto.","travel":"Tieni la pompa",
				"stand":[Vector2(-4.,50.),"Prendi la leva"],"radius":5.5,"time":34.,"every":12.,"from":Vector2(6.,50.),
				"waves":[[[Foe.BURIED,Vector2(-2.,0),"Un metro d’acqua"],[Foe.BURIED,Vector2(2.,0),"Un altro metro"]],[[Foe.HEAD,Vector2.ZERO,"Il Peso",Beast.FERRYMAN,1]]],
				"tint":"ffe0a0","call":"La leva scende da sola, e tira • «Giù» dice qualcosa. «Giù, giù»","run":"Resta nel cerchio e continua a pompare","lost":"La pompa si ferma • In fondo al tubo qualcuno tossisce. Riprova, presto","won":"Il Peso si solleva, e se ne va in alto, dov’era sempre stato • L’aria adesso passa da sola"},
			{"help":"Zosimo aspetta sulla panca, con l’elmo in testa.","who":"zosimo",
				"say":"Ti lascia parlare fino in fondo. Dal vetro non si vede niente, solo il tuo riflesso, molto piccolo.\n\n«Ventisei anni» dice poi. «E io che ogni tanto gli dicevo: di più.»\n\nIl tubo ha smesso di soffiare. Lui respira lo stesso. Se ne accorge dopo un po’.\n\n«Non sono mai arrivato in cima. Mi mancano tre metri.» Alza la testa pesante e guarda la casa sulle palafitte, e la scala. «È un regolamento. Evasio il suo l’ha rispettato.»",
				"choices":[{"row":"Svitagli l’elmo, adesso","fx":{"mark":["senza_elmo"],"love":8,"fame":1,"sound":"gush","pitch":1.4},"then":"Il primo giro stride. Al terzo esce un sospiro che sa di gomma, di rame e di un’estate di ventisei anni fa.\n\nSotto c’è un uomo con i capelli bianchi e gli occhi da ragazzo. Chiude tutto: occhi, bocca, naso. Aspetta che il sangue bolla.\n\nNon bolle.\n\n«Ah» dice, assordato dal fuoco, dalle voci, da un cucchiaio che cade. «Ma fate sempre tutto questo rumore?»\n\nE ride, e la risata, per la prima volta, non torna indietro."},
					{"row":"Accompagnalo per gli ultimi tre metri","fx":{"mark":["tre_metri"],"love":7,"find":true,"sound":"bell","pitch":.7},"then":"Lo prendi sottobraccio. Le scarpe di piombo lasciano buche rotonde.\n\nLa scala ha dieci pioli. Uno al minuto, come da regolamento. Al quinto fa una sosta. Il paese intero è uscito a guardare e nessuno dice niente, nemmeno Dalia.\n\nAll’ultimo piolo si ferma, si volta, si svita l’elmo da solo.\n\n«Superficie» dice.\n\nSi guarda intorno: i pali, i panni, una nave sdraiata, un bambino con la bocca aperta verso il cielo. Poi guarda in basso, verso la pompa, che da lì si vede.\n\n«Evasio! Sono su!»"}]},
			{"help":"Cino vuole sapere una cosa sul fondo del mare.","who":"cino",
				"say":[["+senza_elmo","Cino ha in testa l’elmo di rame. Gli arriva alle spalle.\n\n«ME L’HA REGALATO» rimbomba. «QUI DENTRO SI SENTE IL MARE.» Ci pensa. «NO. SONO IO.»"],"Cino guarda la scala con rispetto.\n\n«Io quella scala la faccio in tre salti» dice. «Lui ci ha messo ventisei anni.» Conta sulle dita, rinuncia. «Deve essere bellissima, se uno la fa piano.»\n\nSale un piolo. Aspetta."],
				"yes":"Ciao, Cino","end":[80,6,9,true]},
		]},
	"novantasette":{"title":"Novantasette","icon":"timer-sand","tint":"9ac8c8","giver":"livia",
		"offer":"«Novantacinque. Novantasei. Novantasette.» Livia Sorgo, gabbiera, tiene le mani sugli occhi. Sono mani che lasciano passare la luce. «Novantasei.»\n\n«Vai indietro» le dici.\n\n«Lo so.» Non si volta. «La notte della tempesta giocavo a nascondino con i mozzi. Sante e Maso. Sei anni per uno. Non volevo che avessero paura, allora ho detto: nascondetevi bene, io conto fino a cento.» Il vento le passa attraverso i capelli e non li muove. «A novantasette è arrivata l’onda.»\n\nUna pausa.\n\n«Se arrivo a cento devo andare a cercarli. E se li cerco, può darsi che non li trovi. Tu li hai visti?»",
		"yes":"Guardo dove si sono nascosti","steps":[
			{"help":"Due bambini di sei anni si nascondono vicino, ma dove credono di essere lontani. Cerca intorno alla nave e lungo la strada che porta in paese.","travel":"Cerca i nascondigli",
				"seek":[[Vector2(59.,-30.),"Guarda sotto","Una coperta tesa fra due legni • Sotto è ancora tiepido, e qualcuno trattiene una risata"],[Vector2(49.,-17.),"Guarda dietro","Una botte senza fondo • Dentro, a matita: «QUI NO CI A GIA GUARDATO»"],[Vector2(46.,-35.),"Guarda dentro","Due paia di scarpe piccole, una accanto all’altra, lasciate fuori per non fare rumore"]],
				"won":"Sono qui • Non si sono mai mossi: nessuno ha detto che il gioco era finito"},
			{"help":"Per finire la conta servono i numeri che mancano. Sono scritti su tre campane di boa, accanto alla nave: suonale in ordine, dal più piccolo al più grande.","travel":"Raggiungi le tre campane",
				"puzzle":[[Vector2(56.,-37.),"Suona la campana col cento","Cento. Da qualche parte due bambini si danno di gomito"],[Vector2(47.,-31.),"Suona la campana col novantotto","Novantotto. Livia smette di respirare, per quel che respira"],[Vector2(53.,-31.6),"Suona la campana col novantanove","Novantanove. L’acqua che non c’è si ritira di un passo"]],"order":[1,2,0],"sound":"bell",
				"hint":"Novantotto, novantanove, cento.","lost":"Livia scuote la testa • «Così non vale. Novantasei. Novantasette.»","won":"I numeri ci sono tutti • Livia si alza in piedi, sempre con le mani sugli occhi"},
			{"help":"L’onda di quella notte è rimasta lì vicino, ad aspettare che qualcuno riprenda a contare. Tienila lontana finché Livia arriva in fondo.","travel":"Aiuta Livia a contare",
				"at":Vector2(52.,-32.),"from":Vector2(56.,-24.),"verb":"«Conta. Ci sto io»","call":"«Novantotto» dice Livia • L’onda si volta","again":"«Novantanove» • Adesso l’onda ha una faccia","pitch":.45,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Schiuma",Beast.DROWNED],[Foe.BLADE,Vector2(2.,0),"Schiuma",Beast.DROWNED]],[[Foe.HEAD,Vector2.ZERO,"L’Onda di quella notte",Beast.FERRYMAN,1]]],"won":"L’onda si rompe, bassa, ai piedi della prua • Manca un numero solo"},
			{"help":"Livia ha un numero in bocca e non sa se dirlo.","travel":"Torna da Livia",
				"read":[Vector2(52.,-32.),"Ascolta"],"reach":5.,"head":"Livia Sorgo",
				"say":"Dietro una botte senza fondo qualcuno sussurra: «Zitto, che arriva.» Qualcun altro: «Zitto tu.»\n\nLivia li sente. Sorride, con le mani sugli occhi, come si sorride quando si fa finta.\n\n«Se dico cento, li trovo. E poi li porto a casa: è tardi, hanno sei anni.» Una pausa. «Oppure ricomincio da uno. Sono così bravi a nascondersi. E qui, la sera, si sentono altri bambini.»\n\nAspetta che lo dica tu.",
				"choices":[{"row":"«Cento»","fx":{"mark":["cento"],"love":8,"fame":1,"sound":"bell","pitch":.5},"then":"«Cento» dice Livia. Toglie le mani dagli occhi.\n\n«CHI È DENTRO È DENTRO, CHI È FUORI È FUORI! ARRIVO!»\n\nLa sentono fino al paese. Poi due risate, che scappano da dietro la botte in due direzioni sbagliate, e lei che fa finta di non vederli, e poi li vede, e li prende in braccio tutti e due, che non ci stanno, e ci stanno.\n\n«Tana» dice Maso, già mezzo addormentato.\n\nQuando il vento gira, sulla prua non c’è nessuno. Restano le scarpe. Le hanno lasciate apposta: a casa si entra scalzi."},
					{"row":"«Ricomincia da uno»","fx":{"mark":["da_capo"],"love":7,"find":true,"sound":"bell","pitch":1.2},"then":"Livia resta ferma un momento. Poi ride, e si rimette le mani sugli occhi, e stavolta è un gioco.\n\n«UNO!» grida. «DUE!»\n\nDa dietro la botte partono quattro piedi scalzi. Poi, dalla strada del paese, altri due, con le scarpe: Cino ha sentito contare, e ci sono cose che un bambino non chiede.\n\n«C’è posto?» bisbiglia alla botte.\n\n«Se stai zitto» rispondono in due."}]},
			{"help":"Fedora tiene il registro delle cose del mare. Questa la deve sapere.","who":"fedora",
				"say":[["+cento","Fedora apre il registro alla lettera S. Sante. Sorgo. Li cerca con il dito, li trova.\n\nDi solito mette un timbro. Stavolta scrive a mano, piccolo, una parola sola, e gira il quaderno perché tu la legga.\n\n«Trovati.»"],"«Un reclamo per schiamazzi» dice Fedora. «Da ieri sera. Bambini che corrono intorno alla nave fino a tardi, tre, dice il denunciante. Io ne conosco uno.»\n\nTi guarda da sopra gli occhiali. Prende il foglio, lo piega, ne fa una barchetta.\n\n«Respinto» dice. «Che giochino.»"],
				"yes":"Buonanotte, Fedora","end":[80,7,10,true]},
		]},
	"ritorno_secca":{"title":"Sportelli aperti","icon":"script-text","tint":"a03a2a","giver":"","forced":true,
		"steps":[{"help":"Omissis, il vice perito, ha riaperto gli sportelli della Mutua. Chiudili prima che a Sottovento qualcuno assicuri di nuovo una risata.","travel":"Riprendi la Mutua","ways":[],"won":""}]},
}
