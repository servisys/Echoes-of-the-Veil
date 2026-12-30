extends "res://contrada.gd"

# The living fields of Mira: a village that eats at one long table, and a
# baker whose bread takes away the hunger and nothing else. The data of
# contrada.gd; the words are in campi_vita_testi.gd, what is seen in
# campi_vita_scena.gd, the ground in valle_terra.gd.
const OVEN := Vector2(72,-21)
var pull := 0.
var far := 0.

func _init():
	id = "campi"
	title = "Campi di Mira"
	icon = "mortar-pestle"
	tint = "c0983a"
	first = 34000
	zone = "valle"
	hearth = Vector2(144.,-18.)
	day = 1.
	herb_name = "camomilla di fosso"
	TAKEN = []
	KIN = []
	FORT = {"name":"Forno di Crispino","at":OVEN,"stores":[Vector2(63.8,-24.6),Vector2(72.,-29.6),Vector2(80.2,-24.6)],"verb":"Spegni il forno","count":"forni",
		"burnt":"Un forno è spento • %d su 3","weak":"Senza forni niente pane • Metà dei garzoni si accorge di avere fame, Crispino resta","away":40.,"build":1200.,"peace":1500.,"story":"forno","again":"ritorno_campi",
		"back":"Odore di pane, da ponente • Qualcuno ha riacceso i forni","defended":"I forni sono spenti per la seconda volta","song":["Sfornata",3]}
	BLOWS = [
		["ring",false,7.6,2.8,1.4,false,"Nuvola di farina • Entra accanto a lui"],
		["fan",false,5.2,0.,1.2,false,"Pala da forno • Passa alle spalle"],
		["ring",true,2.9,0.,1.2,true,"Infornata • Esci: la pala resterà nel forno"],
	]
	STUCK_WORD = "La pala è incastrata • Crispino è scoperto: colpisci!"
	SECOND = {"say":"Crispino • «Chi ha ancora fame alzi la mano!»   Due garzoni la alzano",
		"call":[[Foe.BLADE,Vector2(-3.,2.),"Garzone digiuno",Beast.TOLL],[Foe.BLADE,Vector2(3.4,2.),"Garzone digiuno",Beast.TOLL]],"pools":0}
	ROLL = [
		[0,Foe.OFFICER,Vector2(72.,-19.),"unico","held",[],"Crispino Pane Vuoto",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(77.4,-18.),"banditi","held",[],"Capo garzone",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(66.8,-17.4),"banditi","held",[],"Garzone digiuno",Beast.TOLL],
		[3,Foe.SINGER,Vector2(72.4,-14.4),"banditi","held",[],"Chi grida «pane»",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(64.4,-20.4),"banditi","full",[],"Garzone digiuno",Beast.TOLL],
		[5,Foe.BLADE,Vector2(79.8,-21.),"banditi","full",[],"Garzone digiuno",Beast.TOLL],
		[6,Foe.BLADE,Vector2(68.6,-25.4),"banditi","full",[],"Garzone digiuno",Beast.TOLL],
		[100,Foe.PREY,Vector2(126.,-30.),"predatore","night",[Vector2(126,-30),Vector2(120,-32)],"Lupo delle stoppie",Beast.WOLF],
		[101,Foe.PREY,Vector2(123.,-33.),"predatore","night",[Vector2(123,-33),Vector2(118,-30)],"Lupo delle stoppie",Beast.WOLF],
		[110,Foe.BLADE,Vector2(108.,6.),"banditi","held",[Vector2(108,6),Vector2(118,5)],"Garzone col cesto",Beast.TOLL],
		[111,Foe.HEAD,Vector2(111.,8.),"banditi","held",[Vector2(111,8),Vector2(121,6)],"Chi porta il pane",Beast.CHIEF],
		[120,Foe.BURIED,Vector2(117.,15.4),"velo","",[],"Chi mieteva a mezzogiorno"],
		[121,Foe.BURIED,Vector2(122.,14.),"velo","night",[],"Chi mieteva a mezzogiorno"],
		[130,Foe.BLADE,Vector2(76.,52.),"velo","",[],"Affamato",Beast.FALLEN],
		[131,Foe.SINGER,Vector2(80.,54.),"velo","night",[],"Voce a stomaco vuoto",Beast.WEEPER],
		[140,Foe.PREY,Vector2(132.,-36.),"predatore","",[Vector2(132,-36),Vector2(138,-37)],"Cornacchia dei solchi",Beast.STRIGE],
		[141,Foe.PREY,Vector2(82.,16.),"predatore","night",[Vector2(82,16),Vector2(76,17)],"Cornacchia dei solchi",Beast.STRIGE],
		[200,Foe.BLADE,Vector2(146.,42.),"unico","",[Vector2(146,42),Vector2(140,40)],"Il Convitato",Beast.FALLEN,2,[Ranks.ARMOUR,Ranks.CALLER]],
		[600,Foe.HEAD,Vector2(72.,-19.),"unico","again",[],"Il nuovo fornaio",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(66.8,-17.4),"unico","again",[],"Garzone digiuno",Beast.TOLL],
		[602,Foe.SINGER,Vector2(72.4,-14.4),"unico","again",[],"Chi grida «pane»",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(77.4,-18.),"unico","again",[],"Garzone digiuno",Beast.TOLL],
	]
	EVENTS = {
		"odore":{"kind":"air","time":90.,"mist":.25,"at":[],"begin":"L’odore del pane vuoto sale dai campi • Ogni passo verso il forno mette fame: tieniti lontano","good":{"say":"Il vento è girato • Resta odore di terra, che non inganna nessuno","love":1,"coins":10},"sound":"gush","pitch":.7},
		"cornacchie":{"kind":"foes","time":170.,"at":[Vector2(134.,-26.),Vector2(128.,-8.)],"begin":"Le cornacchie scendono su Tavolalunga • Hanno visto la tavola apparecchiata","foes":[[Foe.PREY,Vector2.ZERO,"Cornacchia dei solchi",Beast.STRIGE],[Foe.PREY,Vector2(2.4,1.),"Cornacchia dei solchi",Beast.STRIGE]],
			"good":{"love":5,"coins":15,"say":"Le cornacchie se ne vanno • Una torna a riportare un cucchiaio"},"bad":{"love":-2,"say":"Si sono portate via il formaggio • E la forma, che è peggio"}},
		"carro":{"kind":"foes","time":180.,"at":[Vector2(114.,6.),Vector2(88.,2.)],"prop":"carro","begin":"Il carro di Crispino porta pane alle case • Chi lo mangia non chiede più niente","foes":[[Foe.BLADE,Vector2(2.6,1.),"Garzone digiuno",Beast.TOLL],[Foe.HEAD,Vector2(0,3.),"Chi porta il pane",Beast.CHIEF]],
			"good":{"love":7,"coins":30,"mark":["pane_fermato"],"say":"Sotto il pane vuoto c’era la farina di Berta • Quella vera"},"bad":{"love":-3,"say":"Il carro è passato • Stasera tre case non cenano, e sorridono"}},
		"tavolata":{"kind":"foes","time":200.,"if":"night","at":[Vector2(111.,15.4),Vector2(132.,-34.)],"begin":"Lumi in mezzo al grano • Qualcuno ha apparecchiato per i morti, e i morti sono venuti","foes":[[Foe.BLADE,Vector2.ZERO,"Affamato",Beast.FALLEN],[Foe.BLADE,Vector2(3.,1.),"Affamato",Beast.FALLEN],[Foe.SINGER,Vector2(1.,-2.),"Chi chiede il bis",Beast.WEEPER]],
			"good":{"love":3,"herbs":2,"tonics":1,"say":"La tavola resta, vuota e pulita • Hanno piegato anche i tovaglioli"},"bad":{"say":"Hanno finito tutto • Il conto l’hanno lasciato a te"},"pitch":.7},
		"tilde":{"kind":"lost","time":260.,"who":"tilde","at":[Vector2(126.,2.),Vector2(98.,4.)],"home":Vector2(144.,-19.),"begin":"A Tavolalunga chiamano Tilde • È uscita a cercare la fine del campo","found":"Tilde • «Non finisce! Ho camminato tantissimo e poi c’era un altro campo.»   Riportala al paese",
			"good":{"love":8,"find":true,"mark":["tilde_salva"],"say":"Tilde è a casa • Domani riparte dall’altra parte"},"bad":{"say":"Tilde è tornata da sola • Dice che la fine del campo è dove hai fame"}},
		"viandante":{"kind":"air","time":240.,"at":[],"begin":"Un uomo attraversa i campi con un piatto vuoto sotto il braccio","good":{}},
	}
	HIDDEN = [
		["Il fiasco nel solco",Vector2(108.,16.),"Raccogli",{"tonics":2},"Due tonici in un fiasco, tenuto al fresco nella terra • Chi ara sa vivere","Verso il fiume, oltre la strada, qualcuno ha messo al fresco un fiasco"],
		["La moneta nel solco",Vector2(134.,14.),"Scava",{"coins":40},"Quaranta corone in un calzino • Il calzino è rammendato meglio delle tue tasche","Vicino alla Vedetta dei campi un aratro ha colpito qualcosa che tintinna"],
		["Il cappello dello spaventapasseri",Vector2(104.,-34.),"Raccogli",{"find":true},"Un cappello di paglia, e sotto il cappello un nido • Prendi solo quello che il nido non usa","Sopra il campo dei Gabellieri un cappello è rimasto senza testa"],
		["La siesta",Vector2(92.,14.),"Riposa",{"heal":60,"fame":1},"L’erba ha già la forma di qualcuno • Ti sta comoda","Prima del ponte nuovo c’è un punto dove hanno dormito tutti"],
		["La lettera al fornaio",Vector2(86.,-16.),"Leggi",{"love":2,"fame":1},"«Il pane di mia madre era duro, storto e bruciato. Ne vorrei un altro.» • Non l’ha mai spedita","Lungo il sentiero delle pietre qualcuno ha scritto a un fornaio"],
		["Il solco dritto",Vector2(156.,14.),"Osserva",{"fame":2,"reveal":[Vector2(120,0),50.]},"Un solco solo, perfetto, lungo quanto una vita • In fondo c’è un aratro appoggiato con cura","Oltre la Vedetta dei campi c’è un solco che i contadini vanno a guardare la domenica"],
	]
	HERBS = [Vector2(74.,14.),Vector2(79.,-4.),Vector2(90.,-14.),Vector2(100.,-26.),Vector2(102.,-2.),Vector2(110.,12.),Vector2(118.,-22.),Vector2(124.,-4.),Vector2(130.,8.),Vector2(138.,2.),Vector2(156.,-2.),Vector2(110.,-32.),Vector2(80.,44.),Vector2(110.,46.)]
	NOTES = ["Nei Campi di Mira Crispino vende un pane che toglie la fame e nient’altro: chi lo mangia dimagrisce sorridendo. Si può vincere con la forza, spegnere i tre forni, o chiamare a tavola i suoi garzoni.","I forni sono spenti e metà dei garzoni se n’è andata. Crispino resta.","Nei Campi di Mira si ha di nuovo fame, e si mangia.","Dove c’era il forno di Crispino c’è una mensa: chi passa si siede.","Il forno di Crispino è di nuovo acceso."]
	learn(preload("res://campi_vita_testi.gd"))

func within(p: Vector3) -> bool:
	return p.x>63. and p.x<=160. and p.z>-47. and p.z<62.

func daylight(_p: Vector3) -> float:
	return day

# The smell pulls towards the oven: walking that way makes one hungry.
func starved(g) -> bool:
	return event=="odore" and not g.panel and not g.duel.fighting and flat(g.hero.position).distance_to(hearth)>14.

func moments(g,dt: float):
	var gap := flat(g.hero.position).distance_to(OVEN)
	var closer := far-gap
	far = gap
	if not starved(g):
		pull = 0.
		return
	pull = maxf(0.,pull+(dt if closer>dt*1.2 and closer<2. else -dt))
	if pull>2.6:
		pull = 1.
		g.health = maxi(1,g.health-6)
		g.skin.wound = .5
		Foley.play(g.land,"gush",-10.,1.1)

func order(g) -> String:
	return "Più ti avvicini al forno, più hai fame" if starved(g) and pull>1. else super(g)
