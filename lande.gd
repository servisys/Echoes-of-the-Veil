extends RefCounted

# Life in the open lands beside the road: camps of enemies, people with an
# errand each, signal towers and chests. The ground is in
# lande_terra.gd, what stands on it in lande_scena.gd, the enemies in branco.gd.
const Foe = preload("res://branco.gd")
const Terra = preload("res://lande_terra.gd")
const Scene = preload("res://lande_scena.gd")
const Ridge = preload("res://observatory.gd")
const Foley = preload("res://foley.gd")
const FIRST := 7000
const LAST := 7999
const NEAR := 36.
const FORGET := 52.
# The fallen of a camp come back after this many seconds.
const REST := 420.
const VISION := 72.
const THIN := .0125
const HIGH := .0046
const DUSK := Color("4a2f33")
# Place and families. The third entry says that they wait in the mud.
const CAMPS := [
	[Vector2(-104,-17),[Foe.ALPHA,Foe.WOLF,Foe.WOLF,Foe.WOLF],false],
	[Vector2(-80,-20),[Foe.WOLF,Foe.WOLF],false],
	[Vector2(-62,-15),[Foe.FALLEN,Foe.FALLEN],false],
	[Vector2(112,-11),[Foe.CHIEF,Foe.TOLL,Foe.TOLL,Foe.TOLL],false],
	[Vector2(39.5,-16),[Foe.TOLL,Foe.TOLL],false],
	[Vector2(-97,71),[Foe.FERRYMAN,Foe.DROWNED,Foe.DROWNED],true],
	[Vector2(-128,65),[Foe.DROWNED,Foe.DROWNED],true],
	[Vector2(-60,95),[Foe.DROWNED,Foe.DROWNED,Foe.DROWNED],true],
	[Vector2(102,95),[Foe.WEEPER,Foe.FALLEN,Foe.FALLEN,Foe.FALLEN],false],
	[Vector2(125,51),[Foe.TOLL,Foe.TOLL,Foe.TOLL],false],
	[Vector2(78,104),[Foe.FALLEN,Foe.FALLEN],false],
	[Vector2(-250,-19),[Foe.ALPHA,Foe.WOLF,Foe.WOLF,Foe.WOLF,Foe.WOLF],false],
	[Vector2(-232,19),[Foe.TOLL,Foe.TOLL,Foe.TOLL],false],
	[Vector2(-168,-18),[Foe.FALLEN,Foe.FALLEN],false],
	[Vector2(262,-11),[Foe.CHIEF,Foe.TOLL,Foe.TOLL,Foe.TOLL],false],
	[Vector2(300,10),[Foe.FALLEN,Foe.FALLEN,Foe.FALLEN,Foe.FALLEN],false],
	[Vector2(186,-19),[Foe.WOLF,Foe.WOLF],false],
	[Vector2(-249,77),[Foe.FERRYMAN,Foe.DROWNED,Foe.DROWNED],true],
	[Vector2(-181,48),[Foe.DROWNED,Foe.DROWNED,Foe.DROWNED],true],
	[Vector2(-286,60),[Foe.DROWNED,Foe.DROWNED],true],
	[Vector2(283,62),[Foe.WEEPER,Foe.FALLEN,Foe.FALLEN],false],
	[Vector2(184,102),[Foe.TOLL,Foe.TOLL,Foe.TOLL],false],
	[Vector2(-506,-27),[Foe.WOLF,Foe.WOLF,Foe.WOLF],false],
	[Vector2(-569,26),[Foe.CHIEF,Foe.TOLL,Foe.TOLL],false],
	[Vector2(-452,-5),[Foe.FALLEN,Foe.FALLEN,Foe.FALLEN],false],
	[Vector2(-524,42),[Foe.ALPHA,Foe.WOLF,Foe.WOLF],false],
	[Vector2(-59,-67),[Foe.FALLEN,Foe.FALLEN,Foe.FALLEN],false],
	[Vector2(-111,-87),[Foe.BURNER,Foe.BURNER,Foe.BURNER],false],
	[Vector2(-186,-76),[Foe.ALPHA,Foe.WOLF,Foe.WOLF,Foe.WOLF],false],
	[Vector2(-235,-111),[Foe.WEEPER,Foe.FALLEN,Foe.FALLEN,Foe.FALLEN],false],
	[Vector2(-289,-82),[Foe.FOUNDER,Foe.BURNER,Foe.BURNER],false],
	[Vector2(-166,-112),[Foe.BURNER,Foe.BURNER],false],
	[Vector2(57,-74),[Foe.TOLL,Foe.TOLL,Foe.TOLL],false],
	[Vector2(105.5,-114),[Foe.FALLEN,Foe.FALLEN,Foe.FALLEN,Foe.FALLEN],false],
	[Vector2(160,-85),[Foe.BURNER,Foe.BURNER,Foe.BURNER],false],
	[Vector2(240,-116),[Foe.WOLF,Foe.WOLF,Foe.WOLF],false],
	[Vector2(266,-74),[Foe.CHIEF,Foe.TOLL,Foe.TOLL],false],
	[Vector2(291,-113),[Foe.FALLEN,Foe.FALLEN,Foe.BURNER],false],
	[Vector2(-78,166),[Foe.SALT,Foe.SALT],false],
	[Vector2(-116,171),[Foe.TOLL,Foe.TOLL,Foe.TOLL],false],
	[Vector2(-196,154),[Foe.SALT,Foe.SALT,Foe.SALT],false],
	[Vector2(-232,167),[Foe.WEEPER,Foe.FALLEN,Foe.FALLEN,Foe.FALLEN],false],
	[Vector2(-289,152),[Foe.TURNED,Foe.SALT,Foe.SALT],false],
	[Vector2(63,142),[Foe.SALT,Foe.SALT],false],
	[Vector2(106,168),[Foe.ALPHA,Foe.WOLF,Foe.WOLF,Foe.WOLF],false],
	[Vector2(134,147),[Foe.FALLEN,Foe.FALLEN,Foe.FALLEN],false],
	[Vector2(243,170),[Foe.WOLF,Foe.WOLF,Foe.WOLF],false],
	[Vector2(292,149),[Foe.CHIEF,Foe.TOLL,Foe.TOLL],false],
	[Vector2(216,160),[Foe.SALT,Foe.SALT],false],
]
# Camps added later, with keys of their own (base): the first six belong to a
# champion with a name.
const LAIRS := [
	[Vector2(-138,-6),[Foe.ALPHA,Foe.WOLF,Foe.WOLF],false],
	[Vector2(312,78),[Foe.CHIEF,Foe.TOLL,Foe.TOLL],false],
	[Vector2(216,-132),[Foe.MOULD,Foe.WAX,Foe.WAX],false],
	[Vector2(-306,-108),[Foe.FOUNDER,Foe.BURNER,Foe.BURNER],false],
	[Vector2(-390,-12),[Foe.MOTHER,Foe.STRIGE,Foe.STRIGE],false],
	[Vector2(276,174),[Foe.FERRYMAN,Foe.DROWNED,Foe.DROWNED],false],
	[Vector2(-276,-6),[Foe.STRIGE,Foe.STRIGE],false],
	[Vector2(-324,36),[Foe.STRIGE,Foe.STRIGE,Foe.STRIGE],false],
	[Vector2(294,-18),[Foe.STRIGE,Foe.STRIGE],false],
	[Vector2(132,-102),[Foe.STRIGE,Foe.STRIGE],false],
	[Vector2(60,-132),[Foe.WAX,Foe.WAX,Foe.WAX],false],
	[Vector2(-54,-138),[Foe.WAX,Foe.WAX],false],
	[Vector2(-126,-132),[Foe.WAX,Foe.WAX,Foe.WAX],false],
	[Vector2(90,144),[Foe.WAX,Foe.WAX],false],
]
const Ranks = preload("res://ranks.gd")
# Name, gifts and where the diary says they are.
const NAMED := [
	["Morsonero",[Ranks.FURY,Ranks.BLOOD],"Pineta Vecchia"],
	["Il Decimatore",[Ranks.SHIELDED,Ranks.CALLER],"Colli dei Cipressi"],
	["Il Calco",[Ranks.ARMOUR],"Terre Spaccate"],
	["Madre Brace",[Ranks.FURY,Ranks.ARMOUR],"Dune di Cenere"],
	["Nonna Civetta",[Ranks.BLOOD,Ranks.CALLER],"Monte Corvo"],
	["Il Barcaiolo senza mare",[Ranks.SHIELDED,Ranks.BLOOD],"Calanchi"],
]
const PLAIN := 49
# One camp in so many is led by a champion without a name, from this level on.
const LUCK := .14
const TRIED := 3
# Whom a champion calls.
const KIN := {Foe.ALPHA:Foe.WOLF,Foe.CHIEF:Foe.TOLL,Foe.FERRYMAN:Foe.DROWNED,Foe.WEEPER:Foe.FALLEN,Foe.FOUNDER:Foe.BURNER,Foe.TURNED:Foe.SALT,Foe.MOTHER:Foe.STRIGE,Foe.MOULD:Foe.WAX}
const PACK := 0
const CHURCH := 6
const CHOIR := 8
const CHOIRS := [8,20,29,41]
const FORGE := 30
const WEDDING := 42
# Errands that ask for three things each, in the ash lands and in the salt
# lands: one bit for every thing done in "marks".
const THREES := [10,11,12,14,15,16]
const DEEDS := ["Leggi","Spegni","Raccogli","Alza","Libera","Raccogli"]
const MINERS := 23
const WAVES := FIRST+500
const UNREST := FIRST+600
const LOOKOUTS := ["Vedetta dei pini","Vedetta dei campi","Vedetta delle acque","Vedetta delle vigne","Vedetta alta","Vedetta dei mietitori","Vedetta del delta","Vedetta dei cipressi","Vetta del Corvo","Vedetta delle campane","Vedetta del forte","Vedetta della fenditura","Vedetta nera","Vedetta delle saline","Vedetta bianca","Vedetta dei calanchi","Vedetta della pioggia"]
const PEOPLE := ["Bastiano","Berta","Neri","Ottavia","Corrado","Livia","Fausto","Teodora","Agnese","Martino","Ersilia","Rocco","Zaira","Ubaldo","Gaspare","Mirta","Ulisse","Donata"]
const TRADES := ["CARBONAIO","MUGNAIA","PESCATORE","VIGNAIOLA","CACCIATORE","PASTORA","EREMITA","CUSTODE","GUIDA DEL MONTE","PELLEGRINO","SCALPELLINA","ACQUAIOLO","VETRAIA","CAMPANARO","SALINARO","CAROVANIERA","CERCATORE D’OSSA","VEDOVA"]
const HOMES := [Vector2(-43.6,10.4),Vector2(57.6,6.6),Vector2(-43.4,58.8),Vector2(50.4,84.4),Vector2(-196.4,-4.6),Vector2(203.4,-1.6),Vector2(-202.6,67.4),Vector2(203.4,68.4),Vector2(-347.6,-12),Vector2(-514.6,88.4),Vector2(-42.4,-108.8),Vector2(42.4,-114.8),Vector2(204.8,-97.8),Vector2(-217,-103),Vector2(-41,153.6),Vector2(43.4,171.4),Vector2(194.4,168.2),Vector2(-108.8,148)]
const TASKS := ["Il capobranco","La farina di Berta","La campana sommersa","Il canto tra i filari","Le tracce del cervo","Tre pecore","Tre lanterne","L’ordine dei nomi","Tre ometti di pietra","La lampada del santuario","Tre nomi da incidere","I tre focolai","Vetro nero","Il Fonditore","Tre chiuse","La carovana ferma","Le ossa della balena","La Voltata"]
const ICONS := ["paw","sack","bell","flower","compass-rose","candelabra","candle","grave-stone","axe","candle","grave-stone","torch","star-crescent","bell","waves","hand-coin","grave-stone","drama-masks"]
const TINTS := ["7a5a3a","b08a3a","3a7f86","7a3f5a","5a6a4a","a08a6a","4a7f9a","77707f","5a6c8a","b08a4a","8d8279","3a6f8a","5a4a9c","a0503a","6f7f95","b08a4a","8a8073","77707f"]
# What the hunter follows, one sign after the other.
const TRAIL := [Vector2(-223,-4),Vector2(-247,8.6),Vector2(-277,5.4),Vector2(-297,8.4)]
const SIGNS := ["Impronte larghe, profonde • Vanno verso ovest","Corteccia strappata all’altezza del petto • Il cervo ha girato a ponente","Un ciuffo di pelo bianco, freddo come neve • La quercia è vicina"]
const STRAYS := [Vector2(189,-13),Vector2(233,13.5),Vector2(285,-9)]
const HOMEWARD := [Vector2(200,-10.6),Vector2(202.6,-9),Vector2(201,-7.4)]
# Seconds for three lanterns, once the first burns.
const OIL := 80.
# Miller, his wife, the priest who buried them, the digger.
const ORDER := [2,0,3,1]
const SACKS := [Vector2(105.6,-13.2),Vector2(117.6,-16.4),Vector2(114.4,-20.2)]
const BELL := Vector2(-126.6,61.4)
const ASKS := [
	"«Senti? No, appunto. Quando il bosco tace, il branco gira.»\n\nBastiano conta i pali intorno alla carbonaia. Ne manca uno.\n\n«Li guida uno grosso, con gli occhi rossi. La tana è a ovest, dove il sentiero finisce nella roccia. Senza di lui gli altri tornano a essere soltanto lupi.»",
	"«Il mulino gira. A vuoto, ma gira. I Gabellieri mi hanno preso tre sacchi e li hanno chiamati decima.»\n\n«Hanno le tende nei campi a est, vicino al fuoco. I sacchi hanno il mio segno, una spiga. Riportameli. Se poi inciampano mentre scappano, io non ho visto niente.»",
	"«Mio padre suonava quella campana. L’acqua è salita di notte, e lui ha continuato a suonare. Per avvisarci.»\n\n«La chiesa è a ovest, oltre le barche. Resta fuori soltanto il campanile. Suona tre volte. Quelli là sotto si sveglieranno arrabbiati, ma è l’unico modo di dirgli che siamo salvi.»",
	"«Le mie vigne le lavorano ancora. Di notte, senza di me. Li ho sepolti io tra i filari, e lei li chiama.»\n\n«C’è una Prefica in fondo al sentiero. Finché canta, chi cade si rialza. Falla smettere. L’uva la vendemmio da sola, grazie.»",
	"«Bianco. Non grigio, non chiaro: bianco. Quarant’anni che caccio, e mi ha guardato come si guarda un ospite.»\n\nCorrado non ha più la balestra. L’ha appesa al muro, scarica.\n\n«Le tracce partono qui, sul sentiero a ovest. Seguile tu. Io voglio solo sapere dove va a dormire.»",
	"«Ne avevo trenta. I lupi, i Gabellieri, l’inverno. Me ne restano sette, e tre stanotte hanno saltato lo steccato.»\n\n«Una è verso il pozzo, una nei prati sotto il sentiero, una oltre la torre del dazio. Se le chiami tornano da sole. Conoscono la strada meglio di me.»",
	"«Tre lanterne. Le accendevamo quando un barcone risaliva il delta, e nessuno si perdeva.»\n\nFausto ti mostra le mani, tremano.\n\n«L’olio che resta dura poco. Accendile tutte prima che si spenga la prima, e chi è ancora là fuori saprà da che parte è la riva.»",
	"«Quattro lapidi stanno in disparte. Quell’inverno li ho sepolti nell’ordine sbagliato, e non mi perdonano.»\n\n«Il mugnaio se ne andò per primo. Sua moglie resistette una settimana. Il parroco li benedisse tutti e due, prima di ammalarsi. L’ultimo fu chi aveva scavato per gli altri.»\n\n«Tocca le pietre nell’ordine giusto. Se sbagli, si alzano a correggerti.»",
	"«Il Corvo ti lascia salire quando vuole. È scendere che ti fa pagare.»\n\nAgnese ha una corda in spalla e il naso rotto due volte.\n\n«Gli ometti segnano il sentiero, pietra su pietra. Il vento me ne ha buttati giù tre: uno sulla prima cengia, uno sopra la cascata, uno dove comincia la neve. Rimettili in piedi. E se senti rotolare, corri di lato.»",
	"«Tre santi e nessuna lampada. L’hanno presa i Gabellieri, su alla miniera. Dicono che anche la luce paga la decima.»\n\nMartino è salito a piedi nudi e adesso non sa come tornare indietro.\n\n«La porta il loro Ricevitore, alla cintura. Il sentiero gira verso ponente, più in basso.»",
	"«Queste non le ho ancora vendute. Mancano i nomi, e una lapide senza nome è un sasso in piedi.»\n\nErsilia soffia via la cenere dallo scalpello.\n\n«Tre me li hanno chiesti i parenti. Sono scritti su vecchi cippi, ma il vento li mangia: uno vicino all’ossario, uno alla fonderia, uno nel bosco arso. Leggili tu, prima che resti solo pietra.»",
	"«Porto acqua a chi viaggia. Prima erano tanti. Adesso porto acqua al fuoco.»\n\nRocco ti lascia un otre che gocciola.\n\n«Tre focolai non si spengono: ai carri bruciati, davanti alla chiesa, vicino alla fenditura. Versaci sopra questo. Attento, però. A volte sotto la brace c’è qualcuno, e non gli piace essere svegliato.»",
	"«Qui facevamo finestre. Poi è arrivato tanto calore che le finestre sono scese lungo i muri.»\n\nZaira ha le mani piene di piccoli tagli.\n\n«C’è un vetro nero, alla cava e vicino al colosso. Dentro si muove una luce. Portamene tre schegge. Voglio provare a rifarne una sola, di finestra. Basta per ricominciare.»",
	"«Le ho accordate io, una per una. Quarantadue campane. Lui le ha fuse tutte.»\n\nUbaldo batte un dito sulla pietra e ascolta.\n\n«Lo chiamano il Fonditore. Si è chiuso nel forte caduto, a ponente, con il crogiolo acceso. Dice che a Senzavolto non servono campane, perché non c’è più nessuno da chiamare. Fallo smettere.»",
	"«Il mare è andato via un martedì. Io il mercoledì sono venuto a lavorare lo stesso.»\n\nGaspare ha le mani bianche fino al gomito.\n\n«Tre chiuse sono rimaste abbassate, lungo il sentiero. Se le alzi, l’acqua saprà da dove entrare. Quando torna. Se torna. Il mio mestiere è farle trovare aperte.»",
	"«Eravamo in sei. Il vento si è alzato e qualcuno ha gridato da dietro. Tre si sono voltati.»\n\nMirta non guarda verso i carri.\n\n«Il sale non li ha uccisi, non ancora: se metti l’orecchio sul petto, si sente. Rompi la crosta e mandali da me. Sono sul sentiero dei calanchi, dove li ha lasciati la paura. E le altre statue, quelle non toccarle: aspettano che ti giri.»",
	"«Tutti cercano l’oro. Io cerco un orecchio.»\n\nUlisse ti mostra un disegno: una balena, con tre pezzi segnati in rosso.\n\n«I lupi se li sono portati in giro. Uno vicino alla testa, uno qui sul sentiero, uno verso la sorgente. Con quelli la completo. Voglio sapere che cosa stava ascoltando, quando si è fermata.»",
	"«Mio marito l’ho seppellito da solo, senza corpo. È là in fondo, con gli altri invitati.»\n\nDonata tiene un velo piegato in quattro.\n\n«Era il matrimonio di mia sorella. Lei ha sentito chiamare e si è voltata, e dietro di lei si sono voltati tutti. Adesso cammina, quando nessuno la guarda, e chiama a sua volta. Falla riposare. È sempre stata quella che non sapeva stare ferma.»"]
const HINTS := ["Il branco ti gira intorno e morde un lupo alla volta. Se il capobranco cade, gli altri fuggono.","I Gabellieri rubano corone e scappano. Chi raggiungi restituisce tutto.","A ogni rintocco si alzano due Annegati. I loro colpi ti trascinano verso l’acqua.","Finché la Prefica canta, i caduti si rialzano. Colpisci prima lei.","Ogni traccia dice dove cercare la prossima.","Avvicinati a una pecora e chiamala. Torna all’ovile da sola.","Dopo la prima lanterna hai ottanta secondi per le altre due. Il cavallo aiuta.","Il mugnaio, sua moglie, il parroco, chi scavava. Leggi i nomi sulle pietre.","Il sentiero gira intorno al monte. Se un masso rotola, spostati di lato.","La miniera è sulla parete di ponente. Il Ricevitore porta la lampada.","Cerca i tre cippi: vicino all’ossario, alla fonderia, nel bosco arso. Gli Ardenti scoppiano un attimo dopo essere caduti: allontanati.","Spegni i focolai ai carri, alla chiesa e alla fenditura. Due Ardenti si alzano dalla brace. Quando cadono scoppiano, e feriscono anche i loro.","Due schegge brillano alla cava nera, una accanto al colosso.","Il forte è in fondo alle dune, a ponente. A metà della vita chiama due Ardenti.","Le chiuse stanno accanto al sentiero, con la tavola abbassata.","Le statue si muovono quando non le guardi. Le tue due abilità principali spezzano la crosta. Uno dei tre compagni non è solo.","Le ossa brillano appena. I lupi le sorvegliano.","Si muove soltanto quando non la guardi. Le tue due abilità principali spezzano la crosta. A metà vita sveglia due invitati."]
const WAITS := ["«La tana è a ovest, dove il sentiero finisce nella roccia.»","«Tre sacchi, con una spiga sopra. Nel campo a est.»","«Il campanile, a ovest. Tre rintocchi.»","«In fondo al sentiero, tra i filari. La sentirai.»","«Verso ovest. Guarda per terra, poi guarda gli alberi.»","«Una al pozzo, una nei prati, una oltre la torre.»","«Una a sud, una in fondo alle secche, una vicino al guado grande.»","«Prima il mugnaio. Poi pensa a chi c’era ancora.»","«Prima cengia, cascata, neve. In quest’ordine, se vuoi tornare con le ginocchia.»","«Alla miniera, a ponente. Io resto con i santi.»","«Ossario, fonderia, bosco arso. Leggi piano, le lettere si offendono.»","«Ai carri, alla chiesa, alla fenditura. L’otre basta.»","«Due alla cava, una vicino al colosso. Brillano di viola.»","«Il forte, in fondo alle dune. Segui il fumo.»","«Tre chiuse, lungo il sentiero di ponente.»","«Sono tre, sul sentiero dei calanchi. Fai piano con la crosta.»","«Vicino alla testa, sul sentiero, verso la sorgente. Tre pezzi.»","«In fondo alle saline, sotto l’arco delle nozze.»"]
const THANKS := [
	"Bastiano ascolta il bosco. Da qualche parte, un gufo.\n\n«Ecco. Adesso fa rumore. Stanotte dormo.»",
	"Berta affonda una mano nella farina e la guarda scendere tra le dita.\n\n«È poca. Ma il primo pane lo faccio lo stesso, e lo brucio. Per i santi.»",
	"«L’ho sentita. Tre rintocchi. E poi un quarto, piano, che non hai suonato tu.»\n\nNeri si volta verso l’acqua, e ci resta un po’.",
	"«Silenzio. Non me lo ricordavo più, che rumore fa.»\n\nOttavia ti versa un bicchiere. «È dell’anno in cui erano vivi. Bevilo piano.»",
	"«Sotto la quercia. Tra le corna degli altri.»\n\nCorrado annuisce a lungo.\n\n«Allora non scappava. Andava a trovarli.» Stacca la balestra dal muro e la mette nel fuoco.",
	"Livia le conta due volte, poi una terza, per il gusto di farlo.\n\n«Sette. Quella nera ti ha morso? Fa così con chi le piace.»",
	"«Le hai viste? Tre luci in fila. Mio fratello diceva che da lontano sembrano una casa.»\n\nFausto guarda il delta finché non fa male agli occhi.",
	"«Adesso tacciono. Tito per ultimo, come voleva lui: diceva che un becchino deve chiudere la porta.»\n\nTeodora chiude il registro.",
	"«Li ho visti da qui, tutti e tre. Dritti.»\n\nAgnese ti dà una pacca che ti sposta di un passo.\n\n«Adesso sali fino in cima, una volta, senza motivo. È l’unico modo giusto.»",
	"Martino appende la lampada sotto il santo di mezzo. La fiamma si raddrizza, anche se tira vento.\n\n«Ecco. Adesso si vede dove mettere i piedi.»",
	"Ersilia ripete i nomi sottovoce, come si assaggia una minestra.\n\n«Anselma. Duccio che rideva. E i gemelli, su una pietra sola, che da soli non dormivano.» Poi alza lo scalpello e comincia.",
	"«Senti che silenzio, quando la brace smette.»\n\nRocco riempie di nuovo l’otre alla cisterna.\n\n«Dicono che l’acqua non serve più a nessuno, qui. Lo dicono sempre quelli che hanno già bevuto.»",
	"Zaira tiene una scheggia contro il cielo rosso. Dall’altra parte, per un momento, il cielo è blu.\n\n«Ecco. Questa va sopra il letto di mio figlio. Per quando torna.»",
	"Ubaldo ascolta a lungo, con la testa piegata.\n\n«Niente. Finalmente niente. Adesso posso cominciare a sentire la nota giusta.» Ti mette in mano il suo diapason, poi ci ripensa e se lo riprende.",
	"Gaspare ascolta il canale vuoto come si ascolta una porta.\n\n«Aperte. Tutte e tre. Adesso, se non arriva, non è più colpa mia.»",
	"Dietro Mirta, tre persone coperte di polvere bianca bevono in silenzio, passandosi la stessa tazza.\n\n«Uno mi ha chiesto che giorno è. Gli ho detto: domani.»",
	"Ulisse accosta l’osso all’orecchio e chiude gli occhi.\n\n«Ecco. Suona ancora, lontanissimo. Non si è persa. Era venuta a vedere chi suonava.»",
	"Donata spiega il velo e lo guarda controluce.\n\n«Si è fermata. Finalmente si è fermata.» Poi, senza voltarsi: «Tu vai avanti. Io resto un momento.»"]
const LATER := ["«I pini ricrescono. Anche gli uomini, se li lasci stare.»","«Se passi di sera, il forno è acceso.»","«Oggi l’acqua è bassa. Si vede il tetto.»","«Quest’anno l’uva è nera come si deve.»","«L’ho rivisto, all’alba. Da lontano. Va bene così.»","«Tieni, è formaggio. Non chiedere di quale pecora.»","«Stanotte è passata una barca. Vuota. Però è passata.»","«Il registro è in ordine. Per ora il tuo nome non c’è.»","«Oggi il Corvo ha il cappello. Neve entro sera.»","«Resto ancora un giorno. Lo dico da una settimana.»","«Il tuo nome l’ho già provato, a mente. Viene bene. Torna fra molti anni.»","«Bevi. È gratis finché dura.»","«La finestra è storta. La luce entra lo stesso.»","«Un la. L’ho trovato stamattina, in un secchio.»","«Stamattina la prima pala era umida. Sarà stata la nebbia.»","«Partiamo domani. Lo diciamo ogni sera, ma stavolta siamo in sei.»","«Ascoltava una campana. Ne sono quasi sicuro.»","«Il velo l’ho dato al vento. Lui almeno va avanti.»"]
const FIELDS := [Vector3(34,0,2),Vector3(70,0,-18),Vector3(130,0,14),Vector3(-34,0,6),Vector3(-52,0,74),Vector3(-112,0,46),Vector3(28,0,92),Vector3(122,0,74),Vector3(-120,0,-4),Vector3(226,0,-20),Vector3(284,0,16),Vector3(-186,0,12),Vector3(-222,0,86),Vector3(256,0,80),Vector3(172,0,84)]
var scene
var terra
# Champions with a name already beaten once, and the gifts drawn for the camps
# in sight.
var beaten := 0
var drawn := {}
# One bit for each tower and each chest.
var lit := 0
var opened := 0
# 0 unknown, 1 taken, 2 done and not yet told, 3 closed.
var tasks := [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
var carried := 0
# Sheep on their way home, signs read, lanterns burning, stones touched.
var herd := 0
var steps := 0
var burning := 0
var oil := 0.
var names := 0
# Heaps of stones put up again, and the rocks that roll.
var cairns := 0
var marks := 0
var slides := [0.,0.]
# Where somebody who burnt has fallen: seconds left, point, mark on the ground.
var bursts := []
var flash := 0.
var tracked := -1
var rings := 0
var rests := {}
var calls := []
var pack_wait := 0.
var haze := 0.
var clock := 0.
var sung := 0.
var flock := -1
var startled := -1.
var quiet := 0.
var actors: Array[Node3D] = []
var plates := []
var bags := []
var flocks := []

func store(data):
	for key in ["lit","opened","tasks","carried","tracked","herd","steps","cairns","marks","beaten"]:
		data.set_value("lande",key,get(key))

func restore(data):
	for spec in [["lit",(1<<17)-1],["opened",(1<<34)-1],["carried",7],["herd",7],["steps",3],["cairns",7],["marks",(1<<18)-1],["beaten",(1<<6)-1]]:
		var v = data.get_value("lande",spec[0],0)
		set(spec[0],clampi(v,0,spec[1]) if v is int else 0)
	var list = data.get_value("lande","tasks",[])
	tasks.fill(0)
	# Before the far lands there were four errands.
	if list is Array and list.size() in [4,8,10,14,18]:
		for i in list.size():
			tasks[i] = clampi(list[i],0,3) if list[i] is int else 0
	if tasks[1]!=1:
		carried = 0
	if tasks[4]!=1:
		steps = 0
	if tasks[5]<2:
		herd = herd if tasks[5] else 0
	else:
		herd = 7
	if tasks[8]!=1:
		cairns = 7 if tasks[8] else 0
	for i in THREES.size():
		if tasks[THREES[i]]!=1:
			marks = marks|7<<i*3 if tasks[THREES[i]] else marks&~(7<<i*3)
	burning = 0
	names = 0
	var t = data.get_value("lande","tracked",-1)
	tracked = t if t is int and t>=0 and t<PEOPLE.size() and tasks[t] in [1,2] else -1

static func outside(at: Vector3) -> bool:
	return Terra.within(at) and not Ridge.upon(at)

func calm(g) -> bool:
	return not g.party and not g.spirit and not g.descent.level and not g.archive.inside(g) and not g.cloister.inside(g) and not g.isle.within(g.hero.position) and not g.sea.within(g.hero.position) and not g.land.abroad(g.hero.position) and not g.raid.on()

# -------------------------------------------------------------- the place

func build(g):
	scene = g.land.open
	terra = g.land.terra
	# Ready before the first camp, not when it comes into sight.
	for id in ["husk","rune","grave","bell","name"]:
		preload("res://champion.gd").read(id)
		preload("res://champion.gd").surface(id)
	preload("res://beasts.gd").form("WolfBody")
	Foe.Strige.ready_shapes()
	for i in PEOPLE.size():
		var plan: Array = [["smith",Color(.62,.55,.5),Color(.5,.45,.42)],["mira",Color(1.2,1.12,1.),Color("8a7a6a")],["ferry",Color(.7,.9,.95),Color(1.5,1.5,1.5)],["mira",Color(.95,.55,.62),Color("2a2024")],["smith",Color(.5,.62,.5),Color(.8,.8,.82)],["mira",Color(.8,.95,.8),Color("b08a5a")],["ferry",Color(.75,.72,.95),Color(1.8,1.8,1.8)],["mira",Color(.55,.55,.7),Color("c8c4c0")],["smith",Color(.62,.72,.95),Color(.55,.42,.3)],["ferry",Color(.95,.85,.7),Color(1.1,1.,.9)],["mira",Color(.72,.7,.74),Color(1.5,1.5,1.55)],["smith",Color(.5,.66,.8),Color(.3,.26,.24)],["mira",Color(.6,.45,.75),Color("1c1618")],["ferry",Color(.7,.5,.42),Color(1.7,1.7,1.7)],["ferry",Color(1.05,1.05,1.05),Color(1.6,1.6,1.6)],["mira",Color(1.05,.8,.45),Color("3a2a24")],["smith",Color(.8,.7,.55),Color(1.4,1.4,1.4)],["mira",Color(.42,.42,.5),Color("6a6468")]][i]
		var actor: Node3D = g.land.figure(terra.on(HOMES[i].x,HOMES[i].y),"3a4450","79e8ff")
		actor.look = preload("res://champion.gd").attach(actor,plan[0],plan[1],"",plan[2])
		actor.rotation.y = [-.6,.3,-1.2,.2,-.8,.4,-1.,.3,-1.2,PI,-.5,.4,-.6,.8,-.6,.3,-.5,.6][i]
		actors.append(actor)
		var plate := Label3D.new()
		actor.add_child(plate)
		plate.position.y = 2.45
		plate.font_size = 36
		plate.outline_size = 9
		plate.pixel_size = .0009
		plate.fixed_size = true
		plate.modulate = Color("ffe2a8")
		plate.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		plates.append(plate)
	for p in SACKS:
		var bag := Node3D.new()
		g.land.add_child(bag)
		bag.position = terra.on(p.x,p.y)
		var joiner = Scene.Joiner.new()
		joiner.soft = true
		joiner.blob("sack",Vector3(0,.36,0),Vector3(.72,.82,.6))
		joiner.blob("sack",Vector3(0,.82,0),Vector3(.24,.24,.22))
		joiner.bar("dark",Vector3(0,.72,0),Vector3(0,.77,0),.13)
		joiner.finish(bag)
		bags.append(bag)
	for i in 7:
		var one: Node3D = scene.sheep()
		one.rotation.y = i*2.3
		one.scale = Vector3.ONE*(.92+.05*(i%4))
		flocks.append(one)
		if i>2:
			one.position = terra.on(Scene.FOLD.x-6.4+(i-3)*1.1,Scene.FOLD.y-4.6+(i%2)*1.7)

func refresh(g):
	if not scene:
		return
	for i in 3:
		scene.monte.cairns[i][0].visible = not cairns&(1<<i)
		scene.monte.cairns[i][1].visible = cairns&(1<<i)!=0
	for k in 2:
		for i in 3:
			scene.cenere.signs[k][i].visible = (tasks[11+k]==1 or k==0 and tasks[11]==0) and not marks&(1<<(3+k*3+i)) and not g.spirit
	for k in 3:
		for i in 3:
			# The boards of the sluices and those turned to salt are always there.
			scene.sale.signs[k][i].visible = (tasks[14+k]==1 or k<2 and tasks[14+k]==0) and not marks&(1<<(9+k*3+i)) and not g.spirit
	for i in PEOPLE.size():
		actors[i].visible = not g.spirit
		var news: String = ["!","","?",""][tasks[i]]
		plates[i].text = (news+"\n" if news else "")+PEOPLE[i]
		plates[i].visibility_range_end = 30. if news else 14.
		if i<scene.fires.size():
			scene.fires[i].visible = lit&(1<<i)!=0
	for i in 3:
		var p: Vector2 = HOMEWARD[i] if herd&(1<<i) else STRAYS[i]
		flocks[i].position = terra.on(p.x,p.y)
		flocks[i].visible = not g.spirit and (tasks[5]>0 or herd&(1<<i))
		scene.lamps[i].visible = burning&(1<<i) or tasks[6]>1
	for i in bags.size():
		bags[i].visible = tasks[1]==1 and not carried&(1<<i) and not g.spirit
	for i in scene.chests.size():
		scene.chests[i][1].rotation.x = -1.9 if opened&(1<<i) else 0.
	if g.spirit:
		scene.crows.hide()

func belt(at: Vector3) -> int:
	return 0 if at.z<Terra.Cenere.MIDDLE else (2 if at.z>Terra.Sale.MIDDLE else 1)

# Awake again beside the last fire one has lit, or in the village.
func refuge(at: Vector3) -> Vector3:
	# Hills stand between the ash lands, the green ones and the salt.
	var land_ := belt(at)
	var best := Vector3(0,0,[-48.5,10.,124.][land_])
	var least := best.distance_to(at)
	for i in Scene.BEACONS.size():
		var p: Vector3 = terra.on(Scene.BEACONS[i].x,Scene.BEACONS[i].y+3.4)
		if lit&(1<<i) and land_==belt(p) and p.distance_to(at)<least:
			best = p
			least = p.distance_to(at)
	return best

# ------------------------------------------------------------------ time

func tick(g,dt: float):
	if not scene:
		return
	clock += dt
	air(g,dt)
	scene.monte.breathe(g)
	scene.sails.rotation.z += dt*.34
	if scene.sale.wheel:
		scene.sale.wheel.rotation.z -= dt*(.5+gust*2.)
	for key in rests:
		rests[key] -= dt
	if not calm(g):
		hush()
		return
	attend(g,dt)
	crows(g,dt)
	smoulder(g,dt)
	blow(g,dt)
	if g.duel.trial or absf(g.hero.position.x)<=9. or g.hero.position.z>200. or g.hero.position.z< -160.:
		sweep(g,80.)
		return
	settle_camps(g)
	hunt(g,dt)
	rally(g)
	melt(g)
	choir(g,dt)
	drip(g,dt)
	tumble(g,dt)
	forge(g)
	wedding(g)
	for key in g.foes.keys():
		if key>=FIRST and key<=LAST and g.foes[key].gone:
			if g.foes[key].purse:
				g.say("Il Gabelliere è sparito • Le corone sono perse")
			var span: float = g.viva.pause(g,key)
			rests[key] = REST if span<0. else span
			g.land.road.remove(g,key)

# Out in the open the eye goes further.
func air(g,_dt: float):
	var at: Vector3 = g.hero.position
	var now := smoothstep(14.,40.,absf(at.x)) if outside(at) and calm(g) else 0.
	# The carpets of grass are drawn only where they can reach open ground.
	var eye: Vector3 = g.land.get_viewport().get_camera_3d().global_position if g.land.get_viewport().get_camera_3d() else at
	var close := eye.z>Terra.NORTH-10. and eye.z<Terra.LAST+24. and absf(eye.x)<Terra.WIDE+24. or Terra.Monte.within(eye)
	scene.grass[0].visible = close and absf(eye.x)>2.5
	scene.grass[1].visible = close
	# From the mountain one sees far.
	if now>0. and at.x<Terra.Monte.EDGE:
		now += smoothstep(12.,46.,at.y)
	# Other parts of the story set the mist again whenever they change: out
	# here it is put right every time.
	if now>0. or haze>0.:
		var sky: Environment = g.land.atmosphere
		sky.fog_density = lerpf(g.land.HAZE,THIN,now) if now<=1. else lerpf(THIN,HIGH,now-1.)
		sky.fog_density *= 1.+1.2*gust
		if now>1. or haze>1.:
			# Up there the mist has the colour of the sky it meets.
			sky.fog_light_color = g.land.mist.lerp(DUSK,clampf(now-1.,0.,1.))
		haze = now

func sweep(g,beyond:=0.):
	for key in g.foes.keys():
		if key>=FIRST and key<=LAST and g.foes[key].actor.position.distance_to(g.hero.position)>=beyond:
			g.land.road.remove(g,key)

func add(g,key: int,sort: int,at: Vector3):
	var spot: Vector3 = g.land.walkable(at,at)
	# The first chapters cross lands meant for later, see esordio.gd.
	var rank: int = Ranks.level(g,"valle" if g.onset.on(g) and not g.onset.back() else zone(at))
	var foe = Foe.new(g.land,key,sort,spot,key,Ranks.force(rank))
	g.foes[key] = foe
	Ranks.weigh_in(g,foe,rank)
	g.remaining[key] = foe.vital
	if sort in [Foe.SALT,Foe.TURNED]:
		g.sea.petrify(g,foe)
	return foe

# Which land a point belongs to, for the level of its enemies.
static func zone(at: Vector3) -> String:
	if at.z<Terra.Cenere.MIDDLE:
		return "cenere"
	if at.z>Terra.Sale.MIDDLE:
		return "sale"
	if at.x<Terra.Monte.EDGE:
		return "monte"
	return "alta" if absf(at.x)>170. else "valle"

static func base(c: int) -> int:
	return FIRST+c*10 if c<PLAIN else FIRST+820+(c-PLAIN)*10

static func camp_of(key: int) -> int:
	var n := (key-FIRST)/10
	return n if n<PLAIN else (n-82+PLAIN if n>=82 else -1)

# The first of a camp may be a champion. The lot is drawn once, until it falls.
func anoint(g,c: int,foe):
	# Who had a name and lost it to the hero does not come back under it.
	if c>=PLAIN and c<PLAIN+NAMED.size() and (g.party or not beaten&(1<<(c-PLAIN))):
		var one: Array = NAMED[c-PLAIN]
		# Who calls others is less hard to bring down alone.
		Ranks.crown(g,foe,one[1],one[0],1. if Ranks.CALLER in one[1] else 1.35)
		return
	if g.path.level()<TRIED or foe.family in [Foe.ALPHA,Foe.CHIEF,Foe.FERRYMAN,Foe.WEEPER,Foe.FOUNDER,Foe.TURNED,Foe.SALT]:
		return
	if not drawn.has(c):
		drawn[c] = randi()%Ranks.GIFTS.size() if randf()<LUCK else -1
	if drawn[c]>=0:
		Ranks.crown(g,foe,[drawn[c]])

# At half of its life a champion with that gift calls two of its own.
func rally(g):
	for key in g.foes.keys():
		var foe = g.foes[key]
		if key<FIRST or key>LAST or not foe.gifts or not Ranks.has(foe,Ranks.CALLER):
			continue
		if not foe.alert:
			foe.called = false
		elif not foe.called and g.remaining[key]<=foe.vital/2:
			foe.called = true
			g.say(foe.title+" chiama i suoi")
			divide(g,foe,KIN.get(foe.family,foe.family),.5)

# A copy of wax brought to half becomes two smaller ones, unless a burst of
# cracks or a blow while it stood still brought it there.
func melt(g):
	for key in g.foes.keys():
		if key<FIRST or key>LAST or g.foes[key].family!=Foe.WAX or g.foes[key].whole or g.remaining[key]>g.foes[key].vital/2:
			continue
		var foe = g.foes[key]
		foe.whole = true
		if foe.solid:
			g.say("La cera si crepa • Non si divide")
			continue
		g.say("La copia si divide • Falla scoppiare con le crepe, o colpiscila da ferma")
		Foley.at(g.land,foe.actor.position,"gush",-3.,.7)
		foe.actor.scale *= .82
		divide(g,foe,Foe.WAX,.42,1)

# New enemies beside another, with the free keys of its camp.
func divide(g,foe,sort: int,part: float,many:=2):
	var first: int = foe.key/10*10
	for i in range(5,10):
		if many<=0:
			return
		if g.foes.has(first+i):
			continue
		many -= 1
		var side := Vector3(sin(i*2.4),0,cos(i*2.4))*2.2
		var new = add(g,first+i,sort,foe.actor.position+side)
		new.vital = maxi(1,int(new.vital*part))
		g.remaining[first+i] = new.vital
		new.alert = true
		new.whole = true
		new.set_meta("raised",true)
		if part<1.:
			new.actor.scale *= .82
		g.impact.sparks(g.land,new.actor.position+Vector3.UP*.6,Color("e8cf94") if sort==Foe.WAX else Color("d8e8ff"))

func settle_camps(g):
	# One newcomer at a time, or the picture stops for a moment.
	var came := false
	g.viva.arrive(g)
	for c in CAMPS.size()+LAIRS.size():
		var plan: Array = CAMPS[c] if c<PLAIN else LAIRS[c-PLAIN]
		var gap: float = Vector2(g.hero.position.x,g.hero.position.z).distance_to(plan[0])
		var first := base(c)
		if gap>FORGET+20. or g.onset.hushed(g,plan[0]):
			# After a jump the camps left behind would stay for ever.
			for i in plan[1].size():
				if g.foes.has(first+i) and not g.foes[first+i].alert:
					g.land.road.remove(g,first+i)
			continue
		# Nobody comes back within sight, see living.gd and contrade.gd.
		# Whoever an errand asks for is there at once, as before.
		if g.vite.empty(g,c):
			continue
		var quiet_: bool = g.vite.slow(g,c)
		var reach: float = 9.5 if plan[2] else (g.viva.WAKE if quiet_ else NEAR)
		var close: float = g.viva.Living.SIGHT if quiet_ and g.viva.landing<=0. else 16.
		var rose := false
		for i in plan[1].size():
			var key: int = first+i
			if g.foes.has(key):
				if gap>(FORGET if not quiet_ else FORGET+18.) and not g.foes[key].alert:
					g.land.road.remove(g,key)
			elif not came and gap<reach and not g.vite.gone(g,c,i) and rests.get(key,0.)<=0. and (plan[2] or gap>close or not rests.has(key) and (not quiet_ or g.viva.landing>0.)):
				if plan[2] and rests.has(key) and gap<5.:
					continue
				rests.erase(key)
				came = true
				var turn: float = i*TAU/plan[1].size()+c
				var foe = add(g,key,plan[1][i],terra.on(plan[0].x+sin(turn)*2.8,plan[0].y+cos(turn)*2.8))
				if i==0:
					anoint(g,c,foe)
				if plan[2]:
					foe.alert = true
					rose = i==0
		if rose:
			Foley.play(g.land,"gush",-3.,.6)
			g.impact.sparks(g.land,terra.on(plan[0].x,plan[0].y)+Vector3.UP*.5,Color("6fd8c0"))

# One wolf at a time leaves the ring and bites, better from behind.
func hunt(g,dt: float):
	pack_wait -= dt
	var ring := []
	for key in g.foes:
		var foe = g.foes[key]
		if (key<FIRST or key>LAST) and (key<g.onset.FIRST or key>g.onset.LAST) or not (foe.wolf or foe.bird) or not foe.alert or foe.fled or foe.root>0. or foe.dart>0.:
			continue
		if foe.turn:
			return
		ring.append(foe)
	if ring.is_empty() or pack_wait>0.:
		return
	pack_wait = (1.6 if ring[0].bird else 1.15) if ring.size()>2 else (1.3 if ring[0].bird else .7)
	var best = ring[0]
	var least := INF
	for foe in ring:
		var score: float = g.facing.dot((foe.actor.position-g.hero.position).normalized())+randf()*.5
		if score<least:
			least = score
			best = foe
	best.turn = true
	best.wait = 0.

# While she sings, the fallen of her rows stand up again, once each.
func choir(g,dt: float):
	var weeper = null
	for c in CHOIRS:
		weeper = g.foes.get(FIRST+c*10,weeper)
	if not weeper:
		calls.clear()
		return
	sung -= dt
	if sung<=0. and weeper.alert:
		sung = 7.
		Foley.at(g.land,weeper.actor.position,"echo",-7.,1.7)
	for call_ in calls.duplicate():
		call_[0] -= dt
		if call_[0]<=0.:
			calls.erase(call_)
			var foe = add(g,call_[1],Foe.FALLEN,call_[2])
			foe.vital = int(foe.vital*.6)
			g.remaining[call_[1]] = foe.vital
			foe.rising = 1.
			foe.alert = true
			foe.set_meta("raised",true)
			g.impact.sparks(g.land,call_[2]+Vector3.UP*.4,Color("d8e8ff"))
			g.say("La Prefica canta • Un caduto si rialza")

# ------------------------------------------------------------- the fallen

func fell(g,key: int,foe) -> bool:
	if key<FIRST or key>LAST:
		return false
	var at: Vector3 = foe.actor.position
	var span: float = g.viva.pause(g,key)
	rests[key] = REST if span<0. else span
	if foe.purse:
		g.satchel.coins = mini(9999,g.satchel.coins+foe.purse)
		g.say("Ripreso il maltolto • +%d corone"%foe.purse)
		Foley.play(g.land,"coins",-5.)
	var chief: bool = foe.family in [Foe.ALPHA,Foe.CHIEF,Foe.FERRYMAN,Foe.WEEPER,Foe.FOUNDER,Foe.TURNED,Foe.MOTHER,Foe.MOULD]
	var camp := camp_of(key)
	if foe.gifts:
		return hail(g,foe,camp,at)
	if key==FIRST+MINERS*10:
		finish_task(g,9)
	if key==FIRST+FORGE*10:
		finish_task(g,13)
	if key==FIRST+WEDDING*10:
		finish_task(g,17)
	if foe.family==Foe.BURNER:
		ember(g,at)
	if chief:
		g.path.renown += 1
		g.say(foe.title+" cade   •   Fama +1")
		g.loot.spoils(g,g.loot.CHOSEN,at,12+randi()%6,g.loot.SOME,[],[0,1,2])
	elif not foe.has_meta("raised"):
		# They come in groups and come back: they carry little.
		g.loot.spoils(g,g.loot.COMMON,at,0 if foe.wolf or randf()<.5 else 1+randi()%3,g.loot.SCANT)
	match foe.family:
		Foe.ALPHA:
			Foley.at(g.land,at,"howl",0.,.8)
			for other in g.foes.values():
				if other is Foe and other.wolf:
					other.fled = true
					other.flight = 0.
			if key==FIRST:
				finish_task(g,0)
		Foe.WEEPER:
			calls.clear()
			if key==FIRST+CHOIR*10:
				finish_task(g,3)
		Foe.FALLEN:
			if key<WAVES and (key-FIRST)/10 in CHOIRS and g.foes.has(key/10*10) and not foe.has_meta("raised"):
				calls.append([5.,key,at])
	if key>=WAVES and key<UNREST and rings==3 and not g.foes.keys().any(func(k): return k>=WAVES and k<UNREST):
		finish_task(g,2)
	return true

# A champion falls. Those with a name are worth more the first time.
func hail(g,foe,camp: int,at: Vector3) -> bool:
	drawn.erase(camp)
	Foley.at(g.land,at,"bell",0.,.8)
	var n := camp-PLAIN
	var named := n>=0 and n<NAMED.size()
	var first := named and not beaten&(1<<n)
	if first:
		beaten |= 1<<n
	var fame := 3 if first else 1
	g.path.renown += fame
	g.say(foe.title+" cade   •   Fama +%d"%fame)
	g.loot.spoils(g,g.loot.CHOSEN,at,14+randi()%8+foe.rank*2,1. if first else g.loot.SOME)
	if foe.family==Foe.ALPHA:
		for other in g.foes.values():
			if other is Foe and other.wolf:
				other.fled = true
				other.flight = 0.
	if foe.family==Foe.BURNER:
		ember(g,at)
	g.save.call_deferred()
	return true

func finish_task(g,i: int):
	if tasks[i]!=1:
		return
	tasks[i] = 2
	Foley.play(g.land,"bell",-7.,1.1)
	g.say(TASKS[i]+" • Fatto. Torna da "+PEOPLE[i])
	refresh(g)
	g.save.call_deferred()

# Whoever burnt in life burns a moment more: then the fire leaves all at once.
const Omen = preload("res://omen.gd")
const FUSE := 1.15

func ember(g,at: Vector3):
	var mark: MeshInstance3D = Omen.field(g.land,terra.on(at.x,at.z),2.7,Omen.FIRE)
	mark.show()
	bursts.append([FUSE,at,mark])

func smoulder(g,dt: float):
	for one in bursts.duplicate():
		one[0] -= dt
		Omen.ripen(one[2],true,1.-one[0]/FUSE)
		if one[0]>0.:
			continue
		bursts.erase(one)
		Omen.strike(g.land,one[2])
		one[2].queue_free()
		Foley.at(g.land,one[1],"gush",0.,1.5)
		for k in 3:
			g.impact.sparks(g.land,one[1]+Vector3.UP*(.4+.6*k),Color("ff8a3a"))
		for key in g.foes:
			# It spares nobody, but the last blow is always the hero's.
			if key>=FIRST and key<=LAST and g.foes[key].actor.position.distance_to(one[1])<2.9:
				g.remaining[key] = maxi(1,g.remaining[key]-35)
		if g.hero.position.distance_to(one[1])<2.7 and g.guard<=0.:
			g.health = maxi(1,g.health-g.arts.ward(14))
			g.hero.recoil = .4
			g.ride.fall(g)
			g.heft.wound(g,one[1])
			g.skin.wound = 1.
			g.impact.play(g.land,1)
			g.say("L’Ardente scoppia • Allontanati appena cade")

# The caster of bells calls for help once, when half of him is gone.
func forge(g):
	var boss = g.foes.get(FIRST+FORGE*10)
	if not boss:
		return
	if not boss.alert:
		boss.called = false
	elif not boss.called and g.remaining[FIRST+FORGE*10]<=boss.vital/2:
		boss.called = true
		g.say("Il Fonditore • «Avanti. C’è ancora metallo per tutti.»")
		wake(g,boss.actor.position,FIRST+700)

# The bride does the same with two of her guests.
func wedding(g):
	var bride = g.foes.get(FIRST+WEDDING*10)
	if not bride:
		return
	if not bride.alert:
		bride.called = false
	elif not bride.called and g.remaining[FIRST+WEDDING*10]<=bride.vital/2:
		bride.called = true
		g.say("La Voltata • «Chi mi ha chiamata?»   Non dare le spalle al sale")
		wake(g,g.hero.position,FIRST+800,Foe.SALT,5.)

func wake(g,at: Vector3,key: int,sort:=Foe.BURNER,gap:=2.6):
	for i in 2:
		if g.foes.has(key+i):
			continue
		var foe = add(g,key+i,sort,terra.on(at.x+(i*2-1)*gap,at.z+1.4))
		foe.rising = 0. if sort==Foe.SALT else 1.
		foe.alert = true
		g.impact.sparks(g.land,foe.actor.position+Vector3.UP*.4,Color("ff8a3a") if sort==Foe.BURNER else Color("dfe8ee"))

# In the salt lands the wind comes back now and then. It is heard first; who
# stands behind a rock or a wall does not feel it.
const CALM := 36.
const GALE := 5.
var gust := 0.
var gale := CALM*.5
var told := false

func blow(g,dt: float):
	var here: Vector3 = g.hero.position
	var out: bool = Terra.Sale.within(here) and absf(here.x)>Terra.Sale.CLIFF
	if not out:
		gust = maxf(0.,gust-dt)
		gale = minf(gale,CALM*.5) if gale>0. else CALM*.5
		told = false
		if gust<=0.:
			hush()
		return
	gale -= dt
	if gale<2.4 and not told:
		told = true
		Foley.play(g.land,"gush",-4.,.45)
		g.say("Il vento di sale si alza • Riparati dietro una roccia")
	gust = move_toward(gust,1. if gale<0. else 0.,dt*.9)
	if gale<-GALE:
		gale = CALM
		told = false
	drive(g,gust)
	if gust<.5 or sheltered(here):
		return
	# It pushes east, slower than a walk, and never off the ground one can tread.
	g.hero.position = g.land.walkable(here,here+Vector3(1.5*gust*dt,0,.35*gust*dt))

func hush():
	gust = 0.
	for sheet in storm:
		sheet.hide()

func sheltered(at: Vector3) -> bool:
	for k in range(1,5):
		var p := at-Vector3(.97,0,.23)*k*.8
		if terra.blocked(p):
			return true
	return false

var storm := []
func drive(g,force: float):
	if storm.is_empty():
		for k in 3:
			var holder := Node3D.new()
			g.land.add_child(holder)
			g.salt.storm(g.land,holder,Vector3.ZERO,Vector3(46,7.+k*2.,.1),.5,.1)
			storm.append(holder)
	for k in 3:
		storm[k].visible = force>.02
		var phase := fmod(clock*.22+k/3.,1.)
		storm[k].position = g.hero.position+Vector3(-16.+32.*phase,1.6,0)
		storm[k].rotation.y = PI*.5+.23
		storm[k].get_child(0).material_override.set_shader_parameter("body",.62*force*sin(phase*PI))

# An Echo inside the ring of stones opens what they keep.
func listen(g):
	if scene and calm(g) and not opened&8 and not stones_awake and g.hero.position.distance_to(terra.on(Scene.CIRCLE.x,Scene.CIRCLE.y))<6.:
		stones_awake = true
		Foley.play(g.land,"bell",-2.,.5)
		for i in 7:
			var p: Vector2 = Scene.CIRCLE+Vector2(sin(i*TAU/7.),cos(i*TAU/7.))*5.4
			g.impact.sparks(g.land,terra.on(p.x,p.y)+Vector3.UP*2.4,Color("8f7bff"))
		g.say("Le pietre rispondono • Il forziere dietro di loro si apre")

var stones_awake := false

# --------------------------------------------------------------- talking

func at(g) -> int:
	for i in PEOPLE.size():
		if g.near(actors[i].position,2.8):
			return i
	return -1

func beacon(g) -> int:
	for i in Scene.BEACONS.size():
		if not lit&(1<<i) and g.near(terra.on(Scene.BEACONS[i].x,Scene.BEACONS[i].y),3.7):
			return i
	return -1

func chest(g) -> int:
	for i in scene.chests.size():
		if not opened&(1<<i) and g.near(scene.chests[i][2],2.2):
			return i
	return -1

func sack(g) -> int:
	if tasks[1]==1:
		for i in 3:
			if not carried&(1<<i) and g.near(bags[i].position,2.):
				return i
	return -1

func at_bell(g) -> bool:
	return tasks[2]==1 and rings<3 and g.near(terra.on(BELL.x,BELL.y),2.6)

# The next sign of the trail, a stray sheep, a cold lantern, a stone.
func errand(g) -> int:
	if tasks[4]==1 and g.near(terra.on(TRAIL[steps].x,TRAIL[steps].y),2.6):
		return 4
	if stray(g)>=0:
		return 5
	if lantern(g)>=0:
		return 6
	if heap(g)>=0:
		return 8
	for i in THREES.size():
		if thing(g,i)>=0:
			return THREES[i]
	return 7 if stone(g)>=0 else -1

func points() -> Array:
	return scene.cenere.POINTS+scene.sale.POINTS

# One of the three things of an errand of the ash lands or of the salt.
func thing(g,i: int) -> int:
	if tasks[THREES[i]]==1:
		for k in 3:
			var p: Vector2 = points()[i][k]
			if not marks&(1<<(i*3+k)) and g.near(terra.on(p.x,p.y),2.4):
				return k
	return -1

func heap(g) -> int:
	if tasks[8]==1:
		for i in 3:
			var p: Vector2 = scene.monte.CAIRNS[i]
			if not cairns&(1<<i) and g.near(terra.on(p.x,p.y),2.6):
				return i
	return -1

func stray(g) -> int:
	if tasks[5]==1:
		for i in 3:
			if not herd&(1<<i) and g.near(flocks[i].position,3.2):
				return i
	return -1

func lantern(g) -> int:
	if tasks[6]==1:
		for i in 3:
			if not burning&(1<<i) and g.near(terra.on(Scene.LANTERNS[i].x,Scene.LANTERNS[i].y),2.6):
				return i
	return -1

func stone(g) -> int:
	if tasks[7]==1:
		for i in 4:
			var p: Vector2 = Scene.tomb(i)
			if not ORDER.slice(0,names).has(i) and g.near(terra.on(p.x,p.y),1.9):
				return i
	return -1

func verb(g) -> String:
	if not scene or not outside(g.hero.position) or not calm(g):
		return ""
	if at(g)>=0:
		return "Parla"
	if sack(g)>=0:
		return "Prendi"
	if at_bell(g):
		return "Suona"
	if errand(g)>=0:
		var i := errand(g)
		return DEEDS[THREES.find(i)] if i in THREES else ["Osserva","Richiama","Accendi","Tocca","Rialza"][i-4]
	if chest(g)>=0:
		return "Apri"
	return "Accendi" if beacon(g)>=0 else ""

func interact(g,alt: bool) -> bool:
	if alt or verb(g)=="":
		return false
	if at(g)>=0:
		talk(g,at(g))
	elif sack(g)>=0:
		carried |= 1<<sack(g)
		Foley.play(g.land,"cloth",-3.,.7)
		if carried==7:
			finish_task(g,1)
		else:
			g.say("Un sacco con la spiga • %d di 3"%[0,1,1,2,1,2,2,3][carried])
	elif at_bell(g):
		toll(g)
	elif errand(g)>=0:
		advance(g,errand(g))
	elif chest(g)>=0:
		unlock(g,chest(g))
	else:
		kindle(g,beacon(g))
	return true

func advance(g,i: int):
	match i:
		4:
			if steps<3:
				steps += 1
				Foley.play(g.land,"page",-4.,.8)
				g.say("%s   •   %d di 4"%[SIGNS[steps-1],steps])
			else:
				g.impact.sparks(g.land,terra.on(TRAIL[3].x,TRAIL[3].y)+Vector3.UP*1.4,Color("d8f0ff"))
				Foley.play(g.land,"echo",-4.,.7)
				finish_task(g,4)
		5:
			var k := stray(g)
			herd |= 1<<k
			g.impact.sparks(g.land,flocks[k].position+Vector3.UP*.7,Color("e8e0d0"))
			Foley.play(g.land,"cloth",-3.,1.3)
			if herd==7:
				finish_task(g,5)
			else:
				g.say("La pecora trotta verso l’ovile • %d di 3"%bits(herd))
				refresh(g)
		6:
			var k := lantern(g)
			if not burning:
				oil = OIL
			burning |= 1<<k
			Foley.play(g.land,"gush",-4.,1.2)
			if burning==7:
				finish_task(g,6)
			else:
				g.say("Lanterna accesa • %d di 3   •   L’olio dura %d secondi"%[bits(burning),ceili(oil)])
				refresh(g)
		7:
			if g.foes.keys().any(func(k): return k>=UNREST and k<=LAST):
				g.say("Prima chi si è alzato • Poi le pietre")
				return
			var k := stone(g)
			var p: Vector2 = Scene.tomb(k)
			if ORDER[names]==k:
				names += 1
				Foley.play(g.land,"bell",-6.,.7+.12*names)
				g.impact.sparks(g.land,terra.on(p.x,p.y)+Vector3.UP*1.2,Color("cfd8ff"))
				if names==4:
					finish_task(g,7)
				else:
					g.say("La pietra tace • %d di 4"%names)
				return
			names = 0
			Foley.play(g.land,"bell",0.,.45)
			g.say("L’ordine è sbagliato • I nomi si alzano a correggerti")
			for q in 2:
				var foe = add(g,UNREST+q,Foe.FALLEN,terra.on(Scene.GRAVES.x+(q*2-1)*2.2,Scene.GRAVES.y-.6))
				foe.rising = 1.
				foe.alert = true
		8:
			cairns |= 1<<heap(g)
			Foley.play(g.land,"open",-3.,.7)
			if cairns==7:
				finish_task(g,8)
			else:
				g.say("L’ometto è di nuovo in piedi • %d di 3"%bits(cairns))
				refresh(g)
		_:
			note(g,THREES.find(i))

func note(g,i: int):
	var k := thing(g,i)
	marks |= 1<<(i*3+k)
	var n := bits(marks>>i*3&7)
	var p: Vector2 = points()[i][k]
	var at_: Vector3 = terra.on(p.x,p.y)
	Foley.play(g.land,["page","gush","cloth","open","sever","cloth"][i],-3.,[.8,.7,1.5,.6,1.5,.8][i])
	g.impact.sparks(g.land,at_+Vector3.UP*.8,[Color("cfd8ff"),Color("9fb4c0"),Color("8a70ff"),Color("9fb4c0"),Color("dfe8ee"),Color("ffe2a8")][i])
	if i==1:
		wake(g,at_,FIRST+720+k*10)
	elif i==4 and k==1:
		wake(g,at_,FIRST+810,Foe.SALT,4.)
	if n==3:
		finish_task(g,THREES[i])
		return
	g.say([["«Anselma, fornaia»","«Duccio, che rideva»","«Piero e Pia, insieme»"][k],"Il focolaio si spegne • Qualcuno si alza","Una scheggia di vetro nero, tiepida","La chiusa si alza • Sotto, polvere","Il sale si crepa • «Che giorno è?»","Un osso curvo, leggero come legno"][i]+"   •   %d di 3"%n)
	refresh(g)

# Twice on the way up the mountain a rock comes down the path. It is heard
# first; whoever steps aside only feels the wind.
const ROLLS := [[70,40],[226,200]]
var falling := -1
var course := 0.

func tumble(g,dt: float):
	var line: PackedVector3Array = Terra.Monte.line
	for i in 2:
		slides[i] = maxf(0.,slides[i]-dt)
	if falling<0:
		if not Terra.Monte.within(g.hero.position):
			return
		for i in 2:
			var middle: Vector3 = line[(ROLLS[i][0]+ROLLS[i][1])/2]
			if slides[i]<=0. and g.hero.position.distance_to(middle)<7.:
				falling = i
				course = float(ROLLS[i][0])+4.
				flash = 0.
				Foley.at(g.land,line[int(course)],"open",3.,.35)
				g.say("Un masso si stacca • Spostati di lato!")
		return
	var rock: MeshInstance3D = scene.monte.boulders[falling]
	flash += dt
	if flash<.7:
		return
	course -= dt*11./maxf(.5,line[int(course)].distance_to(line[int(course)-1]))
	if course<=ROLLS[falling][1]-6:
		rock.hide()
		slides[falling] = 75.
		falling = -1
		return
	var k := clampi(int(course),0,line.size()-2)
	rock.show()
	rock.position = line[k].lerp(line[k+1],course-k)+Vector3.UP*(.8+.35*absf(sin(course*.8)))
	rock.rotate((line[k+1]-line[k]).cross(Vector3.UP).normalized(),dt*7.)
	if int(course*2.)%7==0:
		g.impact.sparks(g.land,rock.position-Vector3.UP*.7,Color("8d8279"))
	if rock.position.distance_to(g.hero.position+Vector3.UP*.8)<1.75 and slides[falling]<=0.:
		slides[falling] = 75.
		if g.guard>0.:
			return
		# It hurts and throws from the saddle, but it never kills.
		g.health = maxi(1,g.health-g.arts.ward(16))
		g.hero.recoil = .4
		g.ride.fall(g)
		g.heft.wound(g,rock.position)
		g.skin.wound = 1.
		g.impact.play(g.land,1)
		g.say("Il masso ti travolge • Spostati di lato la prossima volta")

# The oil of the lanterns burns away.
func drip(g,dt: float):
	if not burning or tasks[6]!=1:
		return
	oil -= dt
	if oil<=0.:
		burning = 0
		Foley.play(g.land,"cloth",-2.,.6)
		g.say("L’olio è finito • Ricomincia dalla lanterna che preferisci")
		refresh(g)

func toll(g):
	if g.foes.keys().any(func(k): return k>=WAVES and k<UNREST):
		g.say("Prima gli Annegati • Poi un altro rintocco")
		return
	rings += 1
	Foley.play(g.land,"bell",2.,.55+.06*rings)
	g.say("Un rintocco • %d di 3   •   L’acqua si muove"%rings)
	for i in 2:
		var turn := rings*1.3+i*PI
		var foe = add(g,WAVES+rings*10+i,Foe.DROWNED,terra.on(BELL.x+4.6*sin(turn),BELL.y+4.6*cos(turn)))
		foe.alert = true
		g.impact.sparks(g.land,foe.actor.position+Vector3.UP*.4,Color("6fd8c0"))

func unlock(g,i: int):
	if i==3 and not stones_awake:
		g.say("Il coperchio non si muove • Usa Eco tra le pietre antiche")
		return
	opened |= 1<<i
	Foley.play(g.land,"open",-2.)
	var coins := 14+3*mini(i,20)
	g.satchel.coins = mini(9999,g.satchel.coins+coins)
	var more := ""
	# Few chests hold a thing to wear. Never more than rare.
	if i%2 and i<8 or i%4==3 or i==18:
		var id: int = g.loot.choose(g.loot.CHOSEN)
		more = "   •   %s"%g.loot.FINDS[id][0]
		g.loot.gain(g,id)
	elif g.satchel.tonics<9:
		g.satchel.tonics += 1
		more = "   •   Un tonico"
	g.say("Forziere • +%d corone%s"%[coins,more])
	refresh(g)

func kindle(g,i: int):
	lit |= 1<<i
	g.path.renown += 1
	var p: Vector3 = terra.on(Scene.BEACONS[i].x,Scene.BEACONS[i].y)
	g.atlas.reveal(p,VISION)
	if i==8:
		# From the top one sees the lands below as well.
		g.atlas.reveal(Vector3(Terra.Monte.EDGE+1.,0,38.),VISION)
	Foley.play(g.land,"gush",-3.,.6)
	Foley.play(g.land,"bell",-6.,.8)
	for k in 4:
		g.impact.sparks(g.land,p+Vector3.UP*(4.4+k*.5),Color("ffb45a"))
	var n := 0
	n = bits(lit)
	g.say("%s • Il fuoco si vede da lontano   •   Mappa rivelata   •   Fama +1"%LOOKOUTS[i] if n%4 else ("Quattro fuochi accesi • Fama +4" if n==4 else ("Otto fuochi, uno per ogni terra • Fama +4" if n==8 else ("Dodici fuochi accesi • Fama +4" if n==12 else "Sedici fuochi accesi • Fama +4"))))
	if n%4==0:
		g.path.renown += 3
	refresh(g)

func talk(g,i: int):
	var head: String = PEOPLE[i].to_upper()+"   •   "+TRADES[i]
	var leave := ["Riprendi il cammino",g.close]
	match tasks[i]:
		0:
			g.land.road.sheet(g,head,ASKS[i],[["Ci penso io",take.bind(g,i)],leave])
		1:
			g.land.road.sheet(g,head,WAITS[i],[["Vado",g.close],["Lascia l’incarico",drop.bind(g,i)]])
		2:
			tasks[i] = 3
			if tracked==i:
				tracked = -1
			g.path.renown += 2
			g.satchel.coins = mini(9999,g.satchel.coins+45)
			g.satchel.tonics = mini(9,g.satchel.tonics+1)
			g.health = 100
			Foley.play(g.land,"coins",-6.)
			g.land.road.sheet(g,head,THANKS[i]+"\n\nFama +2   •   45 corone   •   Un tonico",[leave])
		3:
			g.health = 100
			g.say(PEOPLE[i]+" • "+LATER[i])

func take(g,i: int):
	tasks[i] = 1
	if i==0:
		rests.erase(FIRST)
	elif i==3:
		rests.erase(FIRST+CHOIR*10)
	carried = 0 if i==1 else carried
	rings = 0 if i==2 else rings
	steps = 0 if i==4 else steps
	herd = 0 if i==5 else herd
	burning = 0 if i==6 else burning
	names = 0 if i==7 else names
	cairns = 0 if i==8 else cairns
	if i==9:
		rests.erase(FIRST+MINERS*10)
	elif i==13:
		rests.erase(FIRST+FORGE*10)
	elif i==17:
		rests.erase(FIRST+WEDDING*10)
	elif i in THREES:
		marks &= ~(7<<THREES.find(i)*3)
	follow(g,i)
	Foley.play(g.land,"page",-5.)
	g.say("Incarico • "+TASKS[i])
	finish(g)

func drop(g,i: int):
	tasks[i] = 0
	if tracked==i:
		tracked = -1
	finish(g)

func follow(g,i: int):
	if i>=0:
		g.quest.quiet(g)
		g.land.ridge.leaving = Ridge.upon(g.hero.position)
	tracked = i

func finish(g):
	g.close()
	g.refresh()
	g.save()
	g.view()

# --------------------------------------------------------------- guidance

func guiding(g) -> bool:
	return scene and tracked>=0 and calm(g) and tasks[tracked] in [1,2]

func target(g) -> Vector3:
	return aim(g,tracked)

func aim(g,i: int) -> Vector3:
	if tasks[i]==2:
		return actors[i].position
	if i==1:
		var best := INF
		var goal: Vector3 = bags[0].position
		for k in 3:
			var gap: float = g.hero.position.distance_to(bags[k].position)
			if not carried&(1<<k) and gap<best:
				best = gap
				goal = bags[k].position
		return goal
	if i==2:
		return terra.on(BELL.x,BELL.y)
	if i in THREES or i==17:
		var k := THREES.find(i)
		return closest(g,points()[k] if k>=0 else [CAMPS[WEDDING][0]],marks>>k*3&7 if k>=0 else 0)
	if i>3:
		var goals: Array = ([[TRAIL[mini(steps,3)]],STRAYS,Scene.LANTERNS,[Scene.GRAVES+Vector2(0,-1)],scene.monte.CAIRNS,[CAMPS[MINERS][0]],[],[],[],[CAMPS[FORGE][0]]])[i-4]
		var done: int = [0,herd,burning,0,cairns,0,0,0,0,0][i-4]
		return closest(g,goals,done)
	var key := FIRST+(0 if i==0 else CHOIR*10)
	if g.foes.has(key):
		return g.foes[key].actor.position
	var p: Vector2 = CAMPS[PACK if i==0 else CHOIR][0]
	return terra.on(p.x,p.y)

# The nearest of the points that are still to be done.
func closest(g,list: Array,done: int) -> Vector3:
	var best := INF
	var goal := Vector3.ZERO
	for k in list.size():
		var spot: Vector3 = terra.on(list[k].x,list[k].y)
		if not done&(1<<k) and spot.distance_to(g.hero.position)<best:
			best = spot.distance_to(g.hero.position)
			goal = spot
	return goal

func guide(g,q):
	var i := tracked
	var goal := target(g)
	var stop := " Per abbandonarlo, apri il Diario."
	if tasks[i]==2:
		return q.step(g,TASKS[i],goal,2.8,"Torna da "+PEOPLE[i],"F Parla a "+PEOPLE[i],[KEY_E],"Hai fatto quello che serviva. Torna a raccontarlo.")
	var help: String = HINTS[i]+stop
	var combat = preload("res://combat_guide.gd")
	if i==1:
		if combat.focus(g):
			return combat.describe(q,g,"La farina di Berta",goal,"Prendi i sacchi con la spiga",help)
		return q.step(g,TASKS[1]+" • "+tally(1),goal,2.,"Raggiungi i sacchi nel campo dei Gabellieri","F Prendi il sacco",[KEY_E],help)
	if i==2 and not combat.focus(g):
		return q.step(g,TASKS[2]+" • "+tally(2),goal,2.6,"Raggiungi il campanile a ovest" if rings<3 else "Affronta gli Annegati","F Suona la campana" if rings<3 else "Affronta gli Annegati",[KEY_E] if rings<3 else [],help)
	if i>3 and not combat.focus(g):
		var count: String = {9:"alla miniera",13:"al forte",17:"alle nozze"}.get(i,tally(i))
		if i==6 and burning:
			count += " • %d s"%ceili(oil)
		return q.step(g,TASKS[i]+" • "+count,goal,7. if i in [7,9,13,17] else (3.2 if i==5 else (2.4 if i in THREES else 2.6)),["Cerca la prossima traccia","Raggiungi la pecora","Raggiungi la lanterna","Raggiungi le quattro lapidi in disparte","Raggiungi l’ometto caduto","Raggiungi la miniera sulla parete di ponente","Raggiungi il cippo da leggere","Raggiungi il focolaio","Raggiungi la scheggia che brilla","Raggiungi il forte in fondo alle dune","Raggiungi la chiusa abbassata","Raggiungi il compagno di Mirta","Raggiungi l’osso che brilla","Raggiungi l’arco delle nozze, in fondo alle saline"][i-4],["F Osserva la traccia","F Richiama la pecora","F Accendi la lanterna","F Tocca le lapidi nell’ordine giusto" if stone(g)>=0 else "Avvicinati a una lapide • Toccale nell’ordine giusto","F Rialza l’ometto","Abbatti il Ricevitore","F Leggi il nome","F Spegni il focolaio","F Raccogli la scheggia","Abbatti il Fonditore","F Alza la chiusa","F Libera il compagno","F Raccogli l’osso","Spezza la crosta della Voltata"][i-4],[KEY_E] if errand(g)>=0 else [],help)
	if i>3:
		return combat.describe(q,g,TASKS[i],goal,"Prima difenditi",help)
	return combat.describe(q,g,TASKS[i],goal,["Segui il sentiero fino alla tana, a ovest","","Difenditi vicino al campanile","Cerca la Prefica in fondo ai filari"][i],help)

static func bits(n: int) -> int:
	var sum := 0
	while n:
		sum += n&1
		n >>= 1
	return sum

# How far an errand has gone, where there is something to count.
func tally(i: int) -> String:
	if tasks[i]!=1:
		return ""
	if i in THREES:
		return "%d/3"%bits(marks>>THREES.find(i)*3&7)
	return {1:"%d/3"%bits(carried),2:"%d/3"%rings,4:"%d/4"%steps,5:"%d/3"%bits(herd),6:"%d/3"%bits(burning),7:"%d/4"%names,8:"%d/3"%bits(cairns)}.get(i,"")

# The lands as a whole, for the places of the diary.
func entries(g) -> Array:
	var whole := bits(lit)==17 and bits(opened)==34 and tasks.all(func(t): return t==3)
	var list := [{"id":"Lande","icon":"forest","tint":"5a7a46","title":"Terre aperte","line":"Vedette %d/17 • Forzieri %d/34 • Incarichi %d/18"%[bits(lit),bits(opened),tasks.count(3)],"more":"A ovest la pineta e le paludi, a est i campi e le vigne. Più lontano la Selva Alta, la piana, il delta e i colli. A ponente il Monte Corvo, che si sale girandogli intorno. A nord dell’abbazia, ai lati della Strada delle lapidi, le dune di cenere e le terre spaccate. A sud, quando il vento del Passo cala, le saline e i calanchi. Dalle vedette accese si vede lontano: la mappa si apre tutto intorno.","on":whole,"pips":[0 if whole else bits(lit),0 if whole else 17]}]
	var hunted := range(NAMED.size()).map(func(i): return ("✓ " if beaten&(1<<i) else "")+NAMED[i][0]+", "+NAMED[i][2])
	list.append({"id":"Champions","icon":"crown","tint":"b8862f","title":"Campioni","line":"Con un nome: %d su %d"%[bits(beaten),NAMED.size()],"more":"; ".join(hunted)+". Altri campioni, senza nome, guidano ogni tanto un gruppo di nemici.","on":beaten==(1<<NAMED.size())-1,"badge":"","pips":[bits(beaten),NAMED.size()]})
	return list

# The errands in hand, for the list of the diary.
func errands(g) -> Array:
	var list := []
	for i in PEOPLE.size():
		if tasks[i] in [1,2]:
			var entry := {"id":"Lande%d"%i,"icon":ICONS[i],"tint":TINTS[i],"title":TASKS[i],"line":"Torna da "+PEOPLE[i] if tasks[i]==2 else HINTS[i].get_slice(". ",0).trim_suffix(".")+".","on":false,"badge":"!" if tasks[i]==2 else "","tally":tally(i)}
			if tasks[i]==1:
				entry.quit = drop.bind(g,i)
			list.append(entry)
	return list

# ------------------------------------------------------------------- life

func attend(g,dt: float):
	for actor in actors:
		var way: Vector3 = g.hero.position-actor.position
		var gap := way.length()
		actor.visible = gap<90.
		if gap>30.:
			continue
		if gap<6. and gap>.3:
			actor.rotation.y = lerp_angle(actor.rotation.y,atan2(-way.x,-way.z),1.-exp(-dt*2.4))
		actor.look.play("Talk" if gap<3.2 else "Wait",.45)
		actor.look.player.advance(dt)

func crows(g,dt: float):
	quiet -= dt
	var here: Vector3 = g.hero.position
	if startled>=0.:
		startled += dt
		scene.fly(startled)
		if startled>9.:
			startled = -1.
			scene.crows.hide()
			flock = -1
			quiet = 25.
		return
	if flock<0:
		if quiet>0. or not outside(here):
			return
		for i in FIELDS.size():
			var gap: float = FIELDS[i].distance_to(here.slide(Vector3.UP))
			if gap>22. and gap<60.:
				flock = i
				scene.settle_crows(terra.on(FIELDS[i].x,FIELDS[i].z))
				scene.fly(-1.)
				break
		return
	var gap: float = scene.crows.position.distance_to(here)
	if gap<11.:
		startled = 0.
		Foley.at(g.land,scene.crows.position,"cloth",0.,1.8)
	elif gap>75.:
		scene.crows.hide()
		flock = -1
