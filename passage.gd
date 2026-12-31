extends RefCounted

# Death outside the story halls. The spirit wakes where the road began again
# and may walk back to its own body, gathering what it remembers on the way,
# or come back to life at once at the starting point.
const Look = preload("res://champion.gd")
const TOUCH := 2.6
const MEMORY := 1.7
const LINES := ["Un ricordo • La tua voce","Un ricordo • Le tue mani","Un ricordo • Il tuo nome"]
var walking := false
var body := Vector3.ZERO
var origin := Vector3.ZERO
var taken := 0
var count := 0
var clock := 0.
var husk: Node3D
var beacon: Node3D
var motes := []
var veil: ShaderMaterial
var veiled := false

func store(data):
	for key in ["walking","body","origin","taken","count"]:
		data.set_value("passage",key,get(key))

func restore(data,spirit: bool):
	var b = data.get_value("passage","body",Vector3.ZERO)
	var o = data.get_value("passage","origin",Vector3.ZERO)
	walking = spirit and data.get_value("passage","walking",false)==true and b is Vector3 and o is Vector3 and b.is_finite() and o.is_finite()
	if walking:
		body = b
		origin = o
		var c = data.get_value("passage","count",0)
		count = clampi(c,0,3) if c is int else 0
		var t = data.get_value("passage","taken",0)
		taken = t&((1<<count)-1) if t is int else 0

func begin(g,back: Vector3):
	body = g.hero.position
	origin = back
	taken = 0
	count = 3 if body.distance_to(origin)>16. else 0
	walking = true
	g.spirit = true
	g.hero.position = back
	g.seeking = 0
	g.hero.look.soil(-1.)
	# The strongest of the road start again. The others stay where they fell.
	for key in g.foes:
		var foe = g.foes[key]
		if key>=g.land.road.FIRST:
			g.remaining[key] = foe.vital
			foe.stagger()
			foe.alert = false
			foe.actor.position = foe.post
		else:
			# A guardian keeps its wounds, as always, and stops hunting.
			foe.hunted = false
			foe.homing = true
	preload("res://foley.gd").play(g.land,"bell",-4.,.5)
	g.say("Sei caduto • Torna al tuo corpo oltre il Velo")

func place(g,i: int) -> Vector3:
	var spot := origin.lerp(body,[.28,.54,.8][i])
	spot.x += [2.1,-2.3,1.8][i]
	spot = g.land.walkable(spot,spot)
	return spot

func life() -> int:
	var found := 0
	for i in count:
		found += (taken>>i)&1
	return 100-20*(count-found)

func ready(g) -> bool:
	return walking and g.near(body,TOUCH)

func interact(g,alt: bool) -> bool:
	if not walking:
		return false
	if alt:
		# Straight back to life, where the walk began.
		walking = false
		g.spirit = false
		g.health = 100
		g.hero.position = origin
		g.cancel_motion()
		g.land.road.clear(g)
		g.bane.fallback(g)
		g.rise.fallback(g)
		g.onset.fallback(g)
		g.isle.fallback(g)
		g.sides.fallback(g)
		g.sea.fallback(g)
		for realm in g.land.realms:
			realm.fallback(g)
		g.say("Di nuovo in vita • I nemici si sono ripresi")
		return true
	if not ready(g):
		return false
	walking = false
	g.spirit = false
	g.health = 100 if g.isle.mercy==2 else life()
	g.hero.position = g.land.walkable(body,body)
	g.cancel_motion()
	g.guard = 5. if g.isle.mercy==2 else 2.5
	# Coming back shakes whoever stood over the body.
	for foe in g.foes.values():
		if g.near(foe.actor.position,7.):
			foe.root = maxf(foe.root,2.2)
	g.impact.sparks(g.land,g.hero.position,Color("9ff3ff"))
	preload("res://foley.gd").play(g.land,"echo",0.,.7)
	g.say("Sei tornato • Vita %d"%g.health)
	return true

func target() -> Vector3:
	return body

func guide(g,q):
	var lost := 100-life()
	var help := "Il tuo corpo è rimasto dove sei caduto. Raggiungilo per rialzarti lì, con i nemici ancora feriti. Ogni ricordo raccolto lungo la via vale 20 vita. G ti riporta subito in vita al punto di partenza."
	return q.step(g,"Oltre il Velo",body,TOUCH,"Torna al tuo corpo"+(" • Raccogli i ricordi" if lost else ""),"F Rialzati • Vita %d"%life(),[KEY_E],help)

func build(g):
	husk = Node3D.new()
	g.land.add_child(husk)
	var contact := MeshInstance3D.new()
	contact.name = "Contact"
	husk.add_child(contact)
	var look = Look.attach(husk,"hero")
	husk.set_meta("look",look)
	beacon = Node3D.new()
	g.land.add_child(beacon)
	light(beacon,Vector3(0,4.5,0),Vector2(2.6,9.),Color("6fe9ff"),true)
	for i in 3:
		var mote := Node3D.new()
		g.land.add_child(mote)
		light(mote,Vector3.UP*1.3,Vector2(1.3,1.7),Color("ffc060"),false)
		motes.append(mote)

static func light(parent: Node3D,at: Vector3,size: Vector2,tint: Color,ray: bool) -> MeshInstance3D:
	var glow := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	quad.custom_aabb = AABB(Vector3.ONE*-.8,Vector3.ONE*1.6)
	glow.mesh = quad
	glow.scale = Vector3(size.x,size.y,size.x)
	var m := ShaderMaterial.new()
	m.shader = preload("res://wisp.gdshader")
	m.set_shader_parameter("tint",tint)
	m.set_shader_parameter("ray",ray)
	glow.material_override = m
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glow.position = at
	parent.add_child(glow)
	return glow

func refresh(g):
	shroud(g)
	if not walking:
		if husk:
			husk.hide()
			beacon.hide()
			for mote in motes:
				mote.hide()
		return
	if not husk:
		build(g)
	husk.show()
	beacon.show()
	husk.position = body
	beacon.position = body
	var look = husk.get_meta("look")
	look.outfit(g)
	look.play("Backfall",0.)
	look.player.seek(look.player.get_animation("Backfall").length-.02,true)
	for i in 3:
		motes[i].visible = i<count and not (taken>>i)&1
		if i<count:
			motes[i].position = place(g,i)

# The walking spirit is seen through.
func shroud(g):
	if veiled==walking:
		return
	veiled = walking
	if not veil:
		veil = ShaderMaterial.new()
		veil.shader = preload("res://ghost.gdshader")
	for mesh: MeshInstance3D in g.hero.look.find_children("*","MeshInstance3D",true,false):
		if walking and mesh.material_overlay==null:
			mesh.material_overlay = veil
		elif not walking and mesh.material_overlay==veil:
			mesh.material_overlay = null

func tick(g,dt: float):
	if not walking:
		return
	clock += dt
	for i in count:
		if (taken>>i)&1:
			continue
		var mote: Node3D = motes[i]
		mote.position.y = place(g,i).y+.12*sin(clock*2.+i)
		if Vector2(g.hero.position.x-mote.position.x,g.hero.position.z-mote.position.z).length()<MEMORY:
			taken |= 1<<i
			mote.hide()
			g.impact.sparks(g.land,mote.position,Color("ffcb78"))
			preload("res://foley.gd").play(g.land,"bell",-9.,1.5+.2*i)
			g.say(LINES[i]+"   •   +20 vita al risveglio")
			g.save()
