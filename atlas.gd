extends RefCounted

# Where the hero is, what they have already seen and what can be named on the
# map. The page that shows it is atlas_page.gd, the pictures come from
# art/atlas.py. The map tells the way; it never moves anybody.
const Isola = preload("res://isola_scena.gd")
const Mare = preload("res://mare_scena.gd")
const Secca = preload("res://secca_scena.gd")
const Stiva = preload("res://stiva_scena.gd")
const Torre = preload("res://torre.gd")
const Lapidi = preload("res://lapidi.gd")
const Valley = preload("res://valley.gd")
const Bag = preload("res://satchel.gd")
const Page = preload("res://atlas_page.gd")
const Herald = preload("res://herald.gd")
const Lande = preload("res://lande.gd")
const Ground = preload("res://lande_terra.gd")
const Reame = preload("res://reame_terra.gd")
const Ridge = preload("res://observatory.gd")
const TERRA := 0
const ISOLA := 1
const RIVA := 2
const SECCA := 3
const STIVA := 4
# West of the mainland, where the ground climbs.
const MONTE := 5
# Beyond the lake.
const ALBA := 6
# And the lands after it, in the order of reame_terra.gd.
const NEVI := 7
const PALUDE := 8
const LARGO := 9
const ARCIPELAGO := 10
# Round the tower of the king, above the clouds: small, like the island.
const CIELO := 11
# Each stretch of the world: its pictures from north to south, the northern
# edge, and how many rows of ten metres it takes.
const SPACES := [[["terra0","terra1","terra2","terra3"],-285.,48],[["isola"],-1309.375,12],[["riva"],-1759.375,12],[["secca"],-2059.375,12],[["stiva"],-2359.375,12],[["monte"],-48.,17],[["alba"],-2880.,36],[["nevi"],-3480.,36],[["palude"],-4080.,36],[["largo"],-5880.,36],[["arcipelago"],-6480.,36],[["cielo"],-559.375,12]]
const STRIP := 118.75
# Metres each side of the road, for the mainland and for the other lands.
const HALF := 340.
const SMALL := 90.
# The mountain: western edge, breadth, length.
const PEAK := Vector3(-610,280,170)
const CELL := 10.
const COLUMNS := 68
# A row is kept in two halves, west and east: a number of a saved file
# holds no more than 53 of them.
const PART := 34
# The columns that the smaller lands use begin here.
const ASIDE := 25
const ROWS := 305
# So many there were before the mountain.
const FORMER := 96
# And before the eastern shore.
const BEFORE := 113
# And before the two after it.
const SINCE := 149
# And before the open sea.
const PRIOR := 221
# And before the islands north of the lake.
const THEN := 257
# And before the terraces above the clouds.
const LATELY := 293
# The far lands: western edge, northern edge from the middle, breadth, length.
const DAWN := Vector3(-220,440,360)
const SIGHT := 26.
# The picture of the world, and where each stretch lies on it: a point of the
# picture, the ground that belongs there, dots a metre. The lands are to scale
# with each other. The same as BOARD in art/atlas.py.
const WORLD := Vector2(2560,1180)
const BOARD := [
	[Vector2(1290,656.25),Vector2(0,0),1.25],[Vector2(1890,600),Vector2(0,-1250),1.25],[Vector2(1130,1036),Vector2(0,-1700),1.25],
	[Vector2(740,1010),Vector2(0,-2000),1.25],[Vector2(390,900),Vector2(0,-2300),1.25],[Vector2(1290,656.25),Vector2(0,0),1.25],
	[Vector2(2270,560),Vector2(0,-2700),1.],[Vector2(640,370),Vector2(0,-3300),1.],[Vector2(1960,975),Vector2(0,-3900),1.],
	[Vector2(232,640),Vector2(0,-5700),1.],[Vector2(1960,196),Vector2(0,-6300),1.],[Vector2(1290,172),Vector2(0,-500),1.25],
]
# The zones the world is divided in: name, stretch, corners on the ground, symbol,
# where it lies. Neighbours share their corners. A zone counts as visited
# once one has really been in it, see visited().
const ZONES := [
	["La Cittadella",TERRA,[-100,-278,100,-278,100,-200,-100,-200],"castle","In fondo alla strada del nord"],
	["Strada delle lapidi",TERRA,[-100,-200,100,-200,100,-148,38,-148,38,-47,-38,-47,-38,-148,-100,-148],"grave-stone","Dall’abbazia alla Cittadella"],
	["Dune di Cenere",TERRA,[-332,-148,-100,-148,-38,-148,-38,-47,-332,-47],"torch","A ovest della Strada delle lapidi"],
	["Terre Spaccate",TERRA,[38,-148,100,-148,332,-148,332,-47,38,-47],"star-crescent","A est della Strada delle lapidi"],
	["Valle di Mira",TERRA,[-38,-47,58,-47,58,66,38,66,-38,66],"candelabra","Dove comincia il viaggio"],
	["Pineta Vecchia",TERRA,[-170,-47,-38,-47,-38,31,-170,31],"forest","A ovest del borgo di Mira"],
	["Selva Alta",TERRA,[-332,-47,-170,-47,-170,31,-332,31],"paw","Oltre la Pineta Vecchia"],
	["Campi di Mira",TERRA,[58,-47,170,-47,170,31,58,31],"tree","A est del borgo di Mira"],
	["Piana dei Mietitori",TERRA,[170,-47,332,-47,332,31,170,31],"drama-masks","Oltre i campi di Mira"],
	["Acquitrini",TERRA,[-170,31,-38,31,-38,122,-170,122],"waves","A ovest di Valbruma"],
	["Delta",TERRA,[-332,31,-170,31,-170,122,-332,122],"waves","Oltre gli Acquitrini"],
	["Vigne di Valbruma",TERRA,[58,31,170,31,170,122,38,122,38,66,58,66],"mortar-pestle","A est di Valbruma"],
	["Colli dei Cipressi",TERRA,[170,31,332,31,332,122,170,122],"grave-stone","Oltre le vigne di Valbruma"],
	["Valbruma",TERRA,[-38,66,38,66,38,122,-38,122],"water-well","A sud del guado"],
	["Passo del Sale",TERRA,[-38,122,38,122,38,195,-38,195],"door-open","Verso il mare senza acqua"],
	["Saline di Ponente",TERRA,[-332,122,-38,122,-38,193,-332,193],"hand-coin","A ovest del Passo del Sale"],
	["Calanchi",TERRA,[38,122,332,122,332,193,38,193],"star-crescent","A est del Passo del Sale"],
	["Monte Corvo",MONTE,[-608,-47,-332,-47,-332,121,-608,121],"snowflake","Sopra la Selva Alta"],
	["Isola dei Sei",ISOLA,[-62,-1302,62,-1302,82,-1250,62,-1198,-62,-1198,-82,-1250],"cross-celtic","In mezzo al lago d’oriente"],
	["Mare senza acqua",RIVA,[-66,-1757,66,-1757,84,-1700,66,-1643,-66,-1643,-84,-1700],"lighthouse-on","Oltre l’arco di sale"],
	["Secca",SECCA,[-60,-2057,60,-2057,84,-2000,60,-1943,-60,-1943,-84,-2000],"water","In fondo alla pista del mare"],
	["Nave di Saverna",STIVA,[-44,-2357,44,-2357,62,-2300,44,-2243,-44,-2243,-62,-2300],"compass-rose","Oltre Secca"],
	["Terre dell’Alba",ALBA,[-200,-2868,200,-2868,212,-2700,200,-2532,-200,-2532,-190,-2700],"candelabra","Sull’altra riva del lago"],
	["Nevi Mute",NEVI,[-200,-3470,200,-3470,212,-3300,200,-3132,-200,-3132,-212,-3300],"snowflake","A nord di Monte Corvo"],
	["Bassa dei Lumi",PALUDE,[-180,-4068,200,-4068,212,-3900,200,-3732,-180,-3732,-190,-3900],"mushroom","Dove il fiume lascia il lago"],
	["Il Largo",LARGO,[-200,-5868,200,-5868,212,-5700,200,-5532,-200,-5532,-212,-5700],"compass-rose","Oltre il mare senza acqua"],
	["Le Affiorate",ARCIPELAGO,[-200,-6468,200,-6468,212,-6300,200,-6132,-200,-6132,-212,-6300],"waves","A nord del lago"],
	["Soprabruma",CIELO,[-70,-556,68,-556,84,-500,64,-444,-60,-444,-84,-500],"bell","Sopra la torre del re"],
]
# So many cells of ten metres one has to have seen of a zone: more than
# those that a look over its border gives.
const ENOUGH := 14
# Names spoken when one walks in: name, stretch, northern and southern edge.
const AREAS := [
	["Prima campana",TERRA,-285.,-231.,"La Cittadella"],["Corte della Cittadella",TERRA,-231.,-200.,"La Cittadella"],
	["Senzavolto",TERRA,-200.,-151.,"Strada delle lapidi"],["Strada delle lapidi",TERRA,-151.,-47.,"Oltre l’abbazia"],
	["Abbazia",TERRA,-47.,-21.,"Valle di Mira"],["Borgo di Mira",TERRA,-21.,25.,"Valle di Mira"],["Guado",TERRA,25.,67.,"Valle di Mira"],
	["Valbruma",TERRA,67.,118.,"A sud del guado"],["Passo del Sale",TERRA,118.,195.,"Verso il mare"],
	["Isola dei Sei",ISOLA,-1310.,-1190.,"Lago d’oriente"],["Mare senza acqua",RIVA,-1760.,-1640.,"Oltre l’arco di sale"],
	["Secca",SECCA,-2060.,-1940.,"Mare senza acqua"],["Nave di Saverna",STIVA,-2360.,-2240.,"Mare senza acqua"],
]
const RIDGE := 13
const ARCHIVE := RIDGE+1
const CLOISTER := RIDGE+2
const LANDS := RIDGE+3
const EXTRA := [["Osservatorio di Alise",0,0.,0.,"Valle di Mira"],["Archivio delle campane",0,0.,0.,"Sotto l’abbazia"],["Chiostro sommerso",0,0.,0.,"Oltre il Velo"],
	["Pineta Vecchia",0,0.,0.,"A ovest del borgo di Mira"],["Campi di Mira",0,0.,0.,"A est del borgo di Mira"],["Acquitrini",0,0.,0.,"A ovest di Valbruma"],["Vigne di Valbruma",0,0.,0.,"A est di Valbruma"],
	["Selva Alta",0,0.,0.,"Oltre la Pineta Vecchia"],["Piana dei Mietitori",0,0.,0.,"Oltre i campi di Mira"],["Delta",0,0.,0.,"Oltre gli Acquitrini"],["Colli dei Cipressi",0,0.,0.,"Oltre le vigne di Valbruma"],
	["Monte Corvo",0,0.,0.,"Sopra la Selva Alta"],
	["Dune di Cenere",0,0.,0.,"A ovest della Strada delle lapidi"],["Terre Spaccate",0,0.,0.,"A est della Strada delle lapidi"],
	["Saline di Ponente",0,0.,0.,"A ovest del Passo del Sale"],["Calanchi",0,0.,0.,"A est del Passo del Sale"],
	["Terre dell’Alba",0,0.,0.,"Oltre il lago"],["Nevi Mute",0,0.,0.,"A nord di Monte Corvo"],["Bassa dei Lumi",0,0.,0.,"Dove il fiume lascia il lago"],["Il Largo",0,0.,0.,"Oltre il mare senza acqua"],["Le Affiorate",0,0.,0.,"A nord del lago"],["Soprabruma",0,0.,0.,"Sopra la torre del re"],
	["Guardaroba del Re",0,0.,0.,"A ovest di Senzavolto"],["Facciavista",0,0.,0.,"A est di Senzavolto"]]
# Name, stretch, point, symbol, colour, what one finds, weight when names collide.
const PLACES := [
	["Prima campana",TERRA,Vector3(0,0,-239),"bell","c79a3a","La torre in cima alla Cittadella.",7],
	["Corte",TERRA,Vector3(0,0,-214),"castle","8d6a5a","Il cortile della Cittadella.",5],
	["Senzavolto",TERRA,Vector3(0,0,-176),"drama-masks","8a6a9c","Il villaggio che ha perso i volti.",7],
	["Facciavista",TERRA,Vector3(68,0,-185),"drama-masks","9a7ab0","Le case hanno una faccia, e la gente impara a usare la propria.",7],
	["Guardaroba del Re",TERRA,Vector3(-72,0,-200.5),"domino-mask","6a5a8a","Le facce che nessuno ha ritirato, appese in ordine.",7],
	["Teatro delle Facce",TERRA,Vector3(63,0,-236),"star-crescent","a03a40","Beniamino insegna le smorfie, dalle basi.",5],
	["Vecchia cereria",TERRA,Vector3(-64,0,-238),"candle","c8a860","Dove si faceva la cera per le maschere.",4],
	["Rigattiere",TERRA,Vector3(-3.6,0,-165.4),"sack","b5803f","Compra e vende tra le case di Senzavolto.",3],
	["Albero delle campane",TERRA,Vector3(-8.2,0,-97),"tree","5f7a4a","Un albero morto pieno di campane.",4],
	["Abbazia",TERRA,Vector3(0,0,-35),"church","7a7fa8","La grande campana e la porta dell’Archivio.",7],
	["Borgo di Mira",TERRA,Vector3(1.7,0,7),"candelabra","c08a4a","Qui trovi Mira.",8],
	["Rugo",TERRA,Vector3(-3,0,19),"anvil","b5532f","Fabbro. Compra, vende e migliora l’equipaggiamento.",4],
	["Ada",TERRA,Vector3(3,0,21.5),"mortar-pestle","4d8f55","Speziale. Vende tonici e altri rimedi.",4],
	["Osservatorio",TERRA,Vector3(51,0,50),"star-crescent","4f86b4","L’astrolabio di Alise, in cima al crinale.",6],
	["Casa di Bastiano",TERRA,Vector3(-46,0,7),"axe","7a5a3a","Il carbonaio della Pineta Vecchia.",5],
	["Tana del branco",TERRA,Vector3(-104,0,-18),"paw","6a5a5a","Ossa davanti all’ingresso. I lupi cacciano insieme.",5],
	["Cappella dei pini",TERRA,Vector3(-62,0,-26),"church","6f7f95","Nessuno ci prega più. Qualcuno ci resta.",4],
	["Vedetta dei pini",TERRA,Vector3(-140,0,14),"torch","c07a2a","Da accesa, mostra tutta la pineta.",6],
	["Mulino di Berta",TERRA,Vector3(62,0,1),"candelabra","b08a3a","Gira anche quando non c’è niente da macinare.",6],
	["Campo dei Gabellieri",TERRA,Vector3(112,0,-14),"hand-coin","8c4a3a","Rubano corone e le chiamano decima.",5],
	["Pietre antiche",TERRA,Vector3(92,0,-31),"cross-celtic","8f7bff","Più vecchie dell’abbazia. Ascoltano.",4],
	["Vedetta dei campi",TERRA,Vector3(148,0,12),"torch","c07a2a","Da accesa, mostra tutti i campi.",6],
	["Palafitta di Neri",TERRA,Vector3(-46,0,57),"candelabra","3a7f86","Il pescatore degli Acquitrini.",5],
	["Barche perdute",TERRA,Vector3(-98,0,72),"waves","3f7f8a","Scendevano al lago. Non ci sono arrivate.",5],
	["Campanile sommerso",TERRA,Vector3(-130,0,60),"bell","5f74a8","Il resto della chiesa è sotto.",5],
	["Vedetta delle acque",TERRA,Vector3(-150,0,100),"torch","c07a2a","Da accesa, mostra tutta la palude.",6],
	["Cantina di Ottavia",TERRA,Vector3(50,0,88),"candelabra","7a3f5a","La vignaiola che vendemmia da sola.",5],
	["Vigna dei morti",TERRA,Vector3(102,0,94),"grave-stone","77707f","Di notte qualcuno lavora ancora i filari.",5],
	["Cascina bruciata",TERRA,Vector3(126,0,50),"torch","a0503a","Il tetto non c’è più, il focolare sì.",4],
	["Vedetta delle vigne",TERRA,Vector3(150,0,76),"torch","c07a2a","Da accesa, mostra tutte le vigne.",6],
	["Capanno di Corrado",TERRA,Vector3(-200,0,-9),"axe","5a6a4a","Un cacciatore che ha appeso la balestra.",5],
	["Rivastorta",TERRA,Vector3(33,0,13),"candelabra","c08a4a","Il rione sul fiume che nessuno aveva contato.",7],
	["Banco dei Pegni",TERRA,Vector3(-28,0,50),"scale-balance","8a7a3a","Presta corone, tiene ricordi.",6],
	["Goccialenta",TERRA,Vector3(-79,0,13),"forest","c08a3a","La resina qui conserva tutto, anche i minuti.",7],
	["Segheria degli Anni",TERRA,Vector3(-44,0,-17),"axe","8a5a34","Mobili a buon prezzo. Gli anni sono compresi.",6],
	["Tavolalunga",TERRA,Vector3(144,0,-17),"candelabra","c0983a","Un tavolo solo per tutto il paese.",7],
	["Forno di Crispino",TERRA,Vector3(72,0,-21),"mortar-pestle","b0703a","Pane leggero. Molto leggero.",6],
	["Ceppovivo",TERRA,Vector3(-184,0,-27),"tree","4a6a44","Un albero piantato per ogni nato.",7],
	["Carbonaia",TERRA,Vector3(-282,0,-27),"torch","8a4a2a","Tre cataste che bruciano piano.",6],
	["Nonaspiga",TERRA,Vector3(219,0,-23),"candelabra","b08a3a","Nove spighe a noi, la decima al dazio.",7],
	["Tornacqua",TERRA,Vector3(-277,0,98),"waves","3f7f8a","Il paese dove il fiume restituisce.",7],
	["Le Reti",TERRA,Vector3(-222,0,98),"hand-coin","8c4a3a","Il fiume passa di qui, se lo lasciano.",6],
	["Buonriposo",TERRA,Vector3(274,0,98),"church","77707f","Di giorno i vivi, di notte gli altri.",7],
	["Salotto dei Lutti",TERRA,Vector3(309,0,61),"coffin","5a4a6a","Un funerale che dura da quarant’anni.",6],
	["Tana vecchia",TERRA,Vector3(-252,0,-22),"paw","6a5a5a","Qui è nato il branco.",5],
	["Vecchia quercia",TERRA,Vector3(-300,0,4),"tree","5f7a4a","Più vecchia del nome della valle.",5],
	["Bivacco dei Gabellieri",TERRA,Vector3(-232,0,17),"hand-coin","8c4a3a","Tende nascoste tra i pini.",4],
	["Edicola dei boscaioli",TERRA,Vector3(-168,0,-22),"candle","a0705f","Una luce per chi non è tornato dal bosco.",4],
	["Vedetta alta",TERRA,Vector3(-312,0,-25),"torch","c07a2a","Da accesa, mostra la selva.",6],
	["Ovile di Livia",TERRA,Vector3(206,0,-6),"candelabra","a08a6a","La pastora della piana.",5],
	["Torre del dazio",TERRA,Vector3(262,0,-17),"castle","8c4a3a","I Gabellieri contano qui quello che prendono.",5],
	["Campo degli spaventapasseri",TERRA,Vector3(300,0,8),"drama-masks","b08a3a","Sono più di quelli che servono.",4],
	["Pozzo della piana",TERRA,Vector3(184,0,-23),"water-well","4f8aa0","Asciutto da anni. I lupi ci dormono.",4],
	["Vedetta dei mietitori",TERRA,Vector3(314,0,-25),"torch","c07a2a","Da accesa, mostra tutta la piana.",6],
	["Capanna di Fausto",TERRA,Vector3(-206,0,64),"candelabra","4a7f9a","L’eremita del delta.",5],
	["Relitti del delta",TERRA,Vector3(-250,0,76),"waves","3f7f8a","L’ultimo traghettatore non se n’è andato.",5],
	["Secche",TERRA,Vector3(-181,0,46),"waves","3f7f8a","Il fango qui respira.",3],
	["Vedetta del delta",TERRA,Vector3(-312,0,96),"torch","c07a2a","Da accesa, mostra tutto il delta.",6],
	["Casa di Teodora",TERRA,Vector3(206,0,72),"candelabra","77707f","La custode del camposanto.",5],
	["Camposanto",TERRA,Vector3(236,0,94),"grave-stone","77707f","Quattro lapidi stanno in disparte.",5],
	["Villa senza nome",TERRA,Vector3(284,0,58),"castle","8d6a5a","Qualcuno piange tra le colonne.",5],
	["Fornace",TERRA,Vector3(184,0,99),"torch","a0503a","Accesa, e non da chi la costruì.",4],
	["Vedetta dei cipressi",TERRA,Vector3(312,0,98),"torch","c07a2a","Da accesa, mostra tutti i colli.",6],
	["Ossario",TERRA,Vector3(-60,0,-72),"grave-stone","8a8073","Le ossa che non stavano nelle tombe.",5],
	["Bottega di Ersilia",TERRA,Vector3(-44,0,-112),"candelabra","8d8279","Scolpisce lapidi che nessuno le ha ancora chiesto.",5],
	["Fonderia delle campane",TERRA,Vector3(-112,0,-94),"bell","a0503a","Qui le campane di tre valli tornavano metallo.",6],
	["Vedetta delle campane",TERRA,Vector3(-146,0,-131),"torch","c07a2a","Da accesa, mostra le dune.",6],
	["Bosco arso",TERRA,Vector3(-186,0,-73),"tree","6a5a5a","Brucia ancora, da dentro. I lupi stanno al caldo.",5],
	["Fossa grande",TERRA,Vector3(-234,0,-116),"grave-stone","77707f","Qualcuno canta sull’orlo.",5],
	["Forte caduto",TERRA,Vector3(-290,0,-85),"castle","a0503a","Le mura sono crollate verso l’esterno.",6],
	["Vedetta del forte",TERRA,Vector3(-314,0,-134),"torch","c07a2a","Da accesa, mostra il fondo delle dune.",6],
	["Carri bruciati",TERRA,Vector3(56,0,-72),"hand-coin","8c4a3a","I Gabellieri frugano tra le ceneri.",5],
	["Cisterna di Rocco",TERRA,Vector3(44,0,-118),"water-well","3a6f8a","L’ultima acqua chiara della strada.",5],
	["Chiesa crollata",TERRA,Vector3(106,0,-120),"church","6f7f95","Il rosone guarda ancora il cielo.",5],
	["Fenditura",TERRA,Vector3(158,0,-77),"torch","c0502a","La terra si è aperta e non si è più chiusa.",5],
	["Vedetta della fenditura",TERRA,Vector3(148,0,-132),"torch","c07a2a","Da accesa, mostra le terre spaccate.",6],
	["Villaggio di vetro",TERRA,Vector3(212,0,-103),"candelabra","5a4a9c","Le finestre si sono sciolte lungo i muri.",6],
	["Cava nera",TERRA,Vector3(266,0,-71),"star-crescent","5a4a9c","Vetro nero, caldo al tatto.",5],
	["Colosso",TERRA,Vector3(298,0,-119),"drama-masks","77707f","Un re caduto. Il volto non c’è più.",5],
	["Vedetta nera",TERRA,Vector3(316,0,-68),"torch","c07a2a","Da accesa, mostra la cava e il colosso.",6],
	["Capanna di Gaspare",TERRA,Vector3(-44,0,150),"candelabra","8d8279","L’ultimo salinaro conta ancora i sacchi.",5],
	["Saline morte",TERRA,Vector3(-76,0,171),"hand-coin","8d8279","Tettoie senza muri e una bilancia troppo grande.",6],
	["Pompa del mare",TERRA,Vector3(-113,0,143),"waves","6f7f95","Gira ancora. L’acqua non c’è più.",5],
	["Monti bianchi",TERRA,Vector3(-119,0,176),"hand-coin","77707f","Sale già pesato, mai venduto.",4],
	["Vedetta delle saline",TERRA,Vector3(-152,0,180),"torch","c07a2a","Da accesa, mostra le saline.",6],
	["Barche in secca",TERRA,Vector3(-196,0,150),"waves","6a5a5a","Ormeggiate a un mare che se n’è andato.",5],
	["Borgo di sale",TERRA,Vector3(-232,0,170),"candelabra","6f7f95","Le case sono sepolte fino alle finestre.",6],
	["Nozze di sale",TERRA,Vector3(-289,0,149),"drama-masks","77707f","La sposa si è voltata per prima.",6],
	["Vedetta bianca",TERRA,Vector3(-315,0,180),"torch","c07a2a","Da accesa, mostra il fondo delle saline.",6],
	["Carovana ferma",TERRA,Vector3(62,0,137),"hand-coin","8c4a3a","I carri sono pieni. Nessuno li tocca.",5],
	["Campo di Mirta",TERRA,Vector3(46,0,170),"torch","b08a4a","Due tende e troppi posti vuoti.",5],
	["Balena",TERRA,Vector3(106,0,173),"waves","8a8073","Si entra dalla bocca e si esce dalla coda.",6],
	["Grotta dei cristalli",TERRA,Vector3(136,0,143),"star-crescent","3f7f8a","Una luce azzurra che non scalda.",5],
	["Vedetta dei calanchi",TERRA,Vector3(153,0,180),"torch","c07a2a","Da accesa, mostra i calanchi.",6],
	["Campo di Ulisse",TERRA,Vector3(196,0,171),"grave-stone","8a8073","Ossa in ordine di grandezza, tutte con un nome.",5],
	["Sorgente",TERRA,Vector3(247,0,176),"water-well","3a6f8a","Acqua dolce in mezzo al sale.",5],
	["Monastero della pioggia",TERRA,Vector3(292,0,147),"church","a0705a","Pregavano a turno, giorno e notte.",6],
	["Vedetta della pioggia",TERRA,Vector3(316,0,180),"torch","c07a2a","Da accesa, mostra il fondo dei calanchi.",6],
	["Rifugio di Agnese",MONTE,Vector3(-350,0,-17),"candelabra","5a6c8a","La guida del monte tiene acceso il fuoco.",6],
	["Cascata del Corvo",MONTE,Vector3(-370,0,22),"waves","3f7f8a","Il fiume della valle nasce qui.",5],
	["Prima cengia",MONTE,Vector3(-512,0,-32),"paw","6a5a5a","I lupi aspettano chi sale distratto.",4],
	["Miniera del dazio",MONTE,Vector3(-575,0,28),"hand-coin","8c4a3a","I Gabellieri scavano anche qui.",6],
	["Santuario dei tre santi",MONTE,Vector3(-519,0,91),"candle","a0705f","Tre nicchie nella roccia e una lampada che manca.",6],
	["Belvedere",MONTE,Vector3(-384,0,42),"star-crescent","4f86b4","Da qui si vede tutta la valle.",5],
	["Campo gelato",MONTE,Vector3(-452,0,-8),"grave-stone","77707f","Chi si è fermato per la notte è ancora qui.",5],
	["Nido del vecchio lupo",MONTE,Vector3(-527,0,42),"paw","6a5a5a","Il capo di un branco che non scende mai.",5],
	["Vetta del Corvo",MONTE,Vector3(-469,0,33),"torch","c07a2a","Il punto più alto. Da accesa, mostra tutto il monte.",7],
	["Valbruma",TERRA,Vector3(0,0,89),"candelabra","8f7a5a","Il villaggio della bruma.",7],
	["Pozzo dei nomi",TERRA,Vector3(0,0,111),"water-well","4f8aa0","Qui l’acqua ricorda i nomi.",5],
	["Pietra di Nera",TERRA,Vector3(-7,0,139),"candle","a0705f","Una voce chiusa nel sale.",2],
	["Pietra di Elio",TERRA,Vector3(7,0,159),"candle","a0705f","Una voce chiusa nel sale.",2],
	["Arco di sale",TERRA,Vector3(0,0,175),"door-open","c08a7a","La fine del passo, l’inizio del mare.",6],
	["Cerchio dei Sei",ISOLA,Isola.C+Isola.RING,"cross-celtic","8f7bff","Sei pietre, sei maestri.",7],
	["Capanna di Nives",ISOLA,Isola.C+Isola.HUT,"candelabra","c08a4a","La custode dell’isola.",5],
	["Settima tomba",ISOLA,Isola.C+Isola.GRAVE,"grave-stone","77707f","È rimasta aperta.",5],
	["Rimasciutta",ISOLA,Isola.C+Vector3(-50,0,-3),"water","5f9a9a","Un paese annegato che si sta asciugando.",7],
	["Scuola dell’Ottavo",ISOLA,Isola.C+Vector3(50,0,-9),"book-open-variant","c0a050","Tutti i mestieri in una mattina.",6],
	["Bonaccia",RIVA,Mare.C+Vector3(-48,0,6),"candelabra","8fa8b0","Case fatte di scafi, in attesa del vento.",7],
	["Cantiere delle Promesse",RIVA,Mare.C+Vector3(50,0,-16),"anvil","c0a050","Una nave che parte domani.",6],
	["Barche ferme",RIVA,Mare.C+Vector3(46,0,23),"waves","6a5a5a","Una ha un nome diverso ogni notte.",5],
	["Tullio",RIVA,Mare.C+Mare.TULLIO,"candelabra","c08a4a","Il guardiano del faro.",5],
	["Faro",RIVA,Mare.C+Mare.TOWER,"lighthouse-on","d0a24a","Un faro che non ha più nulla da avvisare.",7],
	["Via per Secca",RIVA,Mare.C+Mare.GATE,"door-open","9a8a78","La pista continua verso la città.",5],
	["Arco di sale",RIVA,Mare.C+Mare.ARCH,"door-open","c08a7a","La strada per tornare nella valle.",5],
	["Orsola",SECCA,Secca.C+Secca.ORSOLA,"human-male","c08a4a","Abitante di Secca.",4],
	["Agata",SECCA,Secca.C+Secca.AGATA,"human-male","c08a4a","Abitante di Secca.",4],
	["Nilde",SECCA,Secca.C+Secca.NILDE,"human-male","c08a4a","Abitante di Secca.",4],
	["Fosco",SECCA,Secca.C+Secca.FOSCO,"sack","b5803f","Vende ciò che il mare ha lasciato.",4],
	["Pozzo",SECCA,Secca.C+Secca.WELL,"water-well","4f8aa0","Il pozzo di Secca.",3],
	["Banchina",SECCA,Secca.C+Secca.QUAY,"door-open","9a8a78","Da qui si sale sulla nave di Saverna.",6],
	["Sottovento",SECCA,Secca.C+Vector3(48,0,11),"candelabra","7fa0a4","Case sulle palafitte. Non si sa mai.",7],
	["Mutua del Naufragio",SECCA,Secca.C+Vector3(-49,0,11),"script-text","8a3a34","Tiene in cassaforte quello che assicura.",6],
	["La gabbiera",SECCA,Secca.C+Vector3(51,0,-31),"timer-sand","9ac8c8","Sotto la nave di Saverna qualcuno conta.",5],
	["La pompa",SECCA,Secca.C+Vector3(-5,0,49),"water-well","c0a060","Il punto più basso di tutto il porto.",5],
	["Soprabruma",CIELO,Vector3(48,0,-502),"bell","9aa8c8","La coda di una fila, diventata paese.",8],
	["Anticamera",CIELO,Vector3(-54,0,-510),"script-text","a03a4a","Chiamano ancora i numeri per un’udienza che non ci sarà.",7],
	["Terrazza del re",CIELO,Vector3(0,0,-500),"crown","c79a3a","La prima campana, e le scale per tornare giù.",6],
	["Belvedere delle stelle",CIELO,Vector3(52,0,-544),"star-crescent","8a9ae0","Da qui Serafina le accende, una alla volta.",5],
	["Terrazza degli aquiloni",CIELO,Vector3(14,0,-454),"script-text","d07a4a","La posta per la valle parte da qui.",5],
	["Timone",STIVA,Stiva.C+Stiva.HEART,"compass-rose","4fa090","Il cuore della nave.",7],
	["Boccaporto",STIVA,Stiva.C+Stiva.ENTRY,"door-open","9a8a78","La via per tornare a Secca.",5],
	["Molo dell’Alba",ALBA,Vector3(-186,0,-2686),"waves","3f7f8a","La barca nera aspetta qui.",6],
	["Quasigiorno",ALBA,Vector3(-82,0,-2694),"candelabra","c08a4a","Manca un minuto alle sei, da cent’anni.",8],
	["Meridiana",ALBA,Vector3(10,0,-2812),"star-crescent","c79a3a","Tre specchi si passano la luce.",7],
	["Clessidra",ALBA,Vector3(28,0,-2582),"candle","d9a765","Alta come una casa, ferma a metà.",7],
	["Pendolo",ALBA,Vector3(130,0,-2792),"axe","8d8279","Una navata senza tetto e tre lame.",7],
	["Quadrante",ALBA,Vector3(150,0,-2678),"compass-rose","b07a3a","Un orologio grande come una piazza.",7],
	["Alveari",ALBA,Vector3(-112,0,-2792),"sack","b08a3a","Le api non dormono da un secolo.",5],
	["Ceppo del Capitano",ALBA,Vector3(-56,0,-2594),"axe","8c4a3a","Qui si aspettano le sei.",5],
	["Casa di Ines",ALBA,Vector3(58,0,-2616),"candelabra","4d8f55","La levatrice ha già le scarpe buone.",5],
	["Cascina",ALBA,Vector3(176,0,-2602),"candelabra","a08a6a","In fondo al sentiero, a levante.",5],
	["Scuderia di Ercole",ALBA,Vector3(-130,0,-2610),"paw","7a5a3a","Otto lanterne, un giro.",5],
	["Stagno",ALBA,Vector3(76,0,-2650),"waves","3f7f8a","L’acqua non si muove. Le api non la passano.",3],
	["Posto di guardia",ALBA,Vector3(-152,0,-2758),"castle","6f7f95","Il registro è ancora aperto.",4],
	["Mulino fermo",ALBA,Vector3(62,0,-2732),"candelabra","8d8279","Si è fermato con l’ora.",4],
	["Croce del sud",ALBA,Vector3(-4,0,-2620),"cross-celtic","77707f","Qualcuno ci ha inciso dei nomi.",4],
	["Vedetta delle betulle",ALBA,Vector3(-60,0,-2844),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Vedetta del primo sole",ALBA,Vector3(184,0,-2836),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Vedetta delle dune",ALBA,Vector3(102,0,-2556),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Vedetta del canneto",ALBA,Vector3(-176,0,-2804),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Posta della slitta",NEVI,Vector3(-176,0,-3188),"door-open","6f7f95","La slitta aspetta senza suonare il campanello.",6],
	["Sottovoce",NEVI,Vector3(-96,0,-3240),"candelabra","c08a4a","Un paese dove si parla scrivendo.",8],
	["Lago di Vetro",NEVI,Vector3(20,0,-3266),"snowflake","4f86b4","Regge chi cammina, non chi si ferma.",7],
	["Canne di Ghiaccio",NEVI,Vector3(104,0,-3384),"music-note","5a4a9c","Quattro canne e una frase da ripetere.",7],
	["Il Fischio",NEVI,Vector3(-62,0,-3436),"feather","6f7f95","In cima al canalone, sopra le ondate di neve.",7],
	["Coro di ghiaccio",NEVI,Vector3(156,0,-3274),"drama-masks","5a6c8a","Quaranta bocche aperte, nessun suono.",7],
	["Priorato sepolto",NEVI,Vector3(26,0,-3450),"church","6f7f95","Della chiesa è rimasto fuori il campanile.",5],
	["Bosco bianco",NEVI,Vector3(52,0,-3168),"forest","5f7a4a","Un fuoco per chi si perde.",5],
	["Bivacco della Contralto",NEVI,Vector3(148,0,-3182),"music-note","77707f","Qualcuno canta da solo.",4],
	["Ghiaione",NEVI,Vector3(-138,0,-3408),"paw","6a5a5a","Il Basso fa tremare i sassi.",4],
	["Cresta del Tenore",NEVI,Vector3(172,0,-3412),"music-note","77707f","L’ultima nota non finisce mai.",4],
	["Vedetta del ghiaione",NEVI,Vector3(-168,0,-3370),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Vedetta del bosco bianco",NEVI,Vector3(96,0,-3168),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Vedetta delle canne",NEVI,Vector3(66,0,-3438),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Vedetta del coro",NEVI,Vector3(184,0,-3208),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Pontile di Fondolume",PALUDE,Vector3(-160,0,-3788),"waves","3f7f8a","La barca nera aspetta qui.",6],
	["Fondolume",PALUDE,Vector3(-86,0,-3828),"candelabra","c08a4a","Un paese sulle palafitte che ha dimenticato qualcosa.",8],
	["Fuochi fatui",PALUDE,Vector3(-112,0,-3926),"flare","3f8f86","Tre luci. Una sola è vera.",7],
	["Via dei bracieri",PALUDE,Vector3(14,0,-3962),"torch","a0503a","Una fiamma da portare a mano.",7],
	["Grande braciere",PALUDE,Vector3(110,0,-3996),"torch","a0503a","L’ultimo, e il più grande.",5],
	["Cerchio dei funghi",PALUDE,Vector3(98,0,-3822),"mushroom","8a4f9c","Cinque funghi che si guardano a vicenda.",7],
	["Palco spento",PALUDE,Vector3(160,0,-3918),"drama-masks","5a4a9c","La nebbia siede al centro.",7],
	["Barca rovesciata",PALUDE,Vector3(-150,0,-3834),"waves","6a5a5a","Non ha trovato il pontile.",5],
	["Falò di Zelinda",PALUDE,Vector3(-34,0,-3920),"heart","b0506a","Si vede dal fiume, se qualcuno lo accende.",5],
	["L’Ultimo Remo",PALUDE,Vector3(150,0,-4016),"skull","77707f","Rema anche senza barca.",4],
	["La Sposa dell’acqua",PALUDE,Vector3(158,0,-3774),"ring","77707f","Aspetta con il velo bagnato.",4],
	["Il Doganiere affogato",PALUDE,Vector3(-34,0,-4036),"hand-coin","77707f","Vuole ancora essere pagato.",4],
	["Vedetta del fiume",PALUDE,Vector3(-150,0,-3886),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Vedetta dei cappelli",PALUDE,Vector3(64,0,-3758),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Vedetta dei giunchi",PALUDE,Vector3(-60,0,-4028),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Vedetta del vuoto",PALUDE,Vector3(180,0,-3844),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	# Living Valbruma, see valbruma_viva.gd.
	["Al Quarto Rintocco",TERRA,Vector3(25,0,100),"candelabra","b5803f","La locanda. Si dorme fino al mattino.",6],
	["Mercato di Valbruma",TERRA,Vector3(18.4,0,94.2),"sack","c0a050","Sabina compra erbe e vende tonici.",4],
	["Bosco dei nati",TERRA,Vector3(-40,0,101),"tree","5a7a46","Un albero per ogni bambino del villaggio.",9],
	["Campana capovolta",TERRA,Vector3(-94,0,104),"bell","4f86b4","Una cappella senza tetto, e una voce.",8],
	["Radura rossa",TERRA,Vector3(-127,0,106),"skull","a03038","Chi ci va, lo fa apposta.",9],
	["Dogana sulla collina",TERRA,Vector3(133,0,97),"castle","8a3a3e","Lo steccato dei Gabellieri.",13],
	# Strongholds of the other living lands, see contrada.gd.
	["Voliera",MONTE,Vector3(-428,0,81),"castle","8a3a3e","Gabbie piene di corvi, e uomini con le reti.",6],
	["Cava delle Voci",NEVI,Vector3(108,0,-3216),"castle","8a3a3e","Qui si tagliano le parole gelate, per venderle.",6],
	["Distilleria",PALUDE,Vector3(64,0,-3926),"castle","8a3a3e","Bolle la nebbia e la mette in bottiglia.",6],
	["Banco dei Minuti",ALBA,Vector3(-46,0,-2792),"castle","8a3a3e","Si prestano minuti. Si rivogliono con gli interessi.",6],
	["Boa Secca",LARGO,Vector3(-168,0,-5580),"waves","3f7f8a","La vela sulle ruote aspetta qui.",6],
	["Chiglia",LARGO,Vector3(-92,0,-5634),"candelabra","c08a4a","Un paese dentro gli scafi rovesciati.",8],
	["Le Navi Ferme",LARGO,Vector3(24,0,-5600),"waves","6a5a5a","Non sono mai andate a fondo. È il fondo che è venuto su.",7],
	["La Balena",LARGO,Vector3(104,0,-5644),"skull","8a8578","Ci si passa in mezzo.",6],
	["Bosco di corallo",LARGO,Vector3(-116,0,-5756),"tree","a4564e","Fiorisce una volta ogni mai.",7],
	["La Fossa",LARGO,Vector3(70,0,-5826),"star-crescent","4f86b4","L’ultima acqua è là in fondo.",7],
	["Asta del Mare",LARGO,Vector3(84,0,-5734),"castle","8a3a3e","Chi è diventato sale, qui ha un prezzo.",6],
	["Il Pilota Cieco",LARGO,Vector3(54,0,-5564),"skull","77707f","Crede di essere ancora in mare.",4],
	["Il Palombaro Vuoto",LARGO,Vector3(168,0,-5816),"skull","77707f","Dentro lo scafandro non c’è nessuno.",4],
	["La Regina dei Granchi",LARGO,Vector3(-92,0,-5804),"skull","77707f","Era la gatta di bordo.",4],
	["Ultimo faro",LARGO,Vector3(150,0,-5621),"lighthouse-on","b0506a","Una lente portata giù a spalle.",5],
	["Vedetta del banco alto",LARGO,Vector3(-176,0,-5720),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Vedetta delle navi",LARGO,Vector3(54,0,-5554),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Vedetta di levante",LARGO,Vector3(178,0,-5740),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Vedetta dell’orlo",LARGO,Vector3(-50,0,-5804),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Molo di Riparo",ARCIPELAGO,Vector3(-176,0,-6190),"waves","3f7f8a","La barca nera aspetta qui.",6],
	["Riparo",ARCIPELAGO,Vector3(-84,0,-6240),"candelabra","c08a4a","Case tonde intorno a un palo che misura la marea.",8],
	["Pini Grandi",ARCIPELAGO,Vector3(28,0,-6284),"tree","4a7a4a","L’isola più grande. Il vento è già passato di qui.",7],
	["Faro Vero",ARCIPELAGO,Vector3(154,0,-6204),"lighthouse-on","b08a40","Bianco, alto, spento da anni.",7],
	["Faro Falso",ARCIPELAGO,Vector3(112,0,-6358),"castle","8a3a3e","Una luce dove non c’è nessun porto.",6],
	["La Schiena",ARCIPELAGO,Vector3(-122,0,-6366),"mushroom","5f7a5a","Un’isola tonda, a scaglie. È tiepida.",7],
	["Le Facce",ARCIPELAGO,Vector3(-18,0,-6412),"drama-masks","7a7f86","Undici, di pietra. Guardano l’acqua.",7],
	["Regno dello Scoglio",ARCIPELAGO,Vector3(-52,0,-6178),"crown","8a5fa0","Confini: tutti visibili dal trono.",5],
	["Il Capitano Senza Scusa",ARCIPELAGO,Vector3(20,0,-6164),"skull","77707f","Spiega ancora la rotta.",4],
	["La Sposa dell’Alta Marea",ARCIPELAGO,Vector3(172,0,-6438),"skull","77707f","Il velo è acqua.",4],
	["L’Ultimo Baleniere",ARCIPELAGO,Vector3(-144,0,-6444),"skull","77707f","Cerca la sua balena.",4],
	["Vedetta delle facce",ARCIPELAGO,Vector3(-4,0,-6428),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Vedetta del velo",ARCIPELAGO,Vector3(176,0,-6422),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Vedetta del capitano",ARCIPELAGO,Vector3(2,0,-6160),"torch","c07a2a","Da accesa, mostra la terra intorno.",6],
	["Vedetta delle isole",ARCIPELAGO,Vector3(194,0,-6282),"torch","c07a2a","Da accesa, mostra la terra intorno.",6]
]
# Where carts and boats stop. ride.gd owns the list once it is there.
const STOPS := [["Molo",Vector3(9.4,0,23.6),"barca"]]
var seen := PackedInt64Array()
# Areas already announced for the first time, one bit each.
var found := 0
var marked := false
var mark := Vector3.ZERO
# How far the small map looks, see compass.gd.
var reach := 1
var clock := 0.
var area := -1
var waiting := -1
var patience := 0.
var called := {}
var herald: Control

func _init():
	seen.resize(ROWS*2)

# ------------------------------------------------------------------ where

static func space_at(at: Vector3) -> int:
	if Torre.within(at):
		return CIELO
	if Ground.Monte.within(at):
		return MONTE
	if at.z< -2500.:
		return ALBA+maxi(Reame.which(at),0) if Reame.which(at)>=0 else ALBA+clampi(int((-2400.-at.z)/600.),0,2)
	if Mare.C.z+80.>at.z:
		for i in [RIVA,SECCA,STIVA]:
			if absf(at.z-[Mare.C.z,Secca.C.z,Stiva.C.z][i-RIVA])<80.:
				return i
	if absf(at.z-Isola.C.z)<70.:
		return ISOLA
	return TERRA

# The point to draw for the hero. Rooms below ground show their door.
static func spot(g) -> Vector3:
	if g.descent.level:
		return g.descent.origin
	if g.raid.on():
		return g.raid.door(g)
	return surface(g,g.hero.position)

static func surface(g,at: Vector3) -> Vector3:
	if g.archive.inside(g) or g.cloister.inside(g):
		return Valley.ABBEY
	if g.deep.within(at):
		return g.land.terra.on(g.deep.DOOR.x,g.deep.DOOR.y)
	if Torre.within(at) and not g.vite.called("cielo").open(g):
		return Vector3(0,0,-239)
	if space_at(at)==TERRA and at.z<-285.:
		return Valley.ABBEY
	return at

static func broad(space: int) -> bool:
	return space>=ALBA and space<CIELO

static func base(space: int) -> int:
	if space==CIELO:
		return LATELY
	return 0 if space==TERRA else 48+12*(space-1) if space<MONTE else (FORMER if space==MONTE else BEFORE+36*(space-ALBA))

# Where the first column begins.
static func west(space: int) -> float:
	return PEAK.x if space==MONTE else -HALF

static func bounds(space: int) -> Rect2:
	if broad(space):
		return Rect2(DAWN.x,SPACES[space][1],DAWN.y,DAWN.z)
	if space==MONTE:
		return Rect2(PEAK.x,SPACES[space][1],PEAK.y,PEAK.z)
	var half := HALF if space==TERRA else SMALL
	return Rect2(-half,SPACES[space][1],half*2.,STRIP*SPACES[space][0].size())

static func corners(zone: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	var c: Array = ZONES[zone][2]
	for i in range(0,c.size(),2):
		out.append(Vector2(c[i],c[i+1]))
	return out

static func frame(zone: int) -> Rect2:
	var c := corners(zone)
	var box := Rect2(c[0],Vector2.ZERO)
	for p in c:
		box = box.expand(p)
	return box

# The zone of a point on the ground; on the rocks between them the nearest.
static func zone_at(space: int,p: Vector2) -> int:
	var best := -1
	var gap := INF
	for i in ZONES.size():
		if ZONES[i][1]!=space:
			continue
		if Geometry2D.is_point_in_polygon(p,corners(i)):
			return i
		var box := frame(i)
		var far := p.distance_to(p.clamp(box.position,box.end))
		if far<gap:
			gap = far
			best = i
	return best

static func zone_of(at: Vector3) -> int:
	return zone_at(space_at(at),Vector2(at.x,at.z))

# The border as it is drawn: no ruler ever made it. A point moves by where it
# lies, so two neighbours keep the same line.
static func border(zone: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	var c := corners(zone)
	for i in c.size():
		var a := c[i]
		var b := c[(i+1)%c.size()]
		var many := maxi(1,roundi(a.distance_to(b)/4.5))
		for k in many:
			var p := a.lerp(b,float(k)/many)
			out.append(p+Vector2(sin(p.y*.053+p.x*.021)+.7*sin(p.y*.127+1.)+.4*sin(p.y*.29),sin(p.x*.049+p.y*.023)+.7*sin(p.x*.117+2.)+.4*sin(p.x*.27))*1.9)
	return out

func area_of(g) -> int:
	if g.archive.inside(g):
		return ARCHIVE
	if g.cloister.inside(g):
		return CLOISTER
	var at := spot(g)
	var space := space_at(at)
	if space==MONTE:
		return LANDS+8
	if space>=ALBA:
		return LANDS+13+space-ALBA
	if space==TERRA and Ridge.upon(at):
		return RIDGE
	if space==TERRA and absf(at.x)>15. and at.z< -155.5 and at.z> -256.:
		return LANDS+EXTRA.size()-5+int(at.x>0.)
	if space==TERRA and Ground.Cenere.within(at) and absf(at.x)>16.:
		return LANDS+9+int(at.x>0.)
	if space==TERRA and Ground.Sale.within(at) and absf(at.x)>16.:
		return LANDS+11+int(at.x>0.)
	if space==TERRA and Ground.within(at) and absf(at.x)>16.:
		return LANDS+(4 if absf(at.x)>170. else 0)+int(at.x>0.)+2*int(at.z>Ground.river(at.x))
	for i in AREAS.size():
		if AREAS[i][1]==space and at.z<AREAS[i][3]:
			return i
	return 8

static func title(index: int) -> Array:
	return AREAS[index] if index<RIDGE else EXTRA[index-RIDGE]

# ------------------------------------------------------------------ seen

func known(at: Vector3) -> bool:
	var space := space_at(at)
	var row := floori((at.z-SPACES[space][1])/CELL)
	var column := floori((at.x-west(space))/CELL)
	if row<0 or row>=SPACES[space][2] or column<0 or column>=COLUMNS:
		return false
	return lit(space,row,column)

func lit(space: int,row: int,column: int) -> bool:
	return seen[base(space)+row+column/PART*ROWS]&(1<<column%PART)!=0

func touched(space: int,row: int) -> bool:
	return seen[base(space)+row]|seen[base(space)+row+ROWS]!=0

func reveal(at: Vector3,sight:=SIGHT):
	var space := space_at(at)
	var top: float = SPACES[space][1]
	for row in SPACES[space][2]:
		var dz: float = top+(row+.5)*CELL-at.z
		if absf(dz)>sight:
			continue
		for column in COLUMNS:
			if Vector2((column+.5)*CELL+west(space)-at.x,dz).length()<=sight:
				seen[base(space)+row+column/PART*ROWS] |= 1<<column%PART

static var plots := []

# The cells of each zone: row and column.
static func plot(zone: int) -> Array:
	if plots.is_empty():
		for i in ZONES.size():
			var cells := []
			var space: int = ZONES[i][1]
			var c := corners(i)
			for row in SPACES[space][2]:
				for column in COLUMNS:
					if Geometry2D.is_point_in_polygon(Vector2((column+.5)*CELL+west(space),SPACES[space][1]+(row+.5)*CELL),c):
						cells.append(Vector2i(column,row))
			plots.append(cells)
	return plots[zone]

func visited(zone: int) -> bool:
	var many := 0
	for cell in plot(zone):
		if lit(ZONES[zone][1],cell.y,cell.x):
			many += 1
			if many>=ENOUGH:
				return true
	return false

# The places of a zone, and how many of them were found.
func places(zone: int) -> Vector2i:
	var out := Vector2i.ZERO
	for p in PLACES:
		if p[1]==ZONES[zone][1] and zone_of(p[2])==zone:
			out += Vector2i(int(known(p[2])),1)
	return out

# A journey begun before there was a map has already seen what it went through.
func recall(g):
	seen.fill(0)
	var road = g.land.road
	var south := 34.
	if g.phase>0:
		south = 62.
	if g.village.started:
		south = 74.
	if g.village.found or g.village.choice:
		south = 112.
	if g.salt.found:
		south = 142.
	if g.salt.complete:
		south = 175.
	var north := -8.
	if g.stage>=1:
		north = -38.
	if road.names>0:
		north = -96.
	if road.keeper:
		north = -146.
	if road.knocked:
		north = -196.
	if road.court.opened:
		north = -226.
	if road.tower.ending or road.tower.fallen:
		north = -240.
	var z := north
	while z<=south:
		reveal(Vector3(0,0,z))
		z += 5.
	if g.land.ridge.found:
		for x in range(10,54,6):
			reveal(Vector3(x,0,50))
	var sail: Array = []
	if g.isle.step>g.isle.CALL:
		sail.append([Isola.C.z,30.,-24.])
	if g.sea.greeted or g.sea.step>0:
		sail.append([Mare.C.z,52.,-54. if g.sea.step>=g.sea.TOWN else -10.])
	if g.sea.town.met:
		sail.append([Secca.C.z,22.,-22.])
	if g.sea.step>g.sea.HOLD:
		sail.append([Stiva.C.z,43.,-34.])
	for part in sail:
		z = part[2]
		while z<=part[1]:
			reveal(Vector3(0,0,part[0]+z))
			z += 5.
	reveal(spot(g))
	found = 0
	for i in AREAS.size():
		var a: Array = AREAS[i]
		var middle: float = (a[2]+a[3])*.5 if a[1]==TERRA else {ISOLA:Isola.C,RIVA:Mare.C,SECCA:Secca.C,STIVA:Stiva.C}[a[1]].z
		if known(Vector3(0,0,middle)):
			found |= 1<<i
	if g.land.ridge.found:
		found |= 1<<RIDGE
	if g.archive.notes or g.archive.choice:
		found |= 1<<ARCHIVE
	if g.path.verses:
		found |= 1<<CLOISTER

func store(data: ConfigFile):
	data.set_value("map","seen",Array(seen))
	data.set_value("map","breadth",COLUMNS)
	data.set_value("map","found",found)
	data.set_value("map","marked",marked)
	data.set_value("map","mark",mark)
	data.set_value("map","reach",reach)

func restore(g,data: ConfigFile):
	recall(g)
	var rows = data.get_value("map","seen",[])
	if rows is Array and rows.size() in [FORMER,FORMER*2,BEFORE*2,SINCE*2,PRIOR*2,THEN*2,LATELY*2,ROWS*2] and rows.all(func(n): return n is int and n>=0 and n<1<<36):
		if rows.size()==ROWS*2:
			for i in rows.size():
				seen[i] = rows[i]&((1<<PART)-1)
		elif rows.size()!=FORMER:
			var many: int = rows.size()/2
			seen.fill(0)
			for i in rows.size():
				seen[i%many+i/many*ROWS] = rows[i]&((1<<PART)-1)
		else:
			# The map was eighteen columns wide before the open lands and
			# thirty-six before the far ones: what was seen moves aside.
			var many: int = 36 if data.get_value("map","breadth",0) is int and data.get_value("map","breadth",0)==36 else 18
			seen.fill(0)
			for i in FORMER:
				for k in many:
					if rows[i]&(1<<k):
						var column: int = k+(COLUMNS-many)/2
						seen[i+column/PART*ROWS] |= 1<<column%PART
		var f = data.get_value("map","found",0)
		found = f&((1<<(LANDS+EXTRA.size()-3))-1) if f is int and f>=0 else 0
	reveal(spot(g))
	var far = data.get_value("map","reach",1)
	reach = clampi(far,0,3) if far is int else 1
	var point = data.get_value("map","mark",Vector3.ZERO)
	marked = data.get_value("map","marked",false)==true and point is Vector3 and point.is_finite() and bounds(space_at(point)).has_point(Vector2(point.x,point.z))
	mark = point if marked else Vector3.ZERO

# ------------------------------------------------------------------ marks

# A sign the player leaves on the map. The compass shows it; the story keeps
# its own diamond.
func pin(at: Vector3):
	mark = Vector3(at.x,0,at.z)
	marked = true

func unpin():
	marked = false
	mark = Vector3.ZERO

func pinned_here(g) -> bool:
	return marked and not g.descent.level and not g.archive.inside(g) and not g.cloister.inside(g) and space_at(mark)==space_at(g.hero.position)

static func stops() -> Array:
	if ResourceLoader.exists("res://ride.gd"):
		return load("res://ride.gd").get_script_constant_map().get("STOPS",STOPS)
	return STOPS

# ------------------------------------------------------------------ world

# A point of the game on the picture of the world, and back.
static func globe(at: Vector3) -> Vector2:
	return onto(space_at(at),Vector2(at.x,at.z))

static func onto(space: int,p: Vector2) -> Vector2:
	return BOARD[space][0]+(p-BOARD[space][1])*BOARD[space][2]

static func ground(space: int,p: Vector2) -> Vector2:
	return (p-BOARD[space][0])/BOARD[space][2]+BOARD[space][1]

# The zone drawn at a point of the picture, or none.
static func zone_on(p: Vector2) -> int:
	for i in ZONES.size():
		if Geometry2D.is_point_in_polygon(ground(ZONES[i][1],p),corners(i)):
			return i
	return -1

# ------------------------------------------------------------------ play

func open(g):
	if g.party:
		return
	reveal(spot(g))
	Page.open(g,self)

func tick(g,dt: float):
	clock -= dt
	if clock<=0.:
		clock = .4
		reveal(spot(g))
		if pinned_here(g) and g.hero.position.distance_to(Vector3(mark.x,g.hero.position.y,mark.z))<4.:
			unpin()
			g.say("Sei arrivato al segno sulla mappa")
	var now := area_of(g)
	if now!=waiting:
		waiting = now
		patience = .8
	if now==area or g.descent.level or g.raid.on():
		return
	patience -= dt
	# A name is not spoken over a fight.
	if patience>0. or g.encounter.visible:
		return
	var first: bool = area<0
	area = now
	var hour := Time.get_ticks_msec()
	var fresh := found&(1<<now)==0
	found |= 1<<now
	if not fresh and not first and hour-called.get(now,-90000)<90000:
		return
	called[now] = hour
	if not herald:
		herald = Herald.new()
		# In the slow fight sentences stand at the bottom, out of its way.
		herald.note = null if g.duel.trial else g.note
		herald.duel = g.duel
		g.hud.add_child(herald)
	if g.deep.within(g.hero.position):
		herald.proclaim(g.deep.NAME.to_upper(),"La città sotto Monte Corvo")
	else:
		herald.proclaim(title(now)[0],"Luogo scoperto" if fresh else title(now)[4])
	if fresh and not first:
		g.Foley.play(g.land,"bell",-15.,.8)
