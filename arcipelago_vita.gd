extends "res://lontana.gd"

# The living Affiorate: Riparo and its people, wreckers who light a false
# lighthouse, a tide that covers the ways between the islands, a creature that
# carries one of them on its back. The data of contrada.gd, from the middle of
# the land; the words are in arcipelago_vita_testi.gd, what is seen in
# arcipelago_vita_scena.gd.
const Land = preload("res://arcipelago_terra.gd")
# The high tide: how far it comes up, how long it stays.
const TOP := 1.
const STAY := 46.
var lift := 0.
var since_tide := 0.
var soaked := 0
var tug := 0.

func _init():
	settle_down(4)
	id = "arcipelago"
	title = "Le Affiorate"
	icon = "waves"
	tint = "3f8a86"
	first = 32000
	zone = "arcipelago"
	hearth = Vector2(-86.,54.)
	herb_name = "finocchio di mare"
	FORT = {"name":"Faro Falso","at":Land.FALSE_LIGHT,"stores":[Vector2(102.,-67.),Vector2(123.,-67.),Vector2(116.,-46.)],"verb":"Rovescia il fuoco","count":"fuochi",
		"burnt":"Un fuoco finisce in acqua • %d su 3","weak":"Buio sulla secca • Senza fuochi non arrivano barche, e metà della banda se ne va: Donna Falsaluce resta","build":1200.,"peace":1500.,"story":"fuoco","again":"ritorno_isole",
		"back":"Una luce a levante, dove non c’è nessun porto • Il Faro Falso è acceso","defended":"Il fuoco è spento per la seconda volta","song":["Di qua, di qua",3]}
	BLOWS = [
		["ring",false,7.2,3.,1.25,false,"La lanterna gira larga • Entra accanto a lei"],
		["fan",false,6.2,0.,.95,false,"Olio acceso davanti • Passa alle sue spalle"],
		["ring",true,3.3,0.,1.1,true,"Pesta la lanterna a terra • Esci: resterà impigliata"],
	]
	STUCK_WORD = "La catena è impigliata nel legno • Donna Falsaluce è scoperta: colpisci!"
	SECOND = {"say":"Donna Falsaluce • «Fuoco alla secca! Che si veda fino in fondo!»   Via dall’olio che brucia",
		"call":[[Foe.BLADE,Vector2(-3.4,2.),"Uncino della Falsaluce",Beast.TOLL],[Foe.BLADE,Vector2(3.4,2.),"Uncino della Falsaluce",Beast.TOLL]],"pools":3,"word":"Via dall’olio che brucia"}
	ROLL = [
		[0,Foe.OFFICER,Vector2(112.,-60.),"unico","held",[],"Donna Falsaluce",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(118.,-56.),"banditi","held",[],"Capo degli Uncini",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(106.,-61.),"banditi","held",[],"Uncino della Falsaluce",Beast.TOLL],
		[3,Foe.SINGER,Vector2(115.,-67.),"banditi","held",[],"Chi imita le campane",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(102.,-57.),"banditi","full",[],"Uncino della Falsaluce",Beast.TOLL],
		[5,Foe.BLADE,Vector2(122.,-59.),"banditi","full",[],"Uncino della Falsaluce",Beast.TOLL],
		[6,Foe.BLADE,Vector2(110.,-49.),"banditi","full",[],"Uncino della Falsaluce",Beast.TOLL],
		[100,Foe.BURIED,Vector2(-50.,34.),"velo","night",[],"Chi non sa di essere arrivato"],
		[101,Foe.BURIED,Vector2(-46.,38.),"velo","night",[],"Chi non sa di essere arrivato"],
		[110,Foe.PREY,Vector2(18.,2.),"predatore","",[Vector2(18,2),Vector2(8,14)],"Lupo dei pini",Beast.WOLF],
		[111,Foe.PREY,Vector2(22.,-4.),"predatore","",[Vector2(22,-4),Vector2(12,8)],"Lupo dei pini",Beast.WOLF],
		[112,Foe.PREY,Vector2(14.,-6.),"predatore","night",[Vector2(14,-6),Vector2(6,6)],"Lupo dei pini",Beast.WOLF],
		[120,Foe.BLADE,Vector2(80.,-32.),"banditi","held",[Vector2(80,-32),Vector2(66,-17)],"Uncino della Falsaluce",Beast.TOLL],
		[121,Foe.HEAD,Vector2(84.,-33.),"banditi","held",[Vector2(84,-33),Vector2(70,-15)],"Chi divide il carico",Beast.CHIEF],
		[130,Foe.PREY,Vector2(-112.,-52.),"predatore","",[Vector2(-112,-52),Vector2(-124,-50)],"Sula bianca",Beast.STRIGE],
		[131,Foe.PREY,Vector2(-128.,-88.),"predatore","night",[Vector2(-128,-88),Vector2(-116,-84)],"Sula bianca",Beast.STRIGE],
		[140,Foe.SINGER,Vector2(-14.,-108.),"velo","",[],"Chi canta alle facce",Beast.WEEPER],
		[141,Foe.BLADE,Vector2(-22.,-116.),"velo","",[Vector2(-22,-116),Vector2(-12,-118)],"Marinaio d’acqua",Beast.DROWNED],
		[142,Foe.BURIED,Vector2(-12.,-100.),"velo","",[],"Chi non sa di essere arrivato"],
		[150,Foe.BLADE,Vector2(150.,78.),"velo","",[Vector2(150,78),Vector2(162,82)],"Marinaio d’acqua",Beast.DROWNED],
		[151,Foe.BURIED,Vector2(142.,102.),"velo","",[],"Chi non sa di essere arrivato"],
		[160,Foe.PREY,Vector2(113.,-125.),"predatore","",[Vector2(113,-125),Vector2(98,-122.6)],"Sula bianca",Beast.STRIGE],
		[170,Foe.BLADE,Vector2(30.,122.),"velo","night",[],"Marinaio d’acqua",Beast.DROWNED],
		[200,Foe.HEAD,Vector2(-134.,-130.),"unico","",[Vector2(-134,-130),Vector2(-136,-116)],"Il Nocchiero dei Ritorni",Beast.FERRYMAN,3,[Ranks.SHIELDED,Ranks.CALLER]],
		[600,Foe.HEAD,Vector2(112.,-60.),"unico","again",[],"Chi ha riacceso il faro",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(106.,-61.),"unico","again",[],"Uncino della Falsaluce",Beast.TOLL],
		[602,Foe.SINGER,Vector2(115.,-67.),"unico","again",[],"Chi imita le campane",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(118.,-56.),"unico","again",[],"Uncino della Falsaluce",Beast.TOLL],
	]
	EVENTS = {
		"marea":{"kind":"air","time":80.,"at":[],"begin":"I sassi del palo suonano • Sale la marea: lascia la sabbia, vai dove c’è erba","good":{"say":"L’acqua torna al suo posto"},"sound":"gush","pitch":.4},
		"bruma":{"kind":"air","time":110.,"mist":1.,"at":[],"begin":"Cala la bruma • Le isole, una per una, smettono di esserci","good":{"say":"La bruma si alza • Le hai ricontate: ci sono tutte","love":1},"sound":"bell","pitch":.5},
		"sbarco":{"kind":"foes","time":170.,"at":[Vector2(-56.,42.),Vector2(-112.,70.)],"begin":"Remi contro la riva di Riparo • Nessuno dei remi è bagnato","foes":[[Foe.BLADE,Vector2.ZERO,"Marinaio d’acqua",Beast.DROWNED],[Foe.BURIED,Vector2(2.4,1.),"Chi non sa di essere arrivato"],[Foe.BURIED,Vector2(-1.6,2.),"Chi non sa di essere arrivato"]],
			"good":{"love":5,"coins":28,"say":"Tornano in acqua senza schizzi • Lucilla ti offre il suo posto vicino al fuoco"},"bad":{"love":-2,"say":"Si sono seduti a tavola, hanno aspettato, se ne sono andati • Nessuno, a Riparo, ha più fame"},"sound":"gush"},
		"naufragio":{"kind":"foes","time":180.,"at":[Vector2(58.,-6.),Vector2(162.,-24.),Vector2(40.,30.)],"prop":"naufragio","begin":"Una barca ha creduto al faro sbagliato • Gli Uncini sono già sul carico","foes":[[Foe.BLADE,Vector2(2.6,1.),"Uncino della Falsaluce",Beast.TOLL],[Foe.BLADE,Vector2(-2.6,1.),"Uncino della Falsaluce",Beast.TOLL],[Foe.HEAD,Vector2(0,3.),"Chi divide il carico",Beast.CHIEF]],
			"good":{"love":7,"coins":40,"mark":["barca_salva"],"say":"I marinai si contano: ci sono tutti • «Che faro era, quello?»"},"bad":{"love":-3,"say":"Restano le tavole • E una scarpa, messa in piedi con cura sopra un sasso"}},
		"pilu":{"kind":"lost","time":260.,"who":"pilu","at":[Vector2(-32.,29.),Vector2(-91.,-34.)],"home":Vector2(-88.,58.),"begin":"Ernesta chiama Pilù a pranzo • Pilù ha preso il largo in una tinozza","found":"Pilù • «Ammiraglio, la tinozza ha un buco. Ce l’aveva anche prima, ma piccolo.»   Riportalo in paese",
			"good":{"love":8,"find":true,"mark":["pilu_salvo"],"say":"Pilù è a tavola • Racconta di aver scoperto un continente, e forse è vero"},"bad":{"say":"Pilù è tornato da solo, a nuoto • La tinozza no"}},
		"viandante":{"kind":"air","time":240.,"at":[],"begin":"Una signora con l’ombrello scende da una barca che non c’è","good":{}},
	}
	HIDDEN = [
		["La cassa del molo",Vector2(-172.,98.),"Apri",{"coins":55,"tonics":1},"Lettere, corone e un biglietto: «Per chi arriva per primo»","Vicino al molo il mare ha lasciato una cassa"],
		["Il sedile dell’eremita",Vector2(36.,-18.),"Siediti",{"fame":1,"reveal":[Vector2(36,-18),60.]},"Da qui si vedono tutte le isole • Contandole, il conto non torna mai due volte uguale","Tra i pini grandi c’è un sasso con la forma di chi ci si è seduto"],
		["L’anello nell’ostrica",Vector2(-54.,-18.),"Apri",{"find":true},"Un’ostrica con dentro un anello • Aveva cominciato a farci intorno una perla","Sull’isolotto a nord di Riparo luccica un’ostrica grande"],
		["La polla dolce",Vector2(-184.,26.),"Bevi",{"heal":90,"love":2},"Acqua dolce, che esce dalla sabbia in mezzo al mare • A Riparo dicono che è l’isola che piange di sollievo","A ponente, sotto l’isola piccola, esce acqua dolce"],
		["La stiva dell’Inaffondabile",Vector2(108.,146.),"Assaggia",{"tonics":2},"Due bottiglie intere su dodici casse • L’assicurazione sarebbe contenta","A sud-est una barca ha lasciato sulla sabbia la parte buona"],
		["Il grammofono dei morti",Vector2(163.,-127.),"Ascolta",{"find":true},"Un corno di conchiglia che ripete l’ultima cosa sentita: «torno subito» • Dentro c’è qualcosa","A nord-est, sull’isola del velo, qualcuno dice sempre la stessa cosa"],
	]
	HERBS = [Vector2(-146.,112.),Vector2(-152.,94.),Vector2(-108.,76.),Vector2(-62.,56.),Vector2(-70.,34.),Vector2(-4.,18.),Vector2(18.,32.),Vector2(46.,26.),Vector2(-52.,-2.),Vector2(-104.,-60.),Vector2(-132.,-72.),Vector2(-30.,-116.),Vector2(-6.,-104.),Vector2(8.,132.),Vector2(148.,108.),Vector2(184.,18.)]
	NOTES = ["A levante c’è un faro che non segna nessun porto: Donna Falsaluce lo accende per mandare le barche sulla secca. Si può spegnere con la forza, fuoco per fuoco, o rendendolo inutile: riaccendendo quello vero.","I fuochi sono in acqua, metà degli Uncini se n’è andata. Donna Falsaluce resta.","Il Faro Falso è spento. A Riparo c’è un naufrago che non sapeva di essere stato salvato.","Con il legno del Faro Falso hanno fatto un pontile, e una panca lunga per chi aspetta.","Qualcuno ha riacceso la luce sbagliata."]
	learn(preload("res://arcipelago_vita_testi.gd"))

func start_event(g,one: String):
	super.start_event(g,one)
	if one=="marea":
		since_tide = 0.
		soaked = 0
		tug = 0.

# The sea comes up over the tongues of sand and goes down again. Whoever is
# still on them is pulled; nothing happens to whoever is on the grass.
func moments(g,dt: float):
	var up := event=="marea" and since_tide<STAY
	if event=="marea" and not g.panel:
		since_tide += dt
	var before := lift
	lift = move_toward(lift,TOP if up else 0.,dt*.11)
	if lift!=before:
		var sea: Node3D = realm(g).scene.sea
		sea.position.y = Land.SEA+lift
	if event!="marea" or g.panel:
		return
	if not up and lift<=0.:
		ebb(g)
		return
	tug = maxf(0.,tug-dt)
	var here: Vector3 = g.hero.position
	if lift>.35 and here.y<Land.SEA+lift-.18 and tug<=0. and g.guard<=0.:
		tug = 1.7
		soaked += 1
		realm(g).hurt(g,8,here+Vector3(2,0,0),"L’acqua ti tira via le gambe • Sali dove c’è erba")

func ebb(g):
	g.say("L’acqua è tornata giù   "+(apply(g,{"find":true,"love":2,"fame":1}) if soaked==0 else "• Ti ha preso %d volte. Ti ha anche lasciato qualcosa   "%soaked+apply(g,{"coins":20})))
	event = ""
	event_left = 0.
	dress(g)
	folk.refresh(g)
