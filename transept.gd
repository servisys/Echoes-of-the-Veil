extends RefCounted

const Halls = preload("res://descent.gd")
const Hearth = preload("res://hearth.gd")

const WEST := -51
const EAST := -52
const EXIT := Vector3(0,0,-12)
const ROOMS := [Rect2(-4,-4,8,11),Rect2(-8,-2,4,4),Rect2(4,-2,4,4),
	Rect2(-18,-5,10,10),Rect2(8,-5,10,10),Rect2(-2,-10,4,6),Rect2(-4,-15,8,5)]
var locks := {}
var grille: Node3D

func inside(p: Vector3) -> bool:
	if not locks.is_empty() and p.z< -4. and absf(p.x)<=2.:
		return false
	for slab in ROOMS:
		if slab.has_point(Vector2(p.x,p.z)):
			return true
	return false

func walk(p: Vector3,delta: Vector3) -> Vector3:
	for step in [Vector3.RIGHT*delta.x,Vector3.BACK*delta.z]:
		if inside(p+step):
			p += step
	return p

func target(g) -> Vector3:
	var center: Vector3 = g.descent.CENTER
	var p: Vector3 = g.hero.position-center
	if g.foes.is_empty():
		if p.z<= -4.:
			return center+EXIT
		if absf(p.x)>1.65 or p.z>2.:
			if absf(p.x)>=8. and absf(p.z)>1.7:
				return center+Vector3(signf(p.x)*12,0,0)
			return center
		return center+EXIT
	var key := WEST if g.foes.has(WEST) and (p.x<=0 or not g.foes.has(EAST)) else EAST
	if absf(p.z)>1.7 and absf(p.x)<8.:
		return center
	if absf(p.z)>1.7 and ((key==EAST and p.x<0) or (key==WEST and p.x>0)):
		return center+Vector3(signf(p.x)*12,0,0)
	return g.foes[key].actor.position

func guide(g):
	var goal := target(g)
	if g.foes.is_empty():
		return g.quest.step(g,"Transetto",goal,2. if goal==g.descent.CENTER+EXIT else -1.,"Segui il ponte a nord","T Entra nella Meridiana",[KEY_E],"I due sigilli si sono spezzati. Il passaggio è aperto.")
	return preload("res://combat_guide.gd").describe(g.quest,g,"Transetto",goal,"Spezza i sigilli laterali • %d/2"%(2-g.foes.size()),"Sconfiggi i custodi nelle due cappelle, in qualsiasi ordine. Il ponte a nord conduce alla Falciatrice.")

func unlock(g,key):
	locks[key].queue_free()
	locks.erase(key)
	g.chime()
	if locks.is_empty():
		grille.queue_free()
		g.heal(25)
		g.say("Ponte aperto • +25 vita")
	else:
		g.say("Un sigillo infranto • Raggiungi l’altra cappella")

func build(land,room,stone):
	locks.clear()
	for slab in ROOMS:
		var c: Vector2 = slab.get_center()
		land.shape(room,Vector3(c.x,-2,c.y),Vector3(slab.size.x,4,slab.size.y),"393037").material_override = stone
	Halls.abyss(land,room,ROOMS)
	grille = Node3D.new()
	room.add_child(grille)
	for i in 12:
		land.shape(grille,Vector3((i-5.5)*.34,1.42,-4.),Vector3(.13,2.95,.14),"353038",1)
	for y in [.35,2.25]:
		land.shape(grille,Vector3(0,y,-4.),Vector3(4.,.14,.2),"9a7554")
	for side in [-1,1]:
		var color := "ffcb78" if side<0 else "79fff1"
		var lock := Node3D.new()
		room.add_child(lock)
		locks[WEST if side<0 else EAST] = lock
		for a in [0.,PI/4]:
			land.shape(lock,Vector3(side*.92,1.38,-3.82),Vector3(1.,1.,.12),"9a7554").rotation.z = a
		land.shape(lock,Vector3(side*.92,1.38,-3.72),Vector3(.8,.8,.15),"241a2c").rotation.z = PI/4
		land.shape(lock,Vector3(side*.92,1.38,-3.59),Vector3(.25,.55,.18),color,"stone")
		for x in [2.25,8.,17.6]:
			var z := -4. if x<4. else -4.8
			pillar(land,room,Vector3(side*x,0,z),color)
		for j in 5:
			var at := Vector3(side*(8.9+j*2.),1.8,-5.24)
			land.shape(room,at,Vector3(2.,4.4,.74),"282534").material_override = stone
			if side<0:
				Halls.banner(land,room,at+Vector3.BACK*.55,Vector2(1.3,3.7))
			else:
				land.shape(room,at+Vector3.BACK*.42,Vector3(1.2,4.23,.05),color)
			land.shape(room,at+Vector3(.88,.12,.58),Vector3(.34,4.1,.5),"625c68",1)
			land.shape(room,Vector3(17.92*side,.22,j*2.-4.),Vector3(.48,.74,1.95),"454256")
		for i in 6:
			for z in [-2.,2.]:
				var marker := Vector3(side*(3.92+.83*i),.18,z)
				land.shape(room,marker,Vector3(.26,.64,.26),"5a5868",1)
				land.shape(room,marker+Vector3.UP*.35,Vector3(.34,.1,.34),"353038",1.3)
				Hearth.flame(room,marker+Vector3.UP*.38,Vector2(.3,.62),"warm" if side<0 else "cold",true)
			land.shape(room,Vector3(side*(1.15+i*.9),.012,0),Vector3(.36,.02,.08),color).rotation.y = side*.73
			land.shape(room,Vector3(side*1.95,.13,-4.5-i),Vector3(.28,.65,.95),"454256")
		pillar(land,room,Vector3(side*1.7,0,-13.),"ff554d")
		land.shape(room,Vector3(side*1.7,3.25,-13),Vector3(.42,3.2,.7),"9a7554").rotation.z = side*.76
	land.shape(room,Vector3(0,.01,-12.),Vector3(3.2,.04,.32),"ff554d")
	light(room,Vector3(0,2.3,-12.),"ff554d")
	light(room,Vector3(0,3,-6),"bb9ddb")
	for side in [-1,1]:
		var color := "ffcb78" if side<0 else "79fff1"
		for x in [0,6,13]:
			light(room,Vector3(side*x,3,0),color)
	land.scenery.settle(room)
	land.scenery.settle(grille,false)

func pillar(land,room,at,color):
	land.shape(room,at+Vector3.UP*1.55,Vector3(.64,3.2,.64),"74707e",1)
	for y in [.18,.52,2.74,3.]:
		land.shape(room,at+Vector3.UP*y,Vector3(.86,.21,.86),"625c68",1)
	land.shape(room,at+Vector3(0,1.64,.35),Vector3(.12,1.5,.1),color)

func light(room,at,color):
	var lamp := OmniLight3D.new()
	room.add_child(lamp)
	lamp.position = at
	lamp.light_color = Color(color)
	lamp.light_energy = 5.
	lamp.omni_range = 9.
