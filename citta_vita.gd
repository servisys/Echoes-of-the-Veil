extends "res://approdo.gd"

# Under the walls of the citadel, on both sides of Senzavolto. When the king
# is gone and the first bell is quiet the board fences between the houses come
# down: to the east people who have got their face back settle in Facciavista
# and learn to use it; to the west, in the open, the cloakroom of the king
# still keeps the faces nobody has collected. The data of contrada.gd, from
# the middle of the square of Senzavolto and the court; the words are in
# citta_vita_testi.gd, what is seen in citta_vita_scena.gd. The road, the
# hamlet and the court stay as they were, with their own light.
const Torre = preload("res://torre.gd")
const MIDDLE := Vector3(0,0,-196)
const PLOTS := [
	[Vector2(9.6,27.7),Vector2(46,29.5),2.4],[Vector2(46,29.5),Vector2(58,18),3.2],
	[Vector2(62,10),Vector2(72,8),16.],
	[Vector2(66,-8),Vector2(65,-30),5.],[Vector2(63,-38),Vector2(67,-38),9.5],
	[Vector2(84,0),Vector2(84,-24),4.6],[Vector2(84,-32),Vector2(84,-33),7.5],[Vector2(74,-37),Vector2(80,-35),3.6],
	[Vector2(-9.6,27.7),Vector2(-46,29.5),2.4],[Vector2(-46,29.5),Vector2(-57,14),3.4],
	[Vector2(-65,-2),Vector2(-72,-4),17.],
	[Vector2(-65,-18),Vector2(-64,-34),5.],[Vector2(-62,-42),Vector2(-65,-42),9.],
	[Vector2(-83,-12),Vector2(-85,-30),4.6],[Vector2(-85,-32),Vector2(-70,-41),4.6],
]
# Statues without a face, that now and then remember what they were for.
const WATCHERS := [Vector2(52.6,20.8),Vector2(76.6,-.6),Vector2(58.,-2.8),Vector2(70.6,-27.),Vector2(89.6,-26.),Vector2(56.4,-34.6),Vector2(79.,-13.),Vector2(40.,32.2)]
# How long they look away, how long before and while they look, how many times.
const AWAY := 4.2
const WAKING := 1.5
const LOOK := 2.4
const ENOUGH := 5
var phase := 0
var left := 2.
var still_ := 0
var seen_ := false
var held_at := Vector3.ZERO

func _init():
	settle_at(MIDDLE)
	id = "citta"
	title = "Facciavista"
	icon = "drama-masks"
	tint = "9a7ab0"
	first = 41000
	zone = "citta"
	hearth = Vector2(67.4,11.)
	herb_name = "bocca di leone"
	FORT = {"name":"Guardaroba del Re","at":Vector2(-69,-3),"stores":[Vector2(-59.,-13.),Vector2(-56.6,5.),Vector2(-82.,7.)],"verb":"Sblocca la rastrelliera","count":"rastrelliere",
		"burnt":"Una rastrelliera è libera • %d su 3","weak":"Senza rastrelliere i cappotti vanno a casa da soli • La Madama resta al banco","build":1200.,"peace":1500.,"story":"guardaroba","again":"ritorno_citta",
		"back":"Un campanello da banco, da ponente • Il Guardaroba ha riaperto","defended":"Il banco è chiuso • Le grucce dondolano, vuote","song":["Contromarca, prego",3]}
	BLOWS = [
		["fan",false,5.6,0.,1.1,false,"Piegare con cura • Passa alle spalle"],
		["spear",false,9.,0.,1.2,false,"Filo a piombo • Scansati di lato"],
		["ring",true,3.,0.,1.2,true,"Appeso! • Esci: la gruccia resterà nella sbarra"],
	]
	STUCK_WORD = "La gruccia è rimasta agganciata alla sbarra • Madama Gruccia è scoperta: colpisci!"
	SECOND = {"say":"Madama Gruccia • «C’è fila!»   Due cappotti scendono dal gancio e si abbottonano da soli",
		"call":[[Foe.BLADE,Vector2(-3.2,2.),"Cappotto vuoto",Beast.TOLL],[Foe.BLADE,Vector2(3.4,2.),"Cappotto vuoto",Beast.TOLL]],"pools":0}
	ROLL = [
		[0,Foe.OFFICER,Vector2(-73.,-4.),"unico","held",[],"Madama Gruccia, guardarobiera",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(-65.,2.),"banditi","held",[],"Maestro dei bottoni",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(-78.,-9.),"banditi","held",[],"Cappotto vuoto",Beast.TOLL],
		[3,Foe.SINGER,Vector2(-70.,-13.),"banditi","held",[],"Chi chiama le contromarche",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(-60.,-3.),"banditi","full",[],"Cappotto vuoto",Beast.TOLL],
		[5,Foe.BLADE,Vector2(-80.,1.),"banditi","full",[],"Cappotto vuoto",Beast.TOLL],
		[6,Foe.BLADE,Vector2(-63.,-9.),"banditi","full",[],"Cappotto vuoto",Beast.TOLL],
		[100,Foe.PREY,Vector2(-85.,-22.),"predatore","night",[Vector2(-85,-22),Vector2(-84,-30)],"Tarma",Beast.STRIGE],
		[101,Foe.PREY,Vector2(-83.,-27.),"predatore","night",[Vector2(-83,-27),Vector2(-78,-36)],"Tarma",Beast.STRIGE],
		[110,Foe.BLADE,Vector2(-64.,-26.),"banditi","held",[Vector2(-64,-26),Vector2(-65,-34)],"Cappotto in cerca di spalle",Beast.TOLL],
		[111,Foe.HEAD,Vector2(-66.,-32.),"banditi","held",[Vector2(-66,-32),Vector2(-64,-24)],"Maestro dei bottoni",Beast.CHIEF],
		[120,Foe.BURIED,Vector2(-60.,-42.),"velo","",[],"Faccia di cera"],
		[121,Foe.BURIED,Vector2(-68.,-44.),"velo","night",[],"Faccia di cera"],
		[130,Foe.BLADE,Vector2(-76.,-37.),"velo","night",[],"Chi non si è mai ritirato",Beast.DROWNED],
		[131,Foe.SINGER,Vector2(68.,-41.),"velo","night",[],"Il pubblico in sala",Beast.WEEPER],
		[200,Foe.BLADE,Vector2(-81.,-35.),"unico","",[Vector2(-81,-35),Vector2(-85,-28)],"La Fodera Rossa",Beast.FERRYMAN,2,[Ranks.FURY,Ranks.BLOOD]],
		[600,Foe.HEAD,Vector2(-73.,-4.),"unico","again",[],"Ser Appendino",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(-79.,-1.),"unico","again",[],"Cappotto di riserva",Beast.TOLL],
		[602,Foe.SINGER,Vector2(-70.,-13.),"unico","again",[],"Chi chiama le contromarche",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(-63.,0.),"unico","again",[],"Cappotto di riserva",Beast.TOLL],
	]
	EVENTS = {
		"sguardo":{"kind":"air","time":80.,"mist":.12,"at":[],"begin":"Le statue senza volto si voltano • Quando gli occhi si accendono, resta immobile. Quando si spengono, respira","good":{"say":"Le statue tornano a guardare niente • Era un’abitudine"},"sound":"bell","pitch":.35},
		"esattori":{"kind":"foes","time":180.,"at":[Vector2(65.,-24.),Vector2(47.,28.6),Vector2(-52.,21.)],"prop":"grucce","begin":"Un campanello da banco, vicino • Il Guardaroba manda un carro di grucce a ritirare le facce non dichiarate","foes":[[Foe.BLADE,Vector2(1.8,1.),"Cappotto vuoto",Beast.TOLL],[Foe.HEAD,Vector2(0,1.8),"Maestro dei bottoni",Beast.CHIEF]],"if":"!free",
			"good":{"love":7,"coins":35,"mark":["grucce"],"say":"Il carro resta al paese • Ruggero ci appende gli asciugamani"},"bad":{"love":-3,"say":"Hanno preso due sorrisi e un paio di baffi • I baffi erano finti, almeno quelli"}},
		"smarriti":{"kind":"foes","time":200.,"if":"night","at":[Vector2(65.,-27.),Vector2(84.,-20.),Vector2(-65.,-30.)],"begin":"Stanotte tornano quelli che la faccia non l’hanno trovata • Ne provano una qualunque, davanti ai vetri","foes":[[Foe.BLADE,Vector2.ZERO,"Chi non si è mai ritirato",Beast.DROWNED],[Foe.BLADE,Vector2(2.4,1.),"Chi non si è mai ritirato",Beast.DROWNED],[Foe.SINGER,Vector2(1.,-2.),"Un’espressione",Beast.WEEPER]],
			"good":{"love":3,"herbs":2,"tonics":1,"say":"Se ne vanno piano • Sul vetro di Clotilde resta l’impronta di una fronte"},"bad":{"say":"All’alba erano ancora davanti agli specchi • Poi il sole, e più nessuno"},"pitch":.6},
		"tarme":{"kind":"foes","time":180.,"at":[Vector2(84.,-14.),Vector2(56.6,19.),Vector2(-62.,-28.)],"begin":"Uno sciame di tarme del Guardaroba è sul bucato • Mangiano solo la lana buona","foes":[[Foe.PREY,Vector2.ZERO,"Tarma grossa",Beast.STRIGE],[Foe.PREY,Vector2(2.4,1.),"Tarma",Beast.STRIGE],[Foe.PREY,Vector2(-2.2,1.),"Tarma",Beast.STRIGE]],
			"good":{"love":5,"coins":25,"say":"Bucato salvo • Il maglione di Egone ha una finestra nuova, ma lui dice che gli piace l’aria"},"bad":{"love":-2,"say":"Sono rimasti i bottoni • Erano bei bottoni"}},
		"perso":{"kind":"lost","time":260.,"who":"pippa","at":[Vector2(84.,-22.),Vector2(-51.,23.)],"home":Vector2(64.,3.),"begin":"A Facciavista non si trova Pippa • Ilda cerca una bambina, Nora cerca una volpe","found":"Pippa • «Ero nella tana. Però la tana era di un altro.»   Riportala al paese",
			"good":{"love":8,"find":true,"mark":["pippa_salva"],"say":"Pippa è a casa • Ilda l’ha sgridata con una faccia così contenta che non ha funzionato"},"bad":{"say":"Pippa è tornata da sola • Le volpi sanno sempre la strada, ha detto. Aveva pianto"}},
		"sbagliato":{"kind":"air","time":240.,"at":[],"begin":"Un signore gira per Facciavista con la faccia di un altro • Chiede scusa a tutti gli specchi","good":{}},
	}
	HIDDEN = [
		["La poltrona in prima fila",Vector2(57.6,-40.4),"Siediti",{"heal":60,"love":2},"Un cuscino sfondato e un cartellino: «Riservato alla critica» • Ti siedi. Lo spettacolo è il tramonto. Niente da dire","Al teatro c’è un posto riservato che nessuno osa occupare"],
		["Lo specchio cieco",Vector2(75.6,22.6),"Guardati",{"fame":1,"love":2},"È dipinto di nero. Dietro, col gessetto, qualcuno ha scritto: «ti vedo bene»","A Facciavista, a mezzogiorno, c’è uno specchio che nessuno vuole comprare"],
		["La tasca con lo sconto",Vector2(-79.,-15.),"Fruga",{"coins":60},"Sessanta corone, un fazzoletto e la lista della spesa: «uova, spago, tornare a casa»","Fra i cappotti del Guardaroba ce n’è uno con la tasca pesante"],
		["Il naso di scorta",Vector2(89.4,-35.),"Raccogli",{"find":true},"Un naso di legno, levigato con amore • Sotto, le iniziali di Gualtiero e una data: il giorno prima della prima maschera","Vicino agli stampi, dalla parte di levante, c’è una cosa che non è una maschera"],
		["La candela del turno di notte",Vector2(-55.6,-45.),"Prendi",{"tonics":2},"Una nicchia con due tonici e un moccolo • «Per chi resta fino a tardi. Non dirlo alla Madama»","Nella vecchia cereria qualcuno aveva un nascondiglio per le notti lunghe"],
		["Il fischietto del regista",Vector2(74.6,-41.),"Fischia",{"herbs":3,"love":1},"Fischi. Dietro le quinte cadono tre mazzi di fiori, in ordine • Erano pronti da diciott’anni","Dietro il teatro, verso levante, è rimasto appeso un fischietto"],
		["La contromarca zero",Vector2(-86.4,-6.4),"Gira",{"fame":1,"reveal":[Vector2(0,0),70.]},"«Aurelio. Un mantello, una corona, una faccia. Torno a prenderle fra poco» • La faccia c’è ancora. È quella di uno che ha freddo","In fondo al Guardaroba, a ponente, c’è un gancio col numero zero"],
	]
	HERBS = [Vector2(51.4,-1.),Vector2(80.4,-3.6),Vector2(85.4,16.4),Vector2(62.,24.4),Vector2(50.,25.6),Vector2(62.4,-15.),Vector2(69.,-23.),Vector2(87.,-8.),Vector2(81.,-28.),Vector2(-49.,24.6),Vector2(-61.6,-23.),Vector2(-72.,-46.),Vector2(-87.,-18.),Vector2(-79.6,-39.)]
	NOTES = ["Al Guardaroba del Re Madama Gruccia custodisce le facce che nessuno ha ritirato. Si può vincere con la forza, sbloccare le tre rastrelliere, o trovare il cappotto che manca al suo gancio: l’aveva prestato a un teatro.","Le rastrelliere sono aperte e metà dei cappotti è andata a casa. La Madama resta al banco.","Il Guardaroba è chiuso. Ognuno ha la sua faccia, e la porta in giro.","Il Guardaroba è di tutti: chi ha freddo prende, chi ha due cappotti lascia. Nessuna contromarca.","Ser Appendino ha riaperto il Guardaroba."]
	learn(preload("res://citta_vita_testi.gd"))

func place(g):
	return g.land.road.court

func grown(g) -> bool:
	return g.land.road.tower.ending!=0

func make_ground():
	return preload("res://approdo_terra.gd").new(MIDDLE,PLOTS)

func make_scene():
	return preload("res://citta_vita_scena.gd").new()

# From the gate of Senzavolto to the foot of the tower, without the court.
static func about(p: Vector3) -> bool:
	return p.z< -155.5 and p.z> -256. and absf(p.x)<100. and (p.z> -203. or absf(p.x)>14.8)

func within(p: Vector3) -> bool:
	return about(p)

func near_(g) -> bool:
	var p: Vector3 = g.hero.position
	return p.z< -146. and p.z> -262. and absf(p.x)<104.

# The old rocks give way to smaller ones, seen only from here.
func tick(g,dt: float):
	super(g,dt)
	g.land.road.town.crags.visible = not (ready and tools.stage.visible)

# The road keeps the light of the story; beyond the passages the hours pass.
func daylight(p: Vector3) -> float:
	return smoothstep(15.,30.,absf(p.x))

func one_holds(w: String) -> bool:
	var tower = world.get_ref().land.road.tower
	match w:
		"spezzata": return tower.ending==Torre.BREAK
		"vegliata": return tower.ending==Torre.WATCH
		"intrecciata": return tower.ending==Torre.WEAVE
	return super(w)

# For who starts from here, to try it.
func rehearse(g):
	g.vite.called("cielo").rehearse(g)
	g.land.road.refresh(g)

# ------------------------------------------------ one, two, three, statue

func moments(g,dt: float):
	if event!="sguardo" or g.panel or g.duel.fighting:
		if phase:
			look(0.)
		phase = 0
		left = 2.
		still_ = 0
		return
	left -= dt
	match phase:
		0:
			if left<=0.:
				phase = 1
				left = WAKING
				Foley.at(g.land,g.hero.position,"bell",-8.,.6)
		1:
			look(1.-left/WAKING)
			if left<=0.:
				phase = 2
				left = LOOK
				seen_ = false
				held_at = g.hero.position
				look(1.6)
		2:
			if not seen_ and g.hero.position.distance_to(held_at)>.35:
				seen_ = true
				look(3.)
				g.health = maxi(1,g.health-g.arts.ward(8))
				g.skin.wound = .5
				g.say("Ti hanno visto • Quando gli occhi sono accesi non ci si muove")
			if left<=0.:
				phase = 0
				left = AWAY
				look(0.)
				if not seen_:
					kept(g)

func kept(g):
	still_ += 1
	if still_<ENOUGH:
		g.say("Immobile • %d di %d"%[still_,ENOUGH])
		return
	still_ = 0
	var gain := apply(g,{"love":4,"herbs":1,"tonics":1,"mark":["sguardo"]})
	g.say("Le statue chiudono gli occhi, e una ti fa l’occhiolino • "+gain)
	end_event(g,false)

func look(force: float):
	if scene:
		scene.gaze(force)

func leave(g):
	look(0.)
	phase = 0
	still_ = 0
	super(g)

func order(g) -> String:
	if event=="sguardo" and calm(g) and not g.duel.fighting:
		return ["Muoviti pure • %d di %d"%[still_,ENOUGH],"Fermati: gli occhi si accendono","Immobile"][phase]
	return super(g)
