extends "res://approdo.gd"

# The living shore of the sea without water. When Saverna's story is over the
# salt settles, and beyond the wrecks one can walk: to Bonaccia, a village of
# people who wait for the wind under boats turned upside down, and to a yard
# where a captain sells places on a ship that leaves tomorrow. The data of
# contrada.gd, from the middle of the shore; the words are in
# mare_vita_testi.gd, what is seen in mare_vita_scena.gd.
const Sea = preload("res://mare_scena.gd")
const PLOTS := [
	[Vector2(-42,8),Vector2(-54,6),20.],[Vector2(-10,8),Vector2(-26,8),6.5],
	[Vector2(44,-16),Vector2(54,-18),21.],[Vector2(10,-21),Vector2(28,-18),6.5],
	[Vector2(36,24),Vector2(50,22),13.],[Vector2(10,22),Vector2(30,22),6.],[Vector2(46,20),Vector2(46,0),8.],
	[Vector2(-40,-30),Vector2(-52,-36),12.],[Vector2(-46,-6),Vector2(-44,-26),6.],
]
# Somebody calls from behind: how often, and for how long not to turn round.
const CALLS := 9.
const HOLDING := 4.
var called_ := 3.
var ahead := Vector3.ZERO
var salted := false
var name_said := 0

func _init():
	settle_at(Sea.C)
	id = "mare"
	title = "Mare senza acqua"
	icon = "lighthouse-on"
	tint = "8fa8b0"
	first = 37000
	zone = "mare"
	hearth = Vector2(-46.6,3.4)
	herb_name = "salicornia"
	kind_of_sky = 2.
	bright = [Color("ccd4d8"),Color("848c94"),.010]
	FORT = {"name":"Cantiere delle Promesse","at":Vector2(50,-16),"stores":[Vector2(38.4,-24.4),Vector2(37.4,-8.2),Vector2(63.4,-8.6)],"verb":"Rovescia la biglietteria","count":"biglietterie",
		"burnt":"Una biglietteria in meno • %d su 3","weak":"Senza biglietti nessuno aspetta più • Metà dell’equipaggio va a casa, il Capitano resta","build":1200.,"peace":1500.,"story":"domani","again":"ritorno_mare",
		"back":"Un fischio da levante • Al Cantiere hanno riaperto le prenotazioni","defended":"Nessuna partenza prevista • Per fortuna","song":["In carrozza, in carrozza",3]}
	BLOWS = [
		["fan",false,5.8,0.,1.1,false,"Giro d’ancora • Passa alle spalle"],
		["ring",false,7.8,3.,1.35,false,"Tutti a bordo • Entra accanto a lui"],
		["ring",true,3.1,0.,1.2,true,"Getta l’ancora • Esci: resterà piantata nel sale"],
	]
	STUCK_WORD = "L’ancora è piantata nel sale • Il Capitano è scoperto: colpisci!"
	SECOND = {"say":"Capitan Domani • «Equipaggio! Oggi, eccezionalmente, si lavora!»   Ne arrivano due",
		"call":[[Foe.BLADE,Vector2(-3.2,2.),"Bigliettaio",Beast.TOLL],[Foe.HEAD,Vector2(3.4,2.),"Mozzo anziano",Beast.CHIEF]],"pools":0}
	ROLL = [
		[0,Foe.OFFICER,Vector2(50.,-17.),"unico","held",[],"Capitan Domani",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(57.,-14.),"banditi","held",[],"Nostromo del Cantiere",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(43.6,-13.),"banditi","held",[],"Bigliettaio",Beast.TOLL],
		[3,Foe.SINGER,Vector2(51.,-9.6),"banditi","held",[],"Chi annuncia le partenze",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(41.,-18.6),"banditi","full",[],"Bigliettaio",Beast.TOLL],
		[5,Foe.BLADE,Vector2(62.,-17.),"banditi","full",[],"Bigliettaio",Beast.TOLL],
		[6,Foe.BLADE,Vector2(55.,-4.6),"banditi","full",[],"Bigliettaio",Beast.TOLL],
		[100,Foe.PREY,Vector2(-44.,-32.),"predatore","night",[Vector2(-44,-32),Vector2(-50,-30)],"Gabbiano a piedi",Beast.STRIGE],
		[101,Foe.PREY,Vector2(-49.,-37.),"predatore","night",[Vector2(-49,-37),Vector2(-42,-36)],"Gabbiano a piedi",Beast.STRIGE],
		[110,Foe.BLADE,Vector2(45.,9.),"banditi","held",[Vector2(45,9),Vector2(46,15)],"Bigliettaio di ronda",Beast.TOLL],
		[111,Foe.HEAD,Vector2(48.,6.),"banditi","held",[Vector2(48,6),Vector2(48,13)],"Nostromo di ronda",Beast.CHIEF],
		[120,Foe.BURIED,Vector2(41.,29.),"velo","",[],"Marinaio senza nave"],
		[121,Foe.BURIED,Vector2(52.,26.),"velo","night",[],"Marinaio senza nave"],
		[130,Foe.BLADE,Vector2(-34.,-28.),"velo","night",[],"Chi si è voltato",Beast.FALLEN],
		[140,Foe.PREY,Vector2(56.,20.),"predatore","",[Vector2(56,20),Vector2(50,18)],"Gabbiano a piedi",Beast.STRIGE],
		[200,Foe.BLADE,Vector2(-56.,-38.),"unico","",[Vector2(-56,-38),Vector2(-52,-42)],"Il Controllore",Beast.FERRYMAN,2,[Ranks.ARMOUR,Ranks.FURY]],
		[600,Foe.HEAD,Vector2(50.,-17.),"unico","again",[],"Il vice di Domani",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(43.6,-13.),"unico","again",[],"Bigliettaio abusivo",Beast.TOLL],
		[602,Foe.SINGER,Vector2(51.,-9.6),"unico","again",[],"Chi annuncia le partenze",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(57.,-14.),"unico","again",[],"Bigliettaio abusivo",Beast.TOLL],
	]
	EVENTS = {
		"richiamo":{"kind":"air","time":70.,"mist":.3,"at":[],"begin":"Il vento gira e sa i nomi • Se ti chiamano alle spalle, non voltarti","good":{"say":"Il vento ha finito i nomi • Il tuo l’ha tenuto per ultimo, e non l’ha detto","love":2,"coins":20},"sound":"gush","pitch":.5},
		"imbarco":{"kind":"foes","time":180.,"at":[Vector2(-18.,8.),Vector2(-30.,9.)],"prop":"carretto","begin":"«Si parte! Si parte!»   Quelli del Cantiere vengono a Bonaccia a riempire i posti vuoti","foes":[[Foe.BLADE,Vector2(2.6,1.),"Bigliettaio",Beast.TOLL],[Foe.HEAD,Vector2(0,2.6),"Nostromo del Cantiere",Beast.CHIEF]],"if":"!free",
			"good":{"love":7,"coins":35,"mark":["imbarco_fermato"],"say":"Sul carretto c’erano undici valigie già fatte • Tornano sotto undici letti"},"bad":{"love":-3,"say":"Due famiglie sono salite sul carretto • Hanno salutato fino alla curva, e poi ancora"}},
		"statue":{"kind":"foes","time":200.,"if":"night","at":[Vector2(-42.,-28.),Vector2(39.6,17.8),Vector2(-20.,8.)],"begin":"Stanotte qualche statua si è girata dall’altra parte • Verso di te","foes":[[Foe.BLADE,Vector2.ZERO,"Chi si è voltato",Beast.FALLEN],[Foe.BLADE,Vector2(3.,1.),"Chi si è voltato",Beast.FALLEN],[Foe.SINGER,Vector2(1.,-2.),"Chi chiama",Beast.WEEPER]],
			"good":{"love":3,"herbs":2,"tonics":1,"say":"Resta del sale fino, e una mano aperta • Non salutava: chiedeva di tirare"},"bad":{"say":"All’alba erano di nuovo tutti girati dalla stessa parte • Uno in meno, forse"},"pitch":.6},
		"relitto":{"kind":"foes","time":180.,"at":[Vector2(48.,19.),Vector2(36.,27.)],"begin":"Nel cimitero delle barche qualcuno fa a pezzi gli scafi • Legna per una nave che non parte","foes":[[Foe.BLADE,Vector2.ZERO,"Demolitore",Beast.TOLL],[Foe.BLADE,Vector2(2.6,1.),"Demolitore",Beast.TOLL],[Foe.HEAD,Vector2(.6,-2.4),"Capo dei demolitori",Beast.CHIEF]],
			"good":{"love":5,"coins":25,"say":"Le barche restano dove sono • Una ha scricchiolato: di solito vuol dire grazie"},"bad":{"love":-2,"say":"Hanno portato via una chiglia • Ofelia dice che si sente la mancanza"}},
		"ida":{"kind":"lost","time":260.,"who":"ida","at":[Vector2(38.,22.),Vector2(-42.,-31.)],"home":Vector2(-46.,2.6),"begin":"A Bonaccia non si trova Ida • Aveva un secchio, e un piano","found":"Ida • «Stavo cercando l’altra riva! Dev’esserci, no?»   Riportala al paese",
			"good":{"love":8,"find":true,"mark":["ida_salva"],"say":"Ida è a casa • L’altra riva l’ha segnata sulla mappa con un punto interrogativo"},"bad":{"say":"Ida è tornata da sola • Il secchio era pieno di sale, e lei di domande"}},
		"secchio":{"kind":"air","time":240.,"at":[],"begin":"Una donna attraversa il fondo del mare con un secchio, senza versarne una goccia","good":{}},
	}
	HIDDEN = [
		["La bottiglia che risponde",Vector2(-68.,5.4),"Raccogli",{"find":true},"«Se trovate questo, sto bene.» E sul retro, con altra mano: «Anche noi.»","A ponente di Bonaccia una bottiglia è arrivata senza che ci fosse il mare a portarla"],
		["La cassa del capitano",Vector2(-40.,-39.),"Apri",{"coins":60},"Sessanta corone e un paio di calze buone • Le calze le lasci, sono di qualcuno","A nord-ovest, fra le dune, spunta il coperchio di una cassa"],
		["Il sedile del timoniere",Vector2(38.,33.),"Siediti",{"heal":60,"fame":1},"Da qui si vedeva dove si andava • Si vede ancora, a non aver fretta","Nel cimitero delle barche una ha ancora il sedile"],
		["Il biglietto di Domani",Vector2(66.6,-20.),"Leggi",{"love":2,"fame":1},"Posto 1, solo andata, a nome suo • È il primo che ha venduto. È datato ventisei anni fa","Dietro il Cantiere c’è un biglietto inchiodato a un palo"],
		["La cambusa asciutta",Vector2(58.,30.),"Apri",{"tonics":2},"Gallette, corda, due tonici • Le gallette sono sopravvissute a tutto, anche ai topi","Oltre l’ultimo scafo c’è una cambusa ancora chiusa"],
		["Lo scandaglio",Vector2(-60.,-33.),"Osserva",{"fame":2,"reveal":[Vector2(0,0),60.]},"Un piombo appeso a cento braccia di corda, tutte sdraiate • L’ultimo nodo dice: «Fondo. Bello, però.»","A nord-ovest qualcuno ha misurato quanto era profondo"],
	]
	HERBS = [Vector2(-18.,5.),Vector2(-29.,12.),Vector2(-33.,18.),Vector2(-61.,17.),Vector2(-70.,4.),Vector2(-43.,-14.),Vector2(-37.,-35.),Vector2(-54.,-29.),Vector2(20.,-22.),Vector2(34.,-9.),Vector2(20.,20.),Vector2(33.,31.),Vector2(48.,31.),Vector2(42.,2.)]
	NOTES = ["Al Cantiere delle Promesse Capitan Domani vende posti su una nave che parte sempre il giorno dopo. Si può vincere con la forza, rovesciare le tre biglietterie, o farla partire davvero, togliendo il cuneo con la mazza di Romilda.","Le biglietterie sono a terra e metà dell’equipaggio è tornata a casa. Il Capitano resta.","Il Cantiere delle Promesse è chiuso. A Bonaccia hanno disfatto le valigie.","Al Cantiere adesso Romilda fa barche piccole, per la settimana prossima al massimo.","Il vice di Domani ha riaperto le prenotazioni al Cantiere."]
	learn(preload("res://mare_vita_testi.gd"))

func place(g):
	return g.sea

func grown(g) -> bool:
	return g.sea.step==g.sea.DONE

func near_(g) -> bool:
	return g.sea.inside and g.sea.stay==g.sea.SHORE

func make_ground():
	return preload("res://approdo_terra.gd").new(Sea.C,PLOTS)

func make_scene():
	return preload("res://mare_vita_scena.gd").new()

func within(p: Vector3) -> bool:
	return preload("res://mare.gd").place(p)==0

# What became of the sea: it came back as deep as an ankle, it stayed away, it
# comes and goes.
func one_holds(w: String) -> bool:
	match w:
		"acqua": return world.get_ref().sea.ending==1
		"secco": return world.get_ref().sea.ending==2
		"marea": return world.get_ref().sea.ending==3
	return super(w)

# For who starts from here, to try it.
func rehearse(g):
	g.salt.complete = true
	g.sea.step = g.sea.DONE
	g.sea.lit = 7
	g.sea.greeted = true
	g.sea.tracked = false
	if not g.sea.ending:
		g.sea.ending = g.sea.ship.SHARE
	g.sea.town.met = true
	g.sea.town.asked = 7
	g.sea.town.done = 7
	g.sea.ship.glass = 7

func change_place(g):
	g.sea.scene.widen(ground.coast)

# ------------------------------------------------- who calls from behind

func moments(g,dt: float):
	if event!="richiamo" or g.panel or g.duel.fighting:
		called_ = 3.
		ahead = Vector3.ZERO
		return
	called_ -= dt
	if ahead==Vector3.ZERO:
		if called_>0.:
			return
		ahead = g.facing.slide(Vector3.UP).normalized()
		salted = false
		called_ = HOLDING
		var names := ["Tu","Ehi","Aspetta","Hai dimenticato qualcosa","Sono io"]
		g.say("«%s…»   Alle tue spalle • Non voltarti"%names[name_said%names.size()])
		name_said += 1
		Foley.at(g.land,g.hero.position-ahead*5.+Vector3.UP,"gush",-5.,1.7)
		return
	if not salted and g.facing.slide(Vector3.UP).normalized().dot(ahead)<.1:
		salted = true
		g.health = maxi(1,g.health-10)
		g.skin.wound = .5
		g.say("Ti sei voltato • Un orlo di sale sulle ciglia")
		Foley.at(g.land,g.hero.position,"sever",-6.,1.5)
	if called_<=0.:
		if not salted:
			g.health = mini(100,g.health+6)
		ahead = Vector3.ZERO
		called_ = CALLS-HOLDING

func order(g) -> String:
	if event=="richiamo" and calm(g) and ahead!=Vector3.ZERO and not g.duel.fighting:
		return "Non voltarti: chi si volta resta di sale"
	return super(g)

# The great stories cross the old way of the lanterns: while one of them is
# under way the three watches of the first chapter keep to themselves.
func settle(g):
	super(g)
	for id in tales.order_:
		if tales.active(id) and tales.TALES[id].has("level"):
			for key in range(g.sea.FIRST,g.sea.FIRST+30):
				g.sea.rests[key] = maxf(g.sea.rests.get(key,0.),30.)
				if g.foes.has(key) and not g.foes[key].alert:
					g.land.road.remove(g,key)
			return
