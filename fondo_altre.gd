extends RefCounted

# More stories for Bassavolta (how one is written: contrada_storie.gd).
const Foe = preload("res://valbruma_foe.gd")
const Beast = preload("res://branco.gd")
const NEWS := [
	["+insegna_su","«L’insegna di Ghiera è stata alzata di un palmo. Gisella ci è passata sotto dritta. Ha pianto. Sarà la polvere.»"],
	["+insegna_tutti","«Quarto bozzo per Gisella! Però adesso l’insegna chiede scusa. L’hanno incisa apposta.»"],
	["+biondo","«Nerofumo si è lavato! È biondo. Biondissimo. Non l’ha riconosciuto nessuno, e gli hanno venduto il carbone.»"],
	["+biondo_ciocca","«Nerofumo ha una ciocca bionda, davanti. La tiene pulita con la mollica. Il resto, dice, è l’uniforme.»"],
]
const TALES := {
	"insegna":{"title":"Attento alla testa","icon":"hammer","tint":"d8b080","giver":"gisella",
		"offer":"Gisella si china per salutarti, e picchia lo stesso: contro una lampada.\n\n«Quattro» dice, tastandosi la fronte. «No. Quella conta come la terza.»\n\nSi siede per terra, che è l’unico posto sicuro.\n\n«Mi vogliono tutti bene, qui. Mi hanno fatto un letto con due letti. Mi lasciano piangere. Ma ogni porta mi ricorda che sono venuta da fuori.» Abbozza un sorriso. «Lima dice che una volta, nella miniera, passavano i giganti. Che c’era una porta alta. Lo dice per gentilezza, credo. Ma se fosse vero…»",
		"yes":"Cerchiamo la porta alta","steps":[
			{"help":"Se dei giganti lavoravano qui, hanno lasciato tracce in alto. Guarda sopra la tua testa, nella galleria verso la vecchia miniera.","travel":"Cerca in alto, nella galleria",
				"seek":[[Vector2(-49.6,16.),"Guarda in alto","Una mano di fuliggine, sul soffitto • Larga come uno scudo. Qualcuno si reggeva"],[Vector2(-49.,2.),"Guarda in alto","Una nicchia per il lume, a tre metri • Dentro, una candela grossa come un braccio"],[Vector2(-44.,-6.),"Guarda in alto","Una scritta, scalpellata dall’alto in basso: «ATTENTO AI PIEDI»"]],
				"won":"Attento ai piedi • I giganti c’erano. E avevano paura di pestare gli altri"},
			{"help":"Gli ultimi capisquadra stanno abbassando le volte per risparmiare sul lume. Fermali prima che arrivino alla scritta.","travel":"Ferma chi abbassa le volte",
				"at":Vector2(-46.,-3.),"from":Vector2(-53.,-6.),"verb":"«Lasciate su quel soffitto»","call":"«Un palmo di meno! Chi è alto, si adegua!»","pitch":.8,
				"fight":[[[Foe.BLADE,Vector2(-2.,0),"Chi cerca altre braccia",Beast.TOLL],[Foe.BLADE,Vector2(2.,0),"Chi cerca altre braccia",Beast.TOLL]],[[Foe.HEAD,Vector2.ZERO,"Il Capomastro Basso",Beast.CHIEF],[Foe.PREY,Vector2(2.4,0),"Cane da miniera",Beast.WOLF]]],"again":"«Le teste costano meno delle volte!»","won":"Il Capomastro alza gli occhi, vede la mano di fuliggine, e misura la sua • Se la mette in tasca"},
			{"help":"Racconta a Gisella della scritta. Ghiera è uscita ad ascoltare, col martello dell’insegna in mano.","who":"gisella",
				"say":"«Attento ai piedi» ripete Gisella. Le trema il mento, lassù.\n\n«La polvere» dicono in tre.\n\nGhiera guarda la sua insegna. ATTENTO ALLA TESTA. L’ha appesa suo nonno, e ci ha sbattuto anche lui, che era un metro e venti, perché era storta.\n\n«Io la posso alzare» dice Ghiera, burbera. «Ci metto un pomeriggio. Oppure…» Si gratta l’orecchio col martello. «Lo sai che ormai aspettiamo tutti il rumore? Se non fai toc, non cominciamo a mangiare.»",
				"choices":[{"row":"«Alzala. Che entri come tutti»","fx":{"mark":["insegna_su"],"love":9},"end":[80,5,2,true],"then":"La alzano in otto, uno sulle spalle dell’altro, e l’ultimo è Scintilla che misura.\n\n«Uno e novanta!» grida. «Ne avanza dieci!»\n\nGisella si alza in piedi. Tutta. Fa un passo sotto l’arco, e niente.\n\nSilenzio.\n\nPoi Ghiera, dal banco, dà un colpo di mestolo su una pentola. Toc. «Adesso si mangia» dice."},
					{"row":"«Lasciala. E scriveteci le due cose»","fx":{"mark":["insegna_tutti"],"love":8,"fame":1},"end":[80,5,2,false],"then":"Lima la incide quella sera stessa, senza errori.\n\nATTENTO ALLA TESTA, da una parte. ATTENTO AI PIEDI, dall’altra. In mezzo, piccolissimo: «scusa».\n\nIl giorno dopo: toc.\n\n«Scusa» legge Gisella. Si massaggia la fronte. Poi guarda in basso, vede Scintilla a un dito dai suoi stivali, e fa un passo largo largo. «Scusa tu» dice."}]},
		]},
	"biondo":{"title":"Una volta era biondo","icon":"pickaxe","tint":"f0d890","giver":"nerofumo","if":"calm",
		"offer":"Due file di denti ti salutano dal buio.\n\n«Mio fratello Tizzo adesso dorme» dice Nerofumo. «Con gli occhi chiusi, tutta la notte. E io, che per diciannove anni l’ho aspettato sveglio, la sera non so che fare. Allora mi guardo.»\n\nUna pausa nera.\n\n«Non c’è niente da guardare. Ero biondo. Biondo come… non mi ricordo niente di biondo, ecco. Tizzo dice che è una leggenda.» Si passa una mano sulla testa e viene giù un etto di carbone. «Un’acqua sola lo toglie. Quella chiara, della Vena. Ma non mi ci fanno andare: sporco.»",
		"yes":"Ti porto l’acqua chiara","steps":[
			{"help":"Falda conosce tutte le acque di qui. Chiedile dove nasce quella chiara.","who":"falda",
				"say":"«La chiara?» dice Falda. «Ce n’è un dito, alla Vena, fra i cristalli. Non bagna: ricorda. Se la passi su una cosa, la cosa si ricorda com’era.»\n\nTi guarda le mani. Annusa.\n\n«È per Nerofumo.» Non è una domanda. Le orecchie le diventano rosse, e al lume del lago si vede benissimo. «Tre conche. Riempi prima la più alta, sennò non scende. Poi quella di mezzo, poi quella in basso. E fai piano. Con… con lui, dico. Dopo. Digli che stava bene anche nero.»",
				"yes":"Glielo dico"},
			{"help":"Alla Vena ci sono tre conche di cristallo. L’acqua scende: prima la più alta, poi quella di mezzo, per ultima la più bassa. La più alta canta acuto, la più bassa canta grave.","hint":"Dalla nota più acuta alla più grave.","travel":"Raggiungi la Vena",
				"puzzle":[[Vector2(43.,-22.),"Apri la conca che canta grave","Dommm • Trattiene tutto"],[Vector2(40.,-28.),"Apri la conca che canta acuto","Tiiin • Un filo d’acqua si affaccia"],[Vector2(48.,-29.),"Apri la conca di mezzo","Laaa • Non sa decidersi"]],
				"order":[1,2,0],"sound":"latch","lost":"L’acqua è tornata su, offesa • Ricomincia dalla nota più alta","won":"L’acqua chiara riempie la borraccia • Dentro si riflette il tuo stivale com’era nuovo"},
			{"help":"Chi ha scavato troppo ha sentito l’acqua: vuole ricordarsi che faccia aveva. Tieni la posizione vicino alla porta grande, finché l’acqua non si calma.","travel":"Difendi l’acqua chiara",
				"stand":[Vector2(40.4,-20.),"Posa la borraccia"],"radius":5.,"far":26.,"time":34.,"every":12.,"from":Vector2(44.,-29.),
				"waves":[[[Foe.BLADE,Vector2(-1.8,0),"Chi ha scavato troppo",Beast.FALLEN],[Foe.BLADE,Vector2(1.8,0),"Chi ha scavato troppo",Beast.FALLEN]],[[Foe.HEAD,Vector2.ZERO,"Il Grande Fuligginoso",Beast.BURNER],[Foe.BLADE,Vector2(2.4,0),"Minatore sonnambulo",Beast.FALLEN]]],
				"call":"L’acqua fa un cerchio, e poi un altro • Nel buio, molti occhi","run":"Resta vicino alla borraccia","lost":"L’acqua si è intorbidata • Lasciala riposare e riprova","won":"Uno ha toccato una goccia, e si è fermato • «Avevo le lentiggini» dice. E va a dirlo agli altri"},
			{"help":"Nerofumo aspetta accanto al suo carbone. Ha portato una sedia, uno specchio di Lima e suo fratello Tizzo, come testimone.","who":"nerofumo",
				"say":"Nerofumo tiene la borraccia come si tiene un uccellino.\n\n«E se non lo ero?» dice. «Biondo. Se era una leggenda? Diciannove anni mi sono detto: sotto, sei un altro.» I denti non sorridono. «Se mi lavo e sotto c’è sempre nero, poi che cosa mi dico?»\n\nGli riferisci le parole di Falda. Tutte.\n\nAnche nel buio, anche col carbone, si vede che è arrossito.",
				"choices":[{"row":"«Lavati. Tutto»","fx":{"mark":["biondo"],"love":9},"end":[95,6,2,true],"then":"L’acqua scende. Nero, nero, nero, grigio.\n\nPoi Bassavolta si illumina.\n\nBiondo. Biondo come il pane, come una lampada, come una cosa che sta fuori al sole. Cardine si fa schermo con la mano.\n\n«Era vero» dice Tizzo, e gli viene da ridere. «Accidenti a te. Era VERO.»\n\nNerofumo si guarda nello specchio. «Buongiorno» dice. «Sono qui. Sopra i denti.»"},
					{"row":"«Una ciocca. Basta per saperlo»","fx":{"mark":["biondo_ciocca"],"love":8},"end":[95,5,2,false],"then":"Una goccia sola, davanti.\n\nLa ciocca viene fuori come una miccia accesa. Nerofumo la guarda incrociando gli occhi.\n\n«C’ero» dice.\n\nIl resto dell’acqua lo riporta lui a Falda, al lago, a piedi, con la ciocca che gli fa luce nella galleria. Ci mette tutto il pomeriggio. Bietta, che dorme in piedi, dice che è tornato dopo cena."}]},
		]},
}
