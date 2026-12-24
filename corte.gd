extends RefCounted

# The court of the citadel and its Herald. Third part of "Il Re Senza Nome".
const Husk = preload("res://husk.gd")
const HIGH := 1.7
const GATE := Vector3(0,HIGH,-205)
const CENTER := Vector3(0,HIGH,-223.5)
const TOWER := Vector3(0,HIGH,-236.4)
const POST := Vector3(0,HIGH,-228)
const LIMIT := -237.4
const HERALD := 1990
const HELPER := 1985
const GUARD := 1980
const GUARDS := [Vector3(-3.4,HIGH,-213.5),Vector3(3.4,HIGH,-213.5),Vector3(0,HIGH,-217.5)]
const REST := 150.
# Life left at which the Herald summons two more.
const SUMMONS := [.66,.33]
const FAME := 8
const PURSE := 40
var opened := false
var silenced := false
var seen := false
var summoned := 0
var leaves: Node3D
var link: WeakRef
var road:
	get:
		return link.get_ref()

func store(data: ConfigFile):
	for key in ["opened","silenced","seen"]:
		data.set_value("corte",key,get(key))

func restore(data: ConfigFile):
	opened = road.town.thanked and data.get_value("corte","opened",false)==true
	silenced = opened and data.get_value("corte","silenced",false)==true
	seen = silenced and data.get_value("corte","seen",false)==true

# The stair climbs from the square to the raised floor of the court.
static func rise(z: float) -> float:
	return clampf((-200.-z)/4.1,0.,1.)*HIGH if z>-300. else 0.

# Side limits of the stair, the gate and the court.
static func hold(previous: Vector3,target: Vector3) -> Vector3:
	if target.z>=-199.5 or target.z< -300.:
		return target
	if target.z>-203.7:
		if absf(target.x)>3.3 and previous.z>=-199.5:
			target.z = -199.5
		else:
			target.x = clampf(target.x,-3.3,3.3)
	elif target.z>-208.2:
		if absf(target.x)>1.6 and previous.z<=-208.2:
			target.z = -208.2
		elif absf(target.x)>1.6 and previous.z>=-203.7:
			target.z = -203.7
		else:
			target.x = clampf(target.x,-1.6,1.6)
	else:
		target.x = clampf(target.x,-11.3,11.3)
	return target

func here(g) -> bool:
	return opened and road.here(g) and g.hero.position.z<-203.

func refresh(g):
	var way: bool = opened and road.open(g)
	leaves.get_child(0).rotation.y = 1.75 if way else 0.
	leaves.get_child(1).rotation.y = -1.75 if way else 0.

func tick(g):
	var gap: float = g.hero.position.distance_to(CENTER)
	if not opened or gap>road.FORGET:
		for key in g.foes.keys():
			if key>=GUARD:
				road.remove(g,key)
		return
	if silenced or gap>road.NEAR:
		return
	for i in 3:
		if not g.foes.has(GUARD+i) and road.rests.get(GUARD+i,0.)<=0.:
			road.rests.erase(GUARD+i)
			road.add(g,GUARD+i,Husk.MOURNER if i==2 else Husk.HUSK,GUARDS[i])
	if not g.foes.has(HERALD):
		summoned = 0
		road.add(g,HERALD,Husk.HERALD,POST).actor.rotation.y = PI
		return
	var boss = g.foes[HERALD]
	if not boss.alert:
		summoned = 0
	elif summoned<SUMMONS.size() and g.remaining[HERALD]<=boss.vital*SUMMONS[summoned]:
		summoned += 1
		g.say("Araldo • Presentatevi. Siete sulla lista.")
		for i in 2:
			if not g.foes.has(HELPER+i):
				var spot: Vector3 = g.land.walkable(CENTER,Vector3(7.5 if i else -7.5,HIGH,boss.actor.position.z+1.))
				road.add(g,HELPER+i,Husk.HUSK,spot).alert = true
				g.impact.sparks(g.land,spot,Color("ff9a5a"))

func fell(g,key: int,at: Vector3) -> bool:
	if key!=HERALD:
		if key>=GUARD:
			road.rests[key] = REST
		return false
	silenced = true
	g.path.renown += FAME
	g.say("Araldo • Il prossimo nome… è il mio.   Fama +%d"%FAME)
	road.spoils(g,at,2,1.,PURSE)
	for other in g.foes.keys():
		if other>=GUARD and other<HERALD:
			g.impact.sparks(g.land,g.foes[other].actor.position,Color("ff9a5a"))
			road.remove(g,other)
	return true

# ---------------------------------------------------------------- story

func target(g) -> Vector3:
	if not opened:
		return road.town.STAIR
	if not silenced:
		return g.foes[HERALD].actor.position if g.foes.has(HERALD) else POST
	return TOWER

func describe(g,q):
	if not opened:
		return q.step(g,"La voce dietro il portone",road.town.STAIR,3.4,"Sali al portone in fondo alla piazza","T Fai tacere l’Araldo",[KEY_E],"L’Araldo legge i nomi da prendere. Marta, Corrado e Vieri ti aspettano davanti al portone.")
	if not silenced:
		return preload("res://combat_guide.gd").describe(q,g,"L’Araldo",target(g),"Attraversa la corte e affronta l’Araldo","Quando l’Araldo comincia l’appello, non colpire e non usare Eco finché non ha finito. Se resti in silenzio la voce gli si spezza e rimane scoperto. Se rispondi, ti ferisce e recupera vita.")
	return q.step(g,"La torre della prima campana",TOWER,3.2,"Raggiungi la porta della torre","T Esamina la porta",[KEY_E],"L’Araldo tace. In fondo alla corte c’è la porta della torre.")

func identify(g,s) -> bool:
	if silenced and road.here(g) and g.near(TOWER,3.2):
		s.verb = "Esamina"
		return true
	return false

func interact(g) -> bool:
	if not silenced or not g.near(TOWER,3.2):
		return false
	seen = true
	road.sheet(g,"LA TORRE DELLA PRIMA CAMPANA","Sulla porta c’è un registro di ferro, con migliaia di righe raschiate. L’ultima è ancora leggibile a metà.\n\nOda ti ha seguito fin qui. Passa un dito sulla riga e si ferma.\n\n«L’ho scritta io, questa. Lui mi ha chiesto di cancellarla, e io ho obbedito. Lassù non troverai un mostro. Troverai uno che non sa più a chi chiedere scusa.»\n\nIn alto, molto in alto, la campana batte un colpo solo.",[["Torna alla corte",g.close]])
	return true

func knock(g):
	if opened:
		return
	if not road.town.thanked:
		road.sheet(g,"IL PORTONE DELLA CORTE","Dall’altra parte una voce legge dei nomi, uno dopo l’altro, senza mai riprendere fiato.\n\n«È l’Araldo» dice Oda alle tue spalle. «Finché legge, nessuno sale. Prima servono dei nomi che lui non ha.»",[["Torna in piazza",g.close]])
		return
	opened = true
	g.path.renown += 2
	road.sheet(g,"IL PORTONE DELLA CORTE","Marta, Corrado e Vieri si mettono accanto a te. Uno alla volta, ad alta voce, dicono il proprio nome.\n\nDall’altra parte la lettura inciampa. Quei nomi erano già stati cancellati. L’Araldo torna indietro, ricomincia, perde il segno.\n\nIl portone si apre.\n\n«Ricorda» dice Vieri. «Quando chiama lui, non rispondere. Né con la voce, né con la lama.»",[["Entra nella corte",g.close]])

func journal() -> String:
	if seen:
		return "CORTE DELLA CITTADELLA   •   L’Araldo tace. La torre della prima campana si aprirà nel prossimo capitolo."
	return "CORTE DELLA CITTADELLA   •   "+("Araldo sconfitto" if silenced else "L’Araldo chiama. Non rispondere.")

static func steer(at: Vector3,goal: Vector3) -> Vector3:
	if goal.z< -203. and at.z>-208. and at.z<-190. and absf(at.x)>1.1:
		return Vector3(0,rise(at.z),minf(at.z,-198.8) if absf(at.x)<3. else -198.)
	if goal.z>-203. and at.z<-205. and absf(at.x)>1.1 and at.z>-214.:
		return Vector3(0,HIGH,-209.4 if at.z<-208.2 else at.z)
	if (goal.z>-203.)!=(at.z>-203.):
		return Vector3(0,HIGH,-210.) if goal.z<at.z else Vector3(0,0,-198.) if at.z>-211. else Vector3(0,HIGH,-209.4)
	return goal

# ---------------------------------------------------------------- scenery

func build(land):
	var rng := RandomNumberGenerator.new()
	rng.seed = 4004
	var y := HIGH
	# Foundation, then rings of slabs around the reader's place.
	for x in [-6.6,6.6]:
		for i in 4:
			land.shape(land,Vector3(x,y-.94,-211.2-i*8.),Vector3(13.2,1.8,8.),"5a5868")
	land.shape(land,Vector3(0,y-.93,-205.8),Vector3(4.6,1.8,3.),"5a5868")
	for ring in range(2,14):
		var radius := ring*.86
		var n := int(TAU*radius/1.15)
		for i in n:
			var a := TAU*(i+.5*(ring%2))/n
			if rng.randf()<.05:
				continue
			var slab = land.shape(land,CENTER+Vector3(sin(a)*radius,-.035+rng.randf()*.02,cos(a)*radius),Vector3(1.07,.1,.79),["6b6878","5a5868","625c68"][rng.randi()%3])
			slab.rotation.y = a
	land.shape(land,CENTER+Vector3(0,-.02,0),Vector3(2.5,.1,2.5),"74707e",1)
	for side in [-1,1]:
		for i in 10:
			var z := -208.4-i*3.3
			land.shape(land,Vector3(side*13.4,y+4.1,z),Vector3(2.4,8.6,3.32),"515164")
			land.shape(land,Vector3(side*13.3,y+8.5,z),Vector3(2.8,.36,3.34),"454256")
			for j in 2:
				land.shape(land,Vector3(side*12.6,y+9.1,z-.8+j*1.65),Vector3(.7,.95,.84),"49576c")
			if i%2:
				land.shape(land,Vector3(side*12.05,y+3.4,z),Vector3(.7,7.,.8),"454256",.72)
				land.shape(land,Vector3(side*12.05,y+.3,z),Vector3(1.,.6,1.1),"646072")
			elif i in [2,4,6,8]:
				# Lancet windows, dark but for a line of fire.
				land.shape(land,Vector3(side*12.16,y+4.5,z),Vector3(.09,3.6,1.1),"232032")
				land.shape(land,Vector3(side*12.1,y+4.4,z),Vector3(.05,3.,.24),"ffcb78")
		land.buildings.append(AABB(Vector3(12.2 if side>0 else -14.6,0,-241),Vector3(2.4,10.4,36)))
		land.buildings.append(AABB(Vector3(2.3 if side>0 else -15.,0,-207.4),Vector3(12.7,9.5,3.2)))
		for i in 4:
			statue(land,Vector3(side*9.1,y,-212.4-i*6.6),side,rng)
		for z in [-210.4,-232.4]:
			brazier(land,Vector3(side*5.6,y,z))
	tower(land)
	leaves = road.leaf_pair(land,Vector3(0,1.62,-204.9),2.12,5.)

# A long robe, folded hands on a blank tablet, no head.
func statue(land,at: Vector3,side: int,rng: RandomNumberGenerator):
	land.blockers.append(Vector3(at.x,1.05,at.z))
	land.shape(land,at+Vector3.UP*.35,Vector3(1.7,.7,1.7),"5a5868")
	land.shape(land,at+Vector3.UP*.76,Vector3(1.9,.14,1.9),"646072")
	land.shape(land,at+Vector3.UP*2.,Vector3(1.25,2.5,1.05),"74707e",.62)
	for i in 6:
		var a := i*TAU/6.
		land.shape(land,at+Vector3(sin(a)*.42,1.75,cos(a)*.36),Vector3(.24,2.,.24),"6b6878",.5)
	land.shape(land,at+Vector3.UP*3.28,Vector3(1.22,.66,.8),"74707e","sphere")
	land.shape(land,at+Vector3.UP*3.62,Vector3(.36,.24,.36),"5a5868",.8)
	for s in [-1,1]:
		var arm = land.shape(land,at+Vector3(-side*.38,2.8,s*.42),Vector3(.27,.95,.27),"6b6878",.8)
		arm.rotation = Vector3(-s*.3,0,-side*1.05)
	var slab = land.shape(land,at+Vector3(-side*.72,2.72,0),Vector3(.1,.95,.72),"625c68")
	slab.rotation.z = side*.3
	# Some heads lie where they fell.
	if rng.randf()<.55:
		var head = land.shape(land,at+Vector3(-side*1.25,.2,rng.randf_range(-.9,.9)),Vector3(.44,.52,.46),"74707e","sphere")
		head.rotation = Vector3(rng.randf(),rng.randf(),1.2)

func brazier(land,at: Vector3):
	land.blockers.append(Vector3(at.x,.6,at.z))
	for i in 3:
		var a := i*TAU/3.
		land.shape(land,at+Vector3(sin(a)*.32,.55,cos(a)*.32),Vector3(.09,1.2,.09),"392b30").rotation = Vector3(-cos(a)*.24,0,sin(a)*.24)
	land.shape(land,at+Vector3.UP*1.16,Vector3(1.15,.36,1.15),"353038",1.5)
	land.shape(land,at+Vector3.UP*1.34,Vector3(1.3,.1,1.3),"9a7554",1)
	for i in 5:
		var a := i*2.4
		land.shape(land,at+Vector3(sin(a)*.2,1.62+.06*(i%3),cos(a)*.2),Vector3(.28,.66+.16*(i%2),.28),"ffcb78",0)
	land.lamps.append(at+Vector3.UP*-.1)
	var light := OmniLight3D.new()
	land.add_child(light)
	light.position = at+Vector3.UP*2.1
	light.light_color = Color("ff7a30")
	light.light_energy = 3.2
	light.omni_range = 8.5
	light.distance_fade_enabled = true
	light.distance_fade_begin = 26
	light.distance_fade_length = 8

func tower(land):
	var foot := Vector3(0,HIGH,-245)
	for i in 5:
		land.shape(land,foot+Vector3.UP*(4.+i*8.),Vector3(14.-i*.35,8.,14.-i*.35),"515164",.98)
		land.shape(land,foot+Vector3.UP*(8.+i*8.),Vector3(14.3-i*.35,.5,14.3-i*.35),"454256",1)
	for side in [-1,1]:
		land.shape(land,Vector3(side*9.6,HIGH+4.6,-240.4),Vector3(7.6,9.4,2.4),"515164")
		land.shape(land,Vector3(side*9.6,HIGH+9.4,-240.4),Vector3(7.8,.36,2.8),"454256")
		land.shape(land,Vector3(side*2.75,HIGH+3.6,-238.6),Vector3(1.3,7.4,1.5),"454256")
		land.shape(land,Vector3(side*2.75,HIGH+7.5,-238.6),Vector3(1.6,.4,1.9),"646072")
		land.shape(land,Vector3(side*2.75,HIGH+8.5,-238.6),Vector3(1.3,1.8,1.3),"393748",0)
		for i in 3:
			land.shape(land,foot+Vector3(side*3.1,13.+i*8.,6.2-i*.16),Vector3(.8,3.2,.5),"232032")
			land.shape(land,foot+Vector3(side*3.1,13.+i*8.,6.44-i*.16),Vector3(.36,2.6,.1),"ffcb78")
	land.shape(land,Vector3(0,HIGH+7.6,-238.8),Vector3(5.2,1.6,1.6),"515164")
	for i in 9:
		land.shape(land,Vector3(-1.84+i*.46,HIGH+3.4,-238.5),Vector3(.44,6.8,.3),"392b30" if i%2 else "422f30")
	for h in [.9,2.6,4.3,6.]:
		land.shape(land,Vector3(0,HIGH+h,-238.3),Vector3(4.2,.2,.12),"9a7554")
	# The iron register with its scratched lines.
	land.shape(land,Vector3(0,HIGH+2.3,-238.2),Vector3(1.5,2.1,.12),"353038")
	for i in 9:
		land.shape(land,Vector3(-.04*(i%3),HIGH+3.1-i*.2,-238.12),Vector3(1.1-.12*(i%3),.035,.03),"9a7554" if i<8 else "ffcb78")
	land.shape(land,Vector3(0,HIGH+9.2,-238.2),Vector3(1.5,2.,1.1),"74707e","sphere")
	for i in 5:
		land.shape(land,Vector3(-.6+i*.3,HIGH+10.35+.14*(2-absi(i-2)),-238.1),Vector3(.2,.8,.2),"9a7554",0).rotation.z = (2-i)*.12
	land.buildings.append(AABB(Vector3(-13,0,-243),Vector3(26,11,4.4)))
	for i in 2:
		land.shape(land,Vector3(0,HIGH+.02+i*.12,-237.2-i*.5),Vector3(6.4-i*.8,.16,1.2),"646072")

# Tall red banners between the windows.
func hang(land,wilds,grain: Texture2D):
	var flag := ShaderMaterial.new()
	flag.shader = preload("res://procession.gdshader")
	flag.set_shader_parameter("grain",grain)
	var fabric := QuadMesh.new()
	fabric.size = Vector2(1.7,5.2)
	fabric.subdivide_width = 14
	fabric.subdivide_depth = 14
	var items := []
	for side in [-1,1]:
		for i in 5:
			items.append(Transform3D(Basis(Vector3.UP,-side*PI/2.),Vector3(side*11.55,HIGH+5.2,-211.7-i*6.6)))
		items.append(Transform3D(Basis.IDENTITY,Vector3(side*7.2,HIGH+5.4,-238.9)))
	wilds.batch(land,fabric,items,70,false,0,flag)
