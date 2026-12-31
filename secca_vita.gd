extends "res://approdo.gd"

# Secca comes down from its two ships. When Saverna's story is over the people
# of the windows build Sottovento on the salt, on stilts, because one never
# knows; beyond, a company insures them against the sea and keeps what they
# insure. The data of contrada.gd, from the middle of the town; the words are
# in secca_vita_testi.gd, what is seen in secca_vita_scena.gd. The street
# between the hulls stays as secca.gd made it. Up the ladder, 300 metres away
# in the world, the hold of Saverna's ship is part of this land as well: its
# points have ABOARD added.
const Town = preload("res://secca_scena.gd")
const PLOTS := [
	[Vector2(0,28),Vector2(0,38),6.],
	[Vector2(4,33),Vector2(26,27),6.5],[Vector2(40,14),Vector2(56,8),20.],
	[Vector2(-4,33),Vector2(-28,27),6.5],[Vector2(-44,14),Vector2(-54,8),20.],
	[Vector2(49,-4),Vector2(49,-24),6.],[Vector2(50,-29),Vector2(56,-37),10.5],
	[Vector2(-49,-4),Vector2(-48,-24),6.],[Vector2(-46,-30),Vector2(-54,-37),10.5],
	[Vector2(0,36),Vector2(0,48),5.5],[Vector2(-9,50),Vector2(9,50),7.5],
]
const Ship = preload("res://stiva_scena.gd")
const ABOARD := Vector2(0,-300)
# It rains here for the first time in years, one drop at a time: how often one
# falls, how long there is to reach it, how many fill a cup.
const DROP := 5.5
const FALLING := 3.4
const CUP := 5
var drop: Node3D
var drop_at := Vector2.ZERO
var falling := 0.
var pause_ := 2.
var caught := 0
var rng := RandomNumberGenerator.new()

func _init():
	settle_at(Town.C)
	id = "secca"
	title = "Secca"
	icon = "stairs-down"
	tint = "7fa0a4"
	first = 38000
	zone = "mare"
	hearth = Vector2(46.,14.6)
	herb_name = "salicornia"
	kind_of_sky = 2.
	bright = [Color("c8d2d4"),Color("7f8a90"),.010]
	FORT = {"name":"Mutua del Naufragio","at":Vector2(-49,11),"stores":[Vector2(-37.6,2.4),Vector2(-36.4,21.6),Vector2(-61.4,21.)],"verb":"Zittisci la sirena","count":"sirene",
		"burnt":"Una sirena in meno • %d su 3","weak":"Senza allarmi nessuno firma più niente • Metà degli agenti va a casa, il Perito resta","build":1200.,"peace":1500.,"story":"polizza","again":"ritorno_secca",
		"back":"Una sirena, da ponente • La Mutua ha riaperto gli sportelli","defended":"Nessun sinistro da segnalare • Per fortuna","song":["Firmi qui",3]}
	BLOWS = [
		["spear",false,9.,0.,1.2,false,"Riga rossa • Scansati di lato"],
		["ring",false,7.8,3.,1.35,false,"Clausola generale • Entra accanto a lui"],
		["ring",true,3.1,0.,1.2,true,"Timbro • Esci: resterà incollato"],
	]
	STUCK_WORD = "Il timbro si è incollato al pavimento • Il Perito è scoperto: colpisci!"
	SECOND = {"say":"Salvo Errore • «Omissioni! Venite qui!»   Sono due, e non se n’era mai parlato",
		"call":[[Foe.BLADE,Vector2(-3.2,2.),"Omissione",Beast.TOLL],[Foe.HEAD,Vector2(3.4,2.),"Omissione grave",Beast.CHIEF]],"pools":0}
	ROLL = [
		[0,Foe.OFFICER,Vector2(-49.,10.),"unico","held",[],"Salvo Errore, perito",Beast.CHIEF,1],
		[1,Foe.HEAD,Vector2(-42.,13.),"banditi","held",[],"Liquidatore",Beast.CHIEF],
		[2,Foe.BLADE,Vector2(-55.,14.),"banditi","held",[],"Agente della Mutua",Beast.TOLL],
		[3,Foe.SINGER,Vector2(-48.,18.),"banditi","held",[],"Chi suona l’allarme",Beast.WEEPER],
		[4,Foe.BLADE,Vector2(-38.,7.),"banditi","full",[],"Agente della Mutua",Beast.TOLL],
		[5,Foe.BLADE,Vector2(-60.,16.),"banditi","full",[],"Agente della Mutua",Beast.TOLL],
		[6,Foe.BLADE,Vector2(-41.,20.),"banditi","full",[],"Agente della Mutua",Beast.TOLL],
		[100,Foe.PREY,Vector2(54.,-34.),"predatore","night",[Vector2(54,-34),Vector2(49,-30)],"Cormorano senza lavoro",Beast.STRIGE],
		[101,Foe.PREY,Vector2(58.,-39.),"predatore","night",[Vector2(58,-39),Vector2(60,-34)],"Cormorano senza lavoro",Beast.STRIGE],
		[110,Foe.BLADE,Vector2(-22.,28.),"banditi","held",[Vector2(-22,28),Vector2(-15,30)],"Agente porta a porta",Beast.TOLL],
		[111,Foe.HEAD,Vector2(-26.,25.),"banditi","held",[Vector2(-26,25),Vector2(-18,27)],"Capoarea",Beast.CHIEF],
		[120,Foe.BURIED,Vector2(-46.,-27.),"velo","",[],"Riflesso senza padrone"],
		[121,Foe.BURIED,Vector2(-53.,-30.),"velo","night",[],"Riflesso senza padrone"],
		[130,Foe.BLADE,Vector2(-2.,53.),"velo","night",[],"Chi è sceso troppo presto",Beast.DROWNED],
		[200,Foe.BLADE,Vector2(-55.,-39.),"unico","",[Vector2(-55,-39),Vector2(-50,-37)],"Lo Scafandro Pieno",Beast.FERRYMAN,2,[Ranks.ARMOUR,Ranks.FURY]],
		[600,Foe.HEAD,Vector2(-49.,10.),"unico","again",[],"Omissis, vice perito",Beast.CHIEF,1],
		[601,Foe.BLADE,Vector2(-55.,14.),"unico","again",[],"Agente abusivo",Beast.TOLL],
		[602,Foe.SINGER,Vector2(-48.,18.),"unico","again",[],"Chi suona l’allarme",Beast.WEEPER],
		[603,Foe.BLADE,Vector2(-42.,13.),"unico","again",[],"Agente abusivo",Beast.TOLL],
	]
	EVENTS = {
		"gocce":{"kind":"air","time":90.,"mist":.15,"at":[],"begin":"Piove! • Una goccia alla volta, ma piove. Mettiti sotto il cerchio e prendila con le mani","good":{"say":"La nuvola ha finito • Era una sola, e ci teneva a fare bella figura"},"sound":"gush","pitch":1.7},
		"agenti":{"kind":"foes","time":180.,"at":[Vector2(27.,26.),Vector2(36.,21.)],"prop":"carretto","begin":"Una sirena da ponente • Gli agenti della Mutua arrivano a Sottovento con le penne già aperte","foes":[[Foe.BLADE,Vector2(2.6,1.),"Agente porta a porta",Beast.TOLL],[Foe.HEAD,Vector2(0,2.6),"Capoarea",Beast.CHIEF]],"if":"!free",
			"good":{"love":7,"coins":35,"mark":["agenti_fermati"],"say":"Sul carretto c’erano dodici firme fresche • Le hai lasciate asciugare al contrario"},"bad":{"love":-3,"say":"Hanno assicurato due letti, un violino e un modo di dire • Da stasera nessuno lo dice più"}},
		"riflessi":{"kind":"foes","time":200.,"if":"night","at":[Vector2(-45.,-26.),Vector2(49.,-15.),Vector2(12.,32.)],"begin":"Stanotte nelle pozze c’è più gente che fuori • E sta salendo","foes":[[Foe.BLADE,Vector2.ZERO,"Riflesso stanco di guardare",Beast.DROWNED],[Foe.BLADE,Vector2(3.,1.),"Riflesso stanco di guardare",Beast.DROWNED],[Foe.SINGER,Vector2(1.,-2.),"Chi ti somiglia",Beast.WEEPER]],
			"good":{"love":3,"herbs":2,"tonics":1,"say":"Le pozze sono tornate vuote • In una, la tua faccia ti fa l’occhiolino"},"bad":{"say":"All’alba erano rientrati tutti • Uno al posto sbagliato, forse"},"pitch":.6},
		"chiodi":{"kind":"foes","time":180.,"at":[Vector2(50.,-22.),Vector2(55.,-32.)],"begin":"Sotto la nave di Saverna qualcuno toglie i chiodi • Uno per uno, con affetto","foes":[[Foe.BLADE,Vector2.ZERO,"Rigattiere notturno",Beast.TOLL],[Foe.BLADE,Vector2(2.6,1.),"Rigattiere notturno",Beast.TOLL],[Foe.HEAD,Vector2(.6,-2.4),"Il socio di qualcuno",Beast.CHIEF]],
			"good":{"love":5,"coins":25,"say":"I chiodi sono tornati al loro posto • Quasi. Uno avanza sempre"},"bad":{"love":-2,"say":"Si sono portati via una fiancata • La nave adesso ha una finestra che non aveva chiesto"}},
		"cino":{"kind":"lost","time":260.,"who":"cino","at":[Vector2(6.,51.),Vector2(56.,-34.)],"home":Vector2(50.4,15.),"begin":"A Sottovento non si trova Cino • Ha lasciato un biglietto: «Torno quando sono bagnato»","found":"Cino • «Sono asciutto. È un’ingiustizia.»   Riportalo alle palafitte",
			"good":{"love":8,"find":true,"mark":["cino_salvo"],"say":"Cino è a casa • Imelde gli ha rovesciato in testa una brocca. Contenti tutti"},"bad":{"say":"Cino è tornato da solo • Asciutto, e offeso con il cielo"}},
		"ombrello":{"kind":"air","time":240.,"at":[],"begin":"Un uomo passeggia sul sale con l’ombrello aperto • Sotto l’ombrello piove","good":{}},
	}
	HIDDEN = [
		["La fetta della torta",Vector2(8.,53.),"Assaggia",{"heal":60,"fame":1},"Una fetta di torta nuziale sotto una campana di vetro, col biglietto: «per chi arriva tardi» • È buona. È anche salata","Verso mezzogiorno, nel punto più basso, brilla un vetro"],
		["La cassetta dei reclami",Vector2(70.,14.),"Apri",{"coins":60},"Sessanta corone e un solo reclamo: «Si sente troppo il silenzio» • Firmato: il silenzio","A levante di Sottovento c’è una cassetta inchiodata a un palo"],
		["Lo stivale con la pianta",Vector2(23.,29.),"Annaffia",{"herbs":3,"love":2},"In uno stivale spaiato cresce una pianta • L’altro stivale, un po’ più in là, sembra invidioso","Dove finisce la strada delle palafitte qualcuno ha perso uno stivale"],
		["La copia per il cliente",Vector2(-66.,4.),"Leggi",{"love":2,"fame":1},"Polizza numero uno. Assicurato: Salvo Errore. Bene assicurato: «il coraggio». Conservato in cassaforte dalla data odierna","Dietro la Mutua un foglio sbatte contro un palo"],
		["Il tacco di Saverna",Vector2(60.,-37.),"Raccogli",{"find":true},"Un tacco di stivale, piccolo, consumato da una parte sola • Chi sta al timone si appoggia sempre dallo stesso lato","Sotto la nave di Saverna qualcosa è rimasto incastrato nel sale"],
		["L’occhio del pozzo",Vector2(-58.,-33.),"Affacciati",{"tonics":2,"reveal":[Vector2(0,0),60.]},"Una pozza tonda, profonda un dito • Ci vedi il paese dall’alto, com’è adesso. In un angolo ci sei tu che guardi","A nord-ovest c’è una pozza che non si asciuga"],
		["La cuccetta trentadue",ABOARD+Vector2(4.2,35.2),"Rifai il letto",{"heal":60,"love":3},"Una cuccetta in più, mai usata, con la coperta piegata • Sul cuscino: «per chi sale adesso»","Nella nave di Saverna le cuccette sono trentadue, e i marinai trentuno"],
	]
	HERBS = [Vector2(10.,33.),Vector2(20.,24.),Vector2(27.,16.),Vector2(48.,29.),Vector2(72.,8.),Vector2(49.,-13.),Vector2(45.,-32.),Vector2(62.,-31.),Vector2(-14.,27.),Vector2(-31.,16.),Vector2(-49.,-14.),Vector2(-42.,-36.),Vector2(-4.,54.),Vector2(12.,47.)]
	NOTES = ["La Mutua del Naufragio assicura contro il ritorno del mare, e tiene in cassaforte quello che assicura. Si può vincere con la forza, zittire le tre sirene, o denunciare un sinistro: con una tazza di mare vero, la polizza paga tutti.","Le sirene tacciono e metà degli agenti è tornata a casa. Il Perito resta.","La Mutua del Naufragio è chiusa. A Sottovento ognuno si è ripreso il suo.","Alla Mutua hanno smontato gli sportelli. Fedora ci vuole fare una sala da ballo, ma storta.","Omissis ha riaperto gli sportelli della Mutua."]
	learn(preload("res://secca_vita_testi.gd"))

func place(g):
	return g.sea.town

func grown(g) -> bool:
	return g.sea.step==g.sea.DONE

func near_(g) -> bool:
	return g.sea.inside and g.sea.stay in [g.sea.TOWNSHIP,g.sea.ABOARD]

func up(p: Vector3) -> bool:
	return preload("res://mare.gd").place(p)==2

# Nothing happens in the town while nobody is there to see it.
func tick(g,dt: float):
	if up(g.hero.position):
		next_event = maxf(next_event,25.)
	super.tick(g,dt)

# From the street to the hold and back one climbs the ladder.
func lead(g,goal: Vector3) -> Vector3:
	var above := up(g.hero.position)
	if above!=up(goal):
		goal = Ship.C+Ship.ENTRY if above else Town.C+Town.QUAY
	return goal if above else super.lead(g,goal)

func make_ground():
	return preload("res://approdo_terra.gd").new(Town.C,PLOTS)

func make_scene():
	return preload("res://secca_vita_scena.gd").new()

func within(p: Vector3) -> bool:
	return preload("res://mare.gd").place(p) in [1,2]

# What became of the sea, as in mare_vita.gd.
func one_holds(w: String) -> bool:
	match w:
		"acqua": return world.get_ref().sea.ending==1
		"secco": return world.get_ref().sea.ending==2
		"marea": return world.get_ref().sea.ending==3
	return super(w)

# For who starts from here, to try it.
func rehearse(g):
	g.vite.called("mare").rehearse(g)

# ------------------------------------------------- the first rain, by the drop

func moments(g,dt: float):
	if event!="gocce" or g.panel or g.duel.fighting or not g.hero.position.distance_to(at(hearth))<60.:
		dry()
		caught = 0
		return
	if not is_instance_valid(drop):
		pause_ -= dt
		if pause_>0.:
			return
		# Close enough to be reached walking, never where one already stands.
		var here := flat(g.hero.position)
		for i in 12:
			var p := here+Vector2.RIGHT.rotated(rng.randf()*TAU)*rng.randf_range(3.5,7.)
			var there := at(p)
			if ground.far(p)<-1.5 and g.land.walkable(there,there).distance_to(there)<.05:
				drop_at = p
				falling = FALLING
				drop = Omen.field(g.land,there+Vector3.UP*.1,1.7,Omen.COLD)
				drop.show()
				Omen.ripen(drop,true,.5)
				break
		pause_ = DROP-FALLING
		return
	falling -= dt
	if falling>0.:
		return
	var got := flat(g.hero.position).distance_to(drop_at)<1.9
	Foley.at(g.land,at(drop_at),"gush",-8. if got else -14.,2.)
	dry()
	if not got:
		return
	caught += 1
	if caught<CUP:
		g.health = mini(100,g.health+5)
		g.say("Presa • %d di %d"%[caught,CUP])
		return
	caught = 0
	var gain := apply(g,{"love":4,"herbs":2,"tonics":1,"mark":["pioggia"]})
	g.say("Un palmo di pioggia, tutto tuo • "+gain)
	end_event(g,false)

func dry():
	if is_instance_valid(drop):
		drop.queue_free()
	drop = null

func order(g) -> String:
	if event=="gocce" and calm(g) and not g.duel.fighting and is_instance_valid(drop):
		return "Mettiti sotto la goccia • %d di %d"%[caught,CUP]
	return super(g)
