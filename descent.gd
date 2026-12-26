extends RefCounted

const CENTER := Vector3(-1600,0,0)
const GATE := CENTER+Vector3(0,0,-7)
const NAMES := ["Ossario delle Ceneri","Trono del Sangue","Meridiana nera","Via delle urne","Transetto dei sigilli"]
const CROSSING := 5
var crossing := preload("res://transept.gd").new()
const TRAIL := 4
var trail := preload("res://urns.gd").new()
const HEALTH := {-51:320,-52:285,-5:136,-16:115,-30:720,-40:960}
const TITLES := {-51:"Boia votivo",-52:"Veglia di gelo",-5:"Segugio di cenere",-16:"Cantora cieca",-30:"Re delle spine",-40:"Falciatrice"}
var level := 0
var completed := 0
var invoked := false
var king
var prison: Node3D
var room: Node3D
var origin: Vector3
var yaw: float
var prior_zoom: float
var outside := {}
var survivors := {}
var lamps := []
var bays := []
var portcullis: Node3D
var threshold: MeshInstance3D

func enter(g,index: int):
	if level or g.raid.on() or index<1 or index>TRAIL or (index==TRAIL and completed<1) or (index!=TRAIL and index>completed+1) or not g.satchel.safe(g) or g.chorus.remaining>0:
		return
	g.land.road.clear(g)
	origin = g.hero.position
	yaw = g.yaw
	prior_zoom = g.combat_zoom
	outside = g.foes
	survivors = g.remaining
	for f in outside.values():
		f.actor.hide()
		f.clear_ground(false)
	start(g,index)

func reset(g):
	g.close()
	g.reset_touch()
	g.cancel_motion()
	g.impact.clear()
	g.combo = 0
	g.riposte = 0.
	g.resonance = 0.
	g.guard = 0.
	g.chain_left = 0.
	if level:
		if level==CROSSING:
			crossing.locks.clear()
			crossing.grille = null
		invoked = false
		if king:
			king.actor.queue_free()
			king = null
			prison = null
		for f in g.foes.values():
			f.clear_ground(false)
			f.actor.queue_free()
		room.queue_free()
		lamps.clear()
		bays.clear()

func start(g,index: int):
	reset(g)
	level = index
	g.hero.position = CENTER+Vector3.BACK*5.
	g.hero.rotation.y = 0.
	g.facing = Vector3.FORWARD
	g.yaw = 0.
	g.foes = {}
	g.remaining = {}
	build(g.land)
	if level==CROSSING:
		trail.blessing = 0
		summon(g,crossing.WEST,Vector3(-13,0,0))
		summon(g,crossing.EAST,Vector3(13,0,0))
		g.say("Transetto • Libera entrambe le cappelle")
		g.view()
		g.save()
		return
	if level==TRAIL:
		g.say("Via delle urne • Scegli un fuoco")
		g.view()
		g.save()
		return
	for key in ([-5,-16] if level==1 else ([-30] if level==2 else [-40])):
		summon(g,key,Vector3(-3 if key==-5 else (3 if key==-16 else 0),0,-1 if key==-5 else -3))
	g.say(NAMES[level-1]+" • Schiva all’ultimo per contrattaccare")
	g.view()
	g.save()

func summon(g,key: int,at: Vector3):
	var f = preload("res://guardian.gd").new(g.land,key,true)
	g.foes[key] = f
	g.remaining[key] = HEALTH[key]
	f.actor.position = CENTER+at
	f.wait = .32 if key==-5 else .9
	if key in [crossing.WEST,crossing.EAST]:
		f.dress_warden(g.land,CENTER)
	elif key==-40:
		f.dress_reaper(g.land)
	elif key==-30:
		preload("res://kit_visual.gd").dress(f.actor,1,false)
		for i in 9:
			var a := i*TAU/9
			g.land.shape(f.halo,Vector3(.34*sin(a),.44,.34*cos(a)-.28),Vector3(.14,.79,.14),"971e28",0).rotation.z = -.4*sin(a)

# Remove the king from target selection until both shadows are defeated.
func bind_king(g):
	if level!=2 or invoked:
		return
	invoked = true
	king = g.foes[-30]
	king.stagger()
	king.actor.position = CENTER
	king.actor.pose(0.,0.,0.,0.,0.)
	g.foes.erase(-30)
	g.remaining.erase(-30)
	prison = Node3D.new()
	room.add_child(prison)
	for i in 12:
		var a := i*TAU/12
		var point := Vector3(1.46*sin(a),1.85,1.46*cos(a))
		var thorn = g.land.shape(prison,point,Vector3(.32,4.2,.32),"702033",0)
		thorn.rotation = Vector3(.3,a,0)
		g.land.shape(prison,point+Vector3.UP*.52,Vector3(.09,3.8,.09),"ff554d",0)
	summon(g,-5,Vector3(-4,0,2))
	summon(g,-16,Vector3(4,0,-2))
	g.impact.sparks(g.land,CENTER,Color("d75048"))
	g.chime()
	g.say("Corona di sangue • Abbatti le due ombre per spezzarla")

func break_crown(g):
	prison.queue_free()
	prison = null
	g.foes[-30] = king
	g.remaining[-30] = HEALTH[-30]/2
	king.wait = .95
	king.sequence = 0
	king = null
	g.impact.sparks(g.land,CENTER,Color("ffb456"))
	g.say("La corona si spezza • Il Re è vulnerabile")

func leave(g):
	if not level:
		return
	reset(g)
	level = 0
	trail.blessing = 0
	trail.flames.clear()
	trail.urns.clear()
	trail.passage = false
	g.foes = outside
	g.remaining = survivors
	outside = {}
	survivors = {}
	g.hero.position = origin
	g.yaw = yaw
	g.message_time = 0.
	g.combat_zoom = prior_zoom
	g.facing = Vector3.FORWARD.rotated(Vector3.UP,yaw)
	g.hero.rotation.y = yaw
	g.refresh()
	g.save()
	g.view()

func victory(g):
	portcullis.position.y = 4.4
	threshold.material_override = g.land.materials["ff554d"]
	if completed<level:
		completed = level
		g.satchel.coins = mini(9999,g.satchel.coins+12*level)
		g.path.renown += level
		g.say("%s nello zaino • +%d corone • +%d fama"%[g.satchel.CHARMS[level],12*level,level])
	else:
		g.say("Sala liberata • Raggiungi il varco")

func interact(g,alt):
	if alt:
		leave(g)
	elif level==CROSSING:
		if g.foes.is_empty() and g.near(CENTER+crossing.EXIT,2.):
			start(g,3)
	elif level==TRAIL:
		trail.interact(g)
	elif g.foes.is_empty() and g.near(GATE,2.6):
		if level==1:
			start(g,2)
		elif level==2:
			start(g,CROSSING)
		else:
			leave(g)

func guide(g):
	if level==CROSSING:
		return crossing.guide(g)
	if level==TRAIL:
		return trail.guide(g)
	var title: String = NAMES[level-1]
	if level==3 and not g.foes.is_empty():
		return preload("res://combat_guide.gd").describe(g.quest,g,title,g.waypoint(),"Raggiungi la Falciatrice","Esci dalle croci, poi supera l’anello con un salto. Sotto metà vita la Falciatrice accelera. F torna in valle.")
	if king:
		title = "Corona di sangue • %d ombre"%g.foes.size()
	if trail.blessing:
		title += " • "+trail.title(trail.blessing)
	if g.foes.is_empty():
		return g.quest.step(g,title,GATE,2.6,"Raggiungi il varco rosso",["T Scendi al trono","T Entra nel Transetto","T Torna in valle"][level-1],[KEY_E],"Il Transetto conduce alla Meridiana nera. F torna in valle." if level==2 else "La sala è salva. Puoi ripartire dal Diario.")
	return preload("res://combat_guide.gd").describe(g.quest,g,title,g.waypoint(),"Raggiungi il nemico","Schiva all’ultimo istante e colpisci entro 2,5 s per interrompere il nemico. A metà vita il Re si protegge. Sconfiggi entrambe le ombre. F torna in valle.")

func tick(time: float):
	if king:
		prison.rotation.y = time*.63
		prison.scale.y = 1.+.065*sin(time*4.4)
	for i in lamps.size():
		lamps[i].light_energy = 5.+.6*sin(time*7.+i)+.35*sin(time*13.8+i*2.)

func frame(camera: Vector3):
	# Cut away only bays between the camera and the arena.
	for bay in bays:
		bay.visible = (camera-CENTER).dot(-bay.basis.z)<8.45

func build(land):
	room = Node3D.new()
	land.add_child(room)
	room.position = CENTER
	var stone := ShaderMaterial.new()
	stone.shader = preload("res://vault.gdshader")
	stone.set_shader_parameter("grain",land.scenery.lit.get_shader_parameter("grain"))
	stone.set_shader_parameter("throne",level==2)
	stone.set_shader_parameter("dial",level==3)
	if level==CROSSING:
		crossing.build(land,room,stone)
		return
	if level==TRAIL:
		trail.build(land,room,stone)
		return
	land.shape(room,Vector3(0,-.2,0),Vector3(24,.4,24),"393037").material_override = stone
	var fill := OmniLight3D.new()
	room.add_child(fill)
	fill.position = Vector3(0,5,-2)
	fill.light_color = Color(["afccef","ffa387","96c2ff"][level-1])
	fill.light_energy = 4.
	fill.omni_range = 12.
	var hue: String = ["e79956","ff592a","57baff"][level-1]
	var ossuary = preload("res://ossuary.gd").new() if level==1 else null
	for i in 16:
		var a := TAU*i/16
		var bay := Node3D.new()
		room.add_child(bay)
		bays.append(bay)
		bay.rotation.y = a
		var depth := 10.8
		land.shape(bay,Vector3(0,4,-depth-.65),Vector3(4.7,9,1),"29232b").material_override = stone
		land.shape(bay,Vector3(2.,3,-depth),Vector3(.93,6,1.1),"74707e",1)
		for y in [.3,1.,4.6,5.]:
			land.shape(bay,Vector3(2.,y,-depth),Vector3(1.2,.23,1.28),"625c68",1)
		for side in [-1,1]:
			land.shape(bay,Vector3(side*.99,5.8,-depth),Vector3(.51,3.2,.66),"454256").rotation.z = side*.73
			if level==2:
				land.shape(bay,Vector3(side*1.35,2.3,-9.9),Vector3(.22,4.7,.28),"372b32",0).rotation.z = side*.24
			elif level==3:
				land.shape(bay,Vector3(side*.86,3.2,-10.12),Vector3(.3,5.4,.34),"625c68")
				if side>0 and i!=0:
					# The black sun shines through the lancets.
					land.shape(bay,Vector3(0,.5,-10.06),Vector3(2.,.24,.5),"6b6878")
					land.shape(bay,Vector3(0,3.2,-10.1),Vector3(1.2,4.23,.05),"79fff1")
		if level==1 and i!=0:
			ossuary.dress(land,bay,i)
		if i==0:
			portcullis = Node3D.new()
			bay.add_child(portcullis)
			for j in 9:
				land.shape(portcullis,Vector3((j-4)*.36,2,-10),Vector3(.1,4.8,.1),"353038")
			threshold = land.shape(bay,Vector3(0,.026,-7),Vector3(2.4,.04,.32),"6b5344")
			threshold.set_meta("apart",true)
			land.scenery.settle(portcullis,false)
			land.shape(bay,Vector3(0,2.4,-10.65),Vector3(3.35,5.,.04),"100c11")
		elif level==2:
			banner(land,bay,Vector3(0,3.7,-9.95),Vector2(1.5,4.5))
		if (i%4==0 or i in [2,14]) and (level!=1 or i!=0):
			land.shape(bay,Vector3(0,.6,-9),Vector3(.52,1.2,.52),"5a5868",1)
			land.shape(bay,Vector3(0,1.25,-9),Vector3(.52,.46,.52),"353038",1.94)
			preload("res://hearth.gd").bed(land,bay,Vector3(0,1.48,-9),.25,1.25,["warm","red","cold"][level-1])
			var fire := OmniLight3D.new()
			bay.add_child(fire)
			fire.position = Vector3(0,2.1,-8.6)
			fire.light_color = Color(hue)
			fire.omni_range = 8.
			lamps.append(fire)
		land.scenery.settle(bay,false)

static func banner(land,parent: Node3D,at: Vector3,size: Vector2):
	var fabric := QuadMesh.new()
	fabric.size = size
	fabric.subdivide_width = 10
	fabric.subdivide_depth = 10
	var flag := MeshInstance3D.new()
	flag.mesh = fabric
	if not land.materials.has("banner"):
		var m := ShaderMaterial.new()
		m.shader = preload("res://procession.gdshader")
		m.set_shader_parameter("grain",land.scenery.lit.get_shader_parameter("grain"))
		land.materials["banner"] = m
	flag.material_override = land.materials["banner"]
	flag.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(flag)
	flag.position = at

# The halls beyond the ossuary stand on piers above a sea of clouds.
static func abyss(land,room: Node3D,slabs: Array):
	var sea := MeshInstance3D.new()
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(620,620)
	sheet.subdivide_width = 26
	sheet.subdivide_depth = 26
	sea.mesh = sheet
	var cloud := ShaderMaterial.new()
	cloud.shader = preload("res://cloudsea.gdshader")
	cloud.set_shader_parameter("grain",land.scenery.lit.get_shader_parameter("grain"))
	sea.material_override = cloud
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sea.position.y = -11.
	room.add_child(sea)
	for slab: Rect2 in slabs:
		var c := slab.get_center()
		land.shape(room,Vector3(c.x,-9.,c.y),Vector3(slab.size.x*.62,14.,slab.size.y*.62),"515164")
		land.shape(room,Vector3(c.x,-3.6,c.y),Vector3(slab.size.x*.84,1.6,slab.size.y*.84),"454256")
