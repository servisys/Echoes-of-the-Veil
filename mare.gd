extends RefCounted

# "Il mare senza acqua", the region beyond the salt arch. Saverna took the sea
# away; those who turned round became salt. Here is the shore, with three
# ship's lanterns, the boatswain and a lighthouse. The town is in secca.gd,
# the hold and the last fight are in stiva.gd: each is a place of its own.
const Husk = preload("res://husk.gd")
const Ranks = preload("res://ranks.gd")
const Foley = preload("res://foley.gd")
const Scene = preload("res://mare_scena.gd")
const Look = preload("res://champion.gd")
const C := Scene.C
const PASS := Vector3(0,0,175)
const LAND := C+Scene.ARCH+Vector3(0,0,-1.5)
const FIRST := 8000
const BOSUN := 8900
const HELPER := 8910
const NEAR := 27.
const FORGET := 44.
const REST := 100.
# Who holds each lantern.
const CREWS := [[Husk.STATUE,Husk.STATUE,Husk.STATUE],[Husk.HARPOONER,Husk.STATUE,Husk.STATUE],[Husk.HARPOONER,Husk.HARPOONER,Husk.STATUE]]
const TALES := [
	"Prima lanterna • Un vento che sa di alghe","Seconda lanterna • In lontananza scricchiola uno scafo","Tre lanterne • Qualcuno trascina un’ancora sul sale"]
enum {CALL,LAMPS,DUEL,WAKE,TOWN,HOLD,HELM,CHOICE,DONE}
enum {SHORE,TOWNSHIP,ABOARD}
var step := CALL
var lit := 0
var tracked := true
var greeted := false
var clock := 0.
var inside := false
# The ground beyond the wrecks, see mare_vita.gd.
var wider = null
var rests := {}
var warned := 0.
var scene := Scene.new()
var tullio: Node3D
var town := preload("res://secca.gd").new()
var ship := preload("res://stiva.gd").new()
# What became of the sea, see stiva.gd.
var ending := 0
var stay := -1
# The line of a harpoon, and the hero at the end of it.
var haul := 0.
var hauler
var harpoon: ArrayMesh
var anchor: ArrayMesh

func store(data):
	for key in ["step","lit","tracked","greeted","ending"]:
		data.set_value("mare",key,get(key))
	town.store(data)
	ship.store(data)

func restore(data):
	var s = data.get_value("mare","step",0)
	step = clampi(s,0,DONE) if s is int else CALL
	var l = data.get_value("mare","lit",0)
	lit = clampi(l,0,7) if l is int else 0
	if step>LAMPS:
		lit = 7
	elif step==CALL:
		lit = 0
	elif lit==7:
		step = DUEL
	tracked = data.get_value("mare","tracked",true)==true
	greeted = data.get_value("mare","greeted",false)==true
	town.restore(data)
	ship.restore(data)
	var e = data.get_value("mare","ending",0)
	ending = clampi(e,0,3) if step==DONE and e is int else 0
	if step==DONE and not ending:
		step = CHOICE
	if step>TOWN:
		town.met = true
		town.asked = 7
		town.done = 7
	if step<HOLD:
		ship.glass = 0
	elif step>HOLD:
		ship.glass = 7
	elif ship.glass==7:
		step = HELM

# The shore, the town or the ship; -1 anywhere else.
static func place(at: Vector3) -> int:
	if absf(at.x)<84.:
		for i in 3:
			if absf(at.z-[-1700.,-2000.,-2300.][i])<80.:
				return i
	return -1

static func within(at: Vector3) -> bool:
	return place(at)>=0

# Where whoever falls gets up again.
func landing(at: Vector3) -> Vector3:
	return [LAND,town.C+town.Scene.ENTRY+Vector3(0,0,-1.5),ship.C+ship.Scene.ENTRY+Vector3(0,0,-1.5)][maxi(0,place(at))]

func open(g) -> bool:
	return g.salt.complete and g.land.road.tower.ending!=0 and not g.party

func count() -> int:
	return (lit&1)+((lit>>1)&1)+((lit>>2)&1)

func hold(target: Vector3) -> Vector3:
	match place(target):
		TOWNSHIP:
			return town.hold(target)
		ABOARD:
			return ship.C+ship.scene.hold(target-ship.C,ship.glass)
	var v := target-C
	v.y = 0.
	v.z = clampf(v.z,Scene.GATE.z+.6,Scene.ARCH.z+.4)
	if wider:
		# Along the pan or out on the new ground, then around what is solid.
		var pan := C+Vector3(clampf(v.x,-Scene.shore(v.z),Scene.shore(v.z)),0,v.z)
		v = wider.hold(target,pan)-C
	for i in scene.solid.size():
		var block: Vector3 = scene.solid[i]
		if ending==ship.RETURN and scene.standing.has(i):
			continue
		var away := Vector3(v.x-block.x,0,v.z-block.z)
		if away.length()<block.y:
			v = Vector3(block.x,0,block.z)+(away.normalized() if away.length()>.001 else Vector3.BACK)*block.y
	if not wider:
		var edge := Scene.shore(v.z)
		v.x = clampf(v.x,-edge,edge)
	return C+v

# ------------------------------------------------------------- the passage

func track(g):
	tracked = not tracked
	if tracked:
		g.quest.quiet(g)
	g.close()
	g.save()
	g.refresh()
	g.view()

func cross(g,out: bool):
	g.close()
	g.cancel_motion()
	clear(g)
	g.hero.position = LAND if out else PASS+Vector3.FORWARD*2.5
	g.yaw = 0.
	g.hero.rotation.y = 0.
	g.facing = Vector3.FORWARD
	if out and step==CALL:
		step = LAMPS
		g.path.renown += 1
		tracked = true
	Foley.play(g.land,"gush",-10.,.4)
	curtain(g)
	g.refresh()
	g.save()
	g.view()

# From one place of the chapter to the next.
func travel(g,to: Vector3,turn: float):
	g.close()
	g.cancel_motion()
	clear(g)
	g.hero.position = hold(to)
	g.yaw = turn
	g.hero.rotation.y = turn
	g.facing = Vector3.FORWARD.rotated(Vector3.UP,turn)
	Foley.play(g.land,"gush",-10.,.4)
	curtain(g)
	g.refresh()
	g.save()
	g.view()

# The other side is prepared behind a dark crossing.
func curtain(g):
	var night := ColorRect.new()
	night.color = Color("0a0b0d")
	night.mouse_filter = Control.MOUSE_FILTER_IGNORE
	night.set_anchors_preset(Control.PRESET_FULL_RECT)
	g.hud.add_child(night)
	var dawn := night.create_tween()
	dawn.tween_interval(.35)
	dawn.tween_property(night,"color:a",0.,.9)
	dawn.tween_callback(night.queue_free)

func clear(g):
	for key in g.foes.keys():
		if key>=FIRST:
			g.land.road.remove(g,key)
	rests.clear()
	town.fight = -1
	ship.clear(g)
	haul = 0.
	hauler = null

func fallback(g):
	clear(g)

# ---------------------------------------------------------------- fighting

# Places are given from the middle of the shore, or in the world.
func spot_of(at: Vector3) -> Vector3:
	return hold(at if within(at) else C+at)

func foe(g,key: int,kind: int,at: Vector3):
	var f = g.land.road.add(g,key,kind,spot_of(at))
	Ranks.fit(g,f,"mare")
	f.actor.rotation.y = PI
	match kind:
		Husk.STATUE:
			petrify(g,f)
		Husk.HARPOONER:
			wield(f,barb())
		Husk.BOATSWAIN:
			wield(f,anchor_mesh())
		Husk.HELM:
			wield(f,ship.rudder_mesh())
		Husk.REFLECTION:
			ship.immerse(g,f,true)
	return f

func wield(f,mesh: Mesh):
	for child in f.actor.look.weapon.get_children():
		child.free()
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.set_meta("shown",true)
	item.material_override = iron()
	f.actor.look.weapon.add_child(item)

static var rust: StandardMaterial3D
static func iron() -> StandardMaterial3D:
	if not rust:
		rust = StandardMaterial3D.new()
		rust.vertex_color_use_as_albedo = true
		rust.albedo_texture = preload("res://assets/characters/staff_color.webp")
		rust.uv1_triplanar = true
		rust.uv1_scale = Vector3.ONE*1.4
		rust.metallic = .45
		rust.roughness = .5
		rust.albedo_color = Color(1.7,1.7,1.75)
	return rust

# Weapons lie along +Y with the hand at the origin.
func barb() -> ArrayMesh:
	if not harpoon:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		Scene.beam_box(st,Vector3(0,-.7,0),Vector3(0,1.15,0),.05,.05,Color(.5,.38,.3))
		Scene.beam_box(st,Vector3(0,1.1,0),Vector3(0,1.72,0),.035,.035,Color(1.1,1.12,1.2))
		for side in [-1,1]:
			Scene.beam_box(st,Vector3(0,1.74,0),Vector3(side*.13,1.46,0),.035,.03,Color(1.1,1.12,1.2))
		for i in 4:
			Scene.beam_box(st,Vector3(0,-.1+i*.07,0),Vector3(.02,-.05+i*.07,0),.09,.09,Color(1.2,1.1,.9))
		st.generate_normals()
		harpoon = st.commit()
	return harpoon

func anchor_mesh() -> ArrayMesh:
	if not anchor:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var tone := Color(.62,.6,.62)
		Scene.beam_box(st,Vector3(0,-.55,0),Vector3(0,1.55,0),.1,.1,tone)
		Scene.beam_box(st,Vector3(0,-.32,-.42),Vector3(0,-.32,.42),.09,.09,Color(.5,.38,.3))
		for side in [-1.,1.]:
			var last := Vector3(0,1.55,0)
			for i in range(1,6):
				var a := i/5.*1.25
				var p := Vector3(side*sin(a)*.72,1.55-(1.-cos(a))*.72,0)
				Scene.beam_box(st,last,p,.12,.13,tone)
				last = p
			# The fluke.
			Scene.beam_box(st,last+Vector3(side*.1,-.18,0),last+Vector3(-side*.12,.16,0),.3,.06,tone*Color(1.2,1.2,1.2),Vector3.RIGHT)
		for i in 8:
			var a := TAU*i/8.
			var b := TAU*(i+1)/8.
			Scene.beam_box(st,Vector3(sin(a)*.14,-.7+cos(a)*.14,0),Vector3(sin(b)*.14,-.7+cos(b)*.14,0),.05,.05,tone)
		st.generate_normals()
		anchor = st.commit()
	return anchor

func petrify(g,f):
	var look = f.actor.look
	f.crust = true
	f.leash = 26.
	look.set_meta("ghost",true)
	var plain := {}
	for mesh: MeshInstance3D in look.find_children("*","MeshInstance3D",true,false):
		plain[mesh] = mesh.material_override
		mesh.material_override = Scene.crust_of()
	look.set_meta("plain",plain)
	f.actor.pose(.4+fmod(f.idle,1.),0.,0.,0.,0.)

# The salt comes off and what was inside wakes up angry.
func shatter(g,f):
	f.crust = false
	f.haste = 1.35
	f.alert = true
	f.wait = .7
	f.root = maxf(f.root,.5)
	var look = f.actor.look
	look.remove_meta("ghost")
	var plain: Dictionary = look.get_meta("plain")
	for mesh in plain:
		if is_instance_valid(mesh):
			mesh.material_override = plain[mesh]
	look.remove_meta("plain")
	burst(g,f.actor.position)

func burst(g,at: Vector3):
	for i in 3:
		g.heft.spray(g.land,at+Vector3.UP*(.5+.55*i),Vector3(sin(i*2.1),.5,cos(i*2.1)),Color("dfe8ee"),true)
	Foley.at(g.land,at,"sever",-4.,1.5)

# What the hero has in front does not move. Whatever is behind does, even if
# the camera, further back, can see it coming.
func watched(g,at: Vector3) -> bool:
	var ahead := Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
	var way: Vector3 = (at-g.hero.position).slide(Vector3.UP)+ahead*.6
	return way.length()<34. and ahead.dot(way.normalized())>.22

# Salt turns the blade. Echo, a finishing blow or an answer breaks it.
func struck(g,z: int,special: bool,payload: Dictionary,damage: int) -> int:
	# Statues also stand in the salt lands: see branco.gd.
	var foe_ = g.foes.get(z)
	if z<FIRST and not (foe_ is Husk and foe_.crust):
		return damage
	if not foe_.crust:
		return ship.struck(g,z,special,damage)
	if special or payload.finisher or payload.get("counter",false):
		shatter(g,g.foes[z])
		return maxi(1,damage/2)
	if warned<=0.:
		warned = 6.
		g.say("Crosta di sale • Le tue due abilità principali la spezzano")
	return maxi(1,damage/5)

func hurl(g,f):
	if f.kind==Husk.HELM:
		jet(g,f)
		return
	var hand: Vector3 = f.actor.position+Vector3.UP*1.35
	var tip: Vector3 = f.actor.position+Vector3(f.cut.x,0,f.cut.y)*f.radius+Vector3.UP*.9
	var hit: bool = f.contains(g.hero.position)
	if hit:
		tip = g.hero.position+Vector3.UP*1.1
	var line := Node3D.new()
	g.land.add_child(line)
	line.position = hand
	line.look_at(tip,Vector3.UP)
	var iron_head := MeshInstance3D.new()
	iron_head.mesh = barb()
	iron_head.material_override = iron()
	iron_head.rotation.x = -PI/2.
	line.add_child(iron_head)
	var rope := MeshInstance3D.new()
	var cord := BoxMesh.new()
	cord.size = Vector3(.03,.03,1.)
	rope.mesh = cord
	rope.material_override = hemp_cord()
	line.add_child(rope)
	var stretch := func(d: float):
		iron_head.position.z = -maxf(0.,d-1.7)
		rope.position.z = -d*.5
		rope.scale.z = maxf(.05,d)
	var far := hand.distance_to(tip)
	var tween := line.create_tween()
	tween.tween_method(stretch,.4 if not hit else far*.8,far,.09)
	tween.tween_interval(.06)
	tween.tween_method(stretch,far,1.2,.34)
	tween.tween_callback(line.queue_free)
	Foley.at(g.land,hand,"gush",-9.,1.8)

# A blade of water that runs along the line.
func jet(g,f):
	for i in 6:
		var at: Vector3 = f.actor.position+Vector3(f.cut.x,0,f.cut.y)*(1.5+i*1.9)
		g.heft.spray(g.land,at+Vector3.UP*.25,Vector3(f.cut.x,1.1,f.cut.y),Color("bff7ea"),i%2==0)
	Foley.at(g.land,f.actor.position,"gush",-4.,1.15)

static var hemp: StandardMaterial3D
static func hemp_cord() -> StandardMaterial3D:
	if not hemp:
		hemp = StandardMaterial3D.new()
		hemp.albedo_color = Color("b8a582")
	return hemp

# Called by the harpooner when the point goes in.
func hook(f):
	if f.kind==Husk.HELM:
		return
	haul = .45
	hauler = f

func drag(g,dt: float):
	if haul<=0.:
		return
	haul -= dt
	if hauler==null or not is_instance_valid(hauler.actor) or g.rush>0. or g.jump>0. or g.roll>0.:
		haul = 0.
		hauler = null
		return
	var way: Vector3 = (hauler.actor.position-g.hero.position).slide(Vector3.UP)
	if way.length()<=2.2:
		haul = 0.
		return
	g.hero.position = hold(g.hero.position+way.normalized()*minf(way.length()-2.2,18.*dt))

func tick(g,dt: float):
	var now: bool = within(g.hero.position) and not g.descent.level
	var here := place(g.hero.position) if now else -1
	if now!=inside or here!=stay:
		inside = now
		stay = here
		show(g)
	if not inside:
		return
	clock += dt
	warned = maxf(0.,warned-dt)
	air(g)
	town.tick(g,dt,here==TOWNSHIP)
	ship.tick(g,dt,here==ABOARD)
	if here!=SHORE:
		if not g.spirit:
			drag(g,dt)
		return
	# The tide of the last ending comes and goes.
	if ending==ship.SHARE:
		scene.tide.position.y = .01+.075*sin(clock*.21)
	scene.beam.rotation.y = clock*.55
	attend(g,dt)
	if g.spirit:
		return
	drag(g,dt)
	for key in rests:
		rests[key] -= dt
	for i in 3:
		var gap: float = g.hero.position.distance_to(C+Scene.LAMPS[i])
		for j in 3:
			var key := FIRST+i*10+j
			if ending==ship.RETURN and CREWS[i][j]==Husk.STATUE or town.fight>=0:
				continue
			if g.foes.has(key):
				if gap>FORGET and not g.foes[key].alert:
					g.land.road.remove(g,key)
			elif gap<NEAR and rests.get(key,0.)<=0. and (gap>16. or not rests.has(key)):
				rests.erase(key)
				var a := TAU*j/3.+i*1.3+.5
				foe(g,key,CREWS[i][j],Scene.LAMPS[i]+Vector3(sin(a),0,cos(a))*(3.4 if CREWS[i][j]==Husk.STATUE else 4.6))
	if step==DUEL:
		var gap: float = g.hero.position.distance_to(C+Scene.ARENA)
		if not g.foes.has(BOSUN):
			if gap<15.:
				var b = foe(g,BOSUN,Husk.BOATSWAIN,Scene.ARENA+Vector3(0,0,-5.))
				b.alert = true
				b.wait = 1.5
				Foley.play(g.land,"bell",-3.,.45)
				g.say("Nostromo • «La Nocchiera non ha dato il permesso di sbarcare.»")
		else:
			var b = g.foes[BOSUN]
			if not b.called and g.remaining[BOSUN]<=b.vital/2:
				b.called = true
				b.slack = .9
				g.say("Nostromo • «In piedi, zavorra!»   Non dare le spalle al sale")
				for i in 3:
					var a := TAU*i/3.+.6
					var s = foe(g,HELPER+i,Husk.STATUE,g.hero.position-C+Vector3(sin(a),0,cos(a))*7.)
					s.alert = true
					burst(g,s.actor.position)

# Called once for each fallen enemy of the sea.
func fell(g,key: int,at: Vector3) -> bool:
	if key<FIRST:
		return false
	if key>=ship.FIRST and key<BOSUN:
		ship.fell(g,key,at)
	elif key>=town.REFLECTED and key<BOSUN:
		town.fell(g,key,at)
	elif key==BOSUN:
		step = WAKE
		g.path.renown += 3
		g.heal(100)
		g.say("Nostromo • «Ditele… che ho tenuto la posizione.»   Fama +3")
		g.land.road.spoils(g,at,2,1.,35)
		for j in 3:
			if g.foes.has(HELPER+j):
				burst(g,g.foes[HELPER+j].actor.position)
				g.land.road.remove(g,HELPER+j)
	elif key<BOSUN:
		rests[key] = REST
		var i := (key-FIRST)/10
		if not lit&(1<<i) and not guarded(g,i):
			g.say("La lanterna è libera • Accendila")
		g.land.road.spoils(g,at,0,g.loot.CHANCE,2+randi()%5)
	g.refresh()
	g.save()
	return true

# ----------------------------------------------------------------- talking

func guarded(g,i: int) -> bool:
	for j in 3:
		var key := FIRST+i*10+j
		if g.foes.has(key) or not rests.has(key):
			return true
	return false

func lamp_near(g) -> int:
	if step==LAMPS:
		for i in 3:
			if not lit&(1<<i) and g.near(C+Scene.LAMPS[i],2.8):
				return i
	return -1

func verb(g) -> String:
	if g.spirit or not open(g):
		return ""
	if not within(g.hero.position):
		return "Oltrepassa" if g.near(PASS,3.) else ""
	match place(g.hero.position):
		TOWNSHIP:
			return town.verb(g)
		ABOARD:
			return ship.verb(g)
	if g.near(LAND,2.4):
		return "Torna"
	if town.shore_verb(g):
		return town.shore_verb(g)
	if lamp_near(g)>=0:
		return "Accendi"
	if g.near(C+Scene.TULLIO,2.8):
		return "Parla"
	if g.near(C+Scene.FOOT,2.8) and step==WAKE:
		return "Accendi"
	if g.near(C+Scene.GATE,3.4):
		return "Entra" if step>=TOWN else "Bussa"
	return ""

func interact(g,alt: bool) -> bool:
	if alt or verb(g)=="":
		return false
	if not within(g.hero.position):
		if step==CALL:
			g.land.road.sheet(g,"L’ARCO DEL SALE","Da questa parte l’arco finisce contro la roccia. Lo sai, ci hai già appoggiato la mano.\n\nAdesso dall’altra parte c’è vento. Sa di alghe e di legno vecchio, e porta un cigolio lungo, come di tante navi all’ancora.\n\nÈ da qui che passarono quelli di Valbruma, la notte della campana.",[["Attraversa l’arco",cross.bind(g,true)],["Non ancora",g.close]])
		else:
			cross(g,true)
		return true
	match place(g.hero.position):
		TOWNSHIP:
			town.interact(g)
			return true
		ABOARD:
			ship.interact(g)
			return true
	if g.near(LAND,2.4):
		cross(g,false)
		return true
	if town.shore_verb(g):
		town.shore_act(g)
		return true
	var i := lamp_near(g)
	if i>=0:
		kindle(g,i)
	elif g.near(C+Scene.TULLIO,2.8):
		talk(g)
	elif g.near(C+Scene.FOOT,2.8):
		g.land.road.sheet(g,"IL FARO","La porta è gonfia di sale. Dentro, centododici gradini e uno specchio coperto da un lenzuolo.\n\nQuando togli il lenzuolo, la fiamma delle tre lanterne è già lì, piccola, riflessa tre volte.",[["Accendi il faro",wake.bind(g)],["Scendi",g.close]])
	else:
		knock(g)
	return true

func kindle(g,i: int):
	if guarded(g,i):
		g.say("Qualcuno veglia ancora su questa lanterna")
		return
	lit |= 1<<i
	Foley.play(g.land,"bell",0.,[.8,.9,1.][count()-1])
	g.impact.sparks(g.land,C+Scene.LAMPS[i]+Vector3.UP*2.6,Color("ffb060"))
	g.say(TALES[count()-1])
	if lit==7:
		step = DUEL
		g.path.renown += 1

func wake(g):
	g.close()
	step = TOWN
	g.path.renown += 4
	g.satchel.coins = mini(9999,g.satchel.coins+50)
	Foley.play(g.land,"bell",3.,.6)
	g.impact.play(g.land,2)
	g.refresh()
	g.save()
	g.view()
	g.land.road.sheet(g,"LUCE","Il fascio gira una volta sola sul mare vuoto, piano, come chi si guarda intorno dopo tanto tempo.\n\nE dal fondo, oltre le due navi che chiudono la riva, rispondono. Una finestra. Poi cinque. Poi una campanella, stonata, felice.\n\nPiù lontano, dove non dovrebbe esserci niente, si accende una luce verde. Quella non è contenta.\n\nFama +4   •   50 corone",[["Continua",g.close]])

func knock(g):
	var inward := travel.bind(g,town.C+town.Scene.ENTRY+Vector3(0,0,-1.),0.)
	if step<TOWN:
		g.land.road.sheet(g,"SECCA","Batti sul legno. Dall’altra parte qualcuno smette di parlare.\n\n«Luce spenta, porta chiusa. È la regola.»",[["Riprendi il cammino",g.close]])
	elif town.met:
		inward.call()
	else:
		g.land.road.sheet(g,"SECCA","«Chi è?»\n\n«Quello del faro», risponde un’altra voce prima di te.\n\nSilenzio. Un chiavistello, poi un altro, poi il rumore di molta gente che spinge una porta incrostata di sale.\n\nSi apre di una spanna. Ne esce odore di pane, e una mano che ti tira dentro.",[["Entra a Secca",inward],["Non ancora",g.close]])

func talk(g):
	var leave := [["Riprendi il cammino",g.close]]
	if step==DONE:
		g.land.road.sheet(g,"TULLIO",["",
			"Ha i calzoni arrotolati e i piedi a mollo. Piange, o forse è uno spruzzo.\n\n«Ventisei anni. Stanotte passa una barca, lo sento. E il faro c’è.»",
			"«La luce verde adesso è gialla. Le ho fatto due lampi, per educazione. Ha risposto.»\n\n«Il mare non c’è. Però adesso so dov’è, ed è un’altra cosa.»",
			"«Alta alle sei, bassa alle sei. O quasi.» Ti mostra i segni sul muro, a decine. «È in ritardo. Il mare è in ritardo! Hai idea di quanto ho aspettato di poterlo dire?»"][ending],leave)
		return
	if step>=TOWN:
		g.land.road.sheet(g,"TULLIO","Non ti guarda. Guarda il faro.\n\n«Ventisei anni a pulire uno specchio che non serviva a nessuno. Mia moglie diceva: Tullio, è un mobile.»\n\n«La luce verde laggiù è la nave di Saverna. Adesso sa che ci sei. Mi dispiace. Però che bella luce, eh?»",leave)
		return
	if step==WAKE:
		g.land.road.sheet(g,"TULLIO","«Il Nostromo è caduto? Allora vai tu, al faro. Io ho le ginocchia di un guardiano di faro.»\n\n«La porta è ai piedi della torre. Togli il lenzuolo dallo specchio. Il resto lo sa fare da sola.»",leave)
		return
	if greeted:
		g.land.road.sheet(g,"TULLIO","«Le statue si muovono quando nessuno le guarda. Tienile davanti. Il sale teme la voce: usa Eco, e poi la lama.»\n\n«Gli arpionieri tirano dritto. Un passo di lato e l’arpione è di chi lo lancia.»",leave)
		return
	greeted = true
	var news: String = ["","«La campana l’hai rotta tu? Qui si è sentito. Da allora il mare parla nel sonno. Dice nomi.»","«Ci siamo già visti? No. Eppure mi viene da ringraziarti, e non so di che cosa.»","«Una notte sono arrivate delle voci. Dicevano che qualcuno aveva messo d’accordo i vivi e i morti. Sei tu? Ti facevo più alto.»"][g.land.road.tower.ending]
	g.land.road.sheet(g,"TULLIO","Un uomo cuce una rete seduto sotto una barca rovesciata. Il mare più vicino, a quanto vedi, non c’è.\n\n"+news+"\n\n«Io sono Tullio, guardiano del faro. Il mare se l’è preso Saverna, la Nocchiera. Lo rivoleva pieno dei suoi marinai. È venuto via vuoto.»\n\n«Chi scappava e si è voltato, è rimasto lì. Di sale. Non dare loro le spalle.»\n\n«Se riaccendi le tre lanterne di via, il faro riparte. E a Secca sapranno che qualcuno è arrivato.»",leave)

# ---------------------------------------------------------------- guidance

func guiding(g) -> bool:
	return not g.spirit and open(g) and (within(g.hero.position) and not (step==DONE and g.vite.leading(g)) or tracked and step<DONE)

func target(g) -> Vector3:
	if not within(g.hero.position):
		return PASS
	match place(g.hero.position):
		TOWNSHIP:
			return town.target(g) if step==TOWN else town.C+(town.Scene.ENTRY if step==DONE else town.Scene.QUAY)
		ABOARD:
			return ship.target(g)
	var best := 16.
	var spot := Vector3.ZERO
	for key in g.foes:
		var gap: float = g.hero.position.distance_to(g.foes[key].actor.position)
		if key>=FIRST and gap<best and (g.foes[key].alert or step==LAMPS):
			best = gap
			spot = g.foes[key].actor.position
	if spot!=Vector3.ZERO:
		return spot
	if step==TOWN:
		return town.target(g)
	return C+Scene.GATE if step in [HOLD,HELM,CHOICE] else aim(g)

# Where the chapter takes place, wherever the hero is: the map asks as well.
func aim(g) -> Vector3:
	match step:
		LAMPS:
			if not greeted:
				return C+Scene.TULLIO
			var best := INF
			var spot := Vector3.ZERO
			for i in 3:
				var gap: float = g.hero.position.distance_to(C+Scene.LAMPS[i])
				if not lit&(1<<i) and gap<best:
					best = gap
					spot = C+Scene.LAMPS[i]
			return spot
		DUEL:
			return C+Scene.ARENA
		WAKE:
			return C+Scene.FOOT
		TOWN:
			var goal: Vector3 = town.target(g,true)
			return town.target(g,false) if goal==town.C+town.Scene.ENTRY else goal
		HOLD,HELM,CHOICE:
			return ship.target(g) if place(g.hero.position)==ABOARD else ship.C+ship.Scene.HEART
	return LAND

func guide(g,q):
	var chapter := "Il mare senza acqua"
	var goal := target(g)
	if not within(g.hero.position):
		return q.step(g,chapter,PASS,3.,"Raggiungi l’arco in fondo al Passo del Sale","F Oltrepassa l’arco",[KEY_E],"Sotto l’arco del Sale adesso passa il vento. Dall’altra parte c’è il mare che gli abitanti di Valbruma cercavano di raggiungere.")
	var combat = preload("res://combat_guide.gd")
	match place(g.hero.position):
		TOWNSHIP:
			if step==TOWN:
				return town.guide(g,q)
			if step==DONE:
				return q.step(g,chapter,goal,2.2,"La porta di Secca dà sulla riva","F Esci",[KEY_E],ship.ENDINGS[ending]+".")
			return q.step(g,"La nave di Saverna",goal,2.5,"Raggiungi la scala in fondo alla strada","F Sali sulla nave",[KEY_E],"Orsola ti lascia passare. In cima, la luce verde.")
		ABOARD:
			return ship.guide(g,q)
	var i := lamp_near(g)
	if i>=0 and not guarded(g,i):
		return q.step(g,"Lanterne di via • %d/3"%count(),C+Scene.LAMPS[i],2.8,"","F Accendi la lanterna",[KEY_E],"Tre lanterne segnavano la rotta per il faro.")
	match step:
		LAMPS:
			if not greeted and goal==C+Scene.TULLIO:
				return q.step(g,chapter,goal,2.8,"Raggiungi l’uomo accanto al fuoco","F Parla",[KEY_E],"Qualcuno vive sotto una barca rovesciata, vicino all’arco.")
			return combat.describe(q,g,"Lanterne di via • %d/3"%count(),goal,"Libera una lanterna e accendila","Le statue camminano quando dai loro le spalle: tienile davanti a te. Le tue due abilità principali spezzano la crosta. L’arpione arriva dritto: un passo di lato.")
		DUEL:
			return combat.describe(q,g,"Il Nostromo",goal,"Segui il rumore dell’ancora, vicino al faro","Ancora intorno a sé, arpione, onda ad anello, colpo a terra: sempre in quest’ordine. A metà vita sveglia le statue. Non dare loro le spalle.")
		WAKE:
			return q.step(g,"Il faro",goal,2.8,"Raggiungi la porta del faro","F Accendi il faro",[KEY_E],"Le tre lanterne bruciano e il Nostromo è caduto. Manca solo la luce grande.")
		TOWN:
			return town.guide(g,q)
	if combat.focus(g):
		return combat.describe(q,g,chapter,goal,"","")
	if step<DONE:
		return q.step(g,chapter,goal,3.2,"Torna alla porta di Secca","F Entra",[KEY_E],"La nave di Saverna è in fondo alla strada di Secca.")
	return q.step(g,chapter,LAND,2.4,"L’arco riporta al Passo del Sale","F Torna al Passo",[KEY_E],ship.ENDINGS[ending]+". Il tuo dono: "+ship.GIFT_TEXT[ending]+".")

func journal(_g) -> String:
	return ["Sotto l’arco del Sale adesso passa il vento.","Tre lanterne di via da riaccendere • %d/3"%count(),"Il Nostromo aspetta vicino al faro.","Il faro si può accendere.","Secca ha aperto la porta • Incarichi %d/3"%town.bits(town.done),"La stiva di Saverna • Specchi %d/3"%town.bits(ship.glass),"Saverna aspetta in fondo alla nave.","Saverna è in ginocchio. Il mare aspetta la tua scelta.",ship.ENDINGS[ending]+" • Dono: "+ship.GIFT_TEXT[ending]][step]

# ---------------------------------------------------------------- the place

func build(land):
	scene.build(land)

func plant(land,wilds,grain):
	scene.plant(land,wilds,grain)
	town.scene.plant(land,scene,grain)
	town.shore(scene,land)
	ship.scene.plant(land,scene,grain)

func populate(g):
	tullio = g.land.figure(C+Scene.TULLIO,"4a4038","ffb060")
	tullio.look = Look.attach(tullio,"ferry",Color(.82,.86,.95),"",Color(1.6,1.6,1.65))
	tullio.rotation.y = PI
	# A harpoon he took from someone, with its line. It also makes the browser
	# prepare that iron behind the dark crossing.
	var trophy := MeshInstance3D.new()
	trophy.mesh = barb()
	trophy.material_override = iron()
	scene.stage.add_child(trophy)
	trophy.position = Scene.TULLIO+Vector3(1.1,1.35,-1.9)
	trophy.rotation = Vector3(PI-.16,.4,.1)
	for i in 5:
		var coil := MeshInstance3D.new()
		var ring := TorusMesh.new()
		ring.inner_radius = .17+.015*(i%2)
		ring.outer_radius = .21+.015*(i%2)
		ring.rings = 14
		ring.ring_segments = 5
		coil.mesh = ring
		coil.material_override = hemp_cord()
		scene.stage.add_child(coil)
		coil.position = Scene.TULLIO+Vector3(1.45,.05+i*.045,-1.75)
	town.label(tullio,"Tullio")

func attend(g,dt: float):
	if not tullio:
		return
	tullio.visible = not g.spirit
	var way: Vector3 = g.hero.position-tullio.position
	var gap := way.length()
	if gap>26.:
		return
	if gap<7. and gap>.3:
		tullio.rotation.y = lerp_angle(tullio.rotation.y,atan2(-way.x,-way.z),1.-exp(-dt*2.4))
	tullio.look.play("Talk" if gap<3.4 else "Wait",.45)
	tullio.look.player.advance(dt)

func show(g):
	scene.stage.visible = stay==SHORE
	town.scene.stage.visible = stay==TOWNSHIP
	ship.scene.stage.visible = stay==ABOARD
	for id in ["Keep","KeepLights","AshGround","AshRoad"]:
		g.land.get_node(id).visible = not inside
	for peak in g.land.peaks:
		peak.visible = not inside
	if inside:
		if stay==SHORE and not tullio:
			populate(g)
		elif stay==TOWNSHIP and town.actors.is_empty():
			town.populate(g)
		elif stay==ABOARD:
			ship.populate(g)
		air(g)
	else:
		clear(g)
		preload("res://approdo.gd").open_up(g.land,Vector2.ZERO,scene.shore_paint)
		g.land.atmosphere.fog_density = g.land.HAZE
		g.land.atmosphere.ambient_light_energy = g.land.FILL_FORCE
		if not g.spirit:
			g.land.road.tower.air(g)

func air(g):
	var a: Environment = g.land.atmosphere
	a.fog_density = [.014,.012,.022][stay]
	a.fog_light_color = Color("2a7480") if g.spirit else Color(["5d6468","50525a","12322f"][stay])
	a.ambient_light_energy = g.land.FILL_FORCE
	a.ambient_light_color = Color(["a9b6c2","b9b2ac","7fb0a6"][stay])
	if stay==SHORE and wider and not g.spirit:
		g.vite.called("mare").shade(a,scene.shore_paint)
	elif stay==TOWNSHIP and town.wider and not g.spirit:
		g.vite.called("secca").shade(a,scene.shore_paint)
	else:
		preload("res://approdo.gd").open_up(g.land,Vector2.ZERO,scene.shore_paint)

func refresh(g):
	for i in 3:
		scene.flames[i].visible = (lit>>i)&1==1
	scene.beacon.visible = step>=TOWN
	for many in scene.crowd:
		many.visible = ending!=ship.RETURN
	scene.tide.visible = ending in [ship.RETURN,ship.SHARE]
	scene.tide.position.y = .13 if ending==ship.RETURN else .02
	town.scene.signal_light.visible = ending==0
	town.refresh()
	ship.refresh(g)
	if within(g.hero.position) and inside:
		show(g)

# A trial may start further into the chapter.
func rehearse(g,part: String):
	lit = 7
	greeted = true
	step = TOWN
	g.path.renown += 10
	if part=="stiva":
		town.met = true
		town.asked = 7
		town.done = 7
		town.pages = 7
		town.berto = 1
		step = HOLD
	g.hero.position = landing(town.C if part=="secca" else ship.C)
	g.yaw = 0.
	g.hero.rotation.y = 0.
	g.facing = Vector3.FORWARD
