extends RefCounted

# What the rules of the classes look like. It receives plain pictures
# (craft.gd, picture()) and never decides anything, so it draws the same way in
# the journey alone and for everybody in a group.
const Look = preload("res://champion.gd")
const Wolf = preload("res://wolf.gd")
const Calling = preload("res://calling.gd")
const Pinions = preload("res://pinions.gd")
const Glow = preload("res://passage.gd")
const Foley = preload("res://foley.gd")
const TINT := {"ferro":"ffc890","fuoco":"ff7a2e","gelo":"9adcff","fulmine":"c8b8ff","arcano":"9aa8ff","luce":"ffe08a","natura":"9be070","ombra":"a080e8","sangue":"ff3048","morte":"8fffc0","sogno":"c090ff","vuoto":"6ae0ff","anima":"b8e4ff","":"ffe8c0"}
# Circles that stay on the ground, and how strongly they show.
const QUIET := ["ancora","tagliola","trap","fumo"]
var bodies := {}
var floors := {}
var flying := []
var last := {}
var budget := 0.
var forms := {}

static func tint(tag: String) -> Color:
	return Color(TINT.get(tag,"ffe8c0"))

# "row": for each hero its picture and its figure.
func draw(g,land: Node3D,row: Array,dt: float):
	budget = minf(6.,budget+dt*14.)
	var alive := {}
	var lit := {}
	for i in row.size():
		var p: Dictionary = row[i][0]
		var actor: Node3D = row[i][1]
		for m in p.minions:
			var key := [i,m[0]]
			alive[key] = true
			if not bodies.has(key):
				bodies[key] = raise(g,land,m,actor)
			follow(bodies[key],m,actor,dt)
		for z in p.zones:
			var key := [i,z[0]]
			lit[key] = true
			if not floors.has(key):
				var hue := tint(z[4])
				var quiet: bool = z[1] in QUIET
				var fx: MeshInstance3D = g.impact.ground(land,z[2],z[3],hue.darkened(.5 if quiet else .28),hue)
				floors[key] = {"node":fx,"age":0.,"lamp":Glow.light(land,z[2],Vector2(.5,1.5) if quiet else Vector2(z[3]*.5,2.2),hue,true) if z[1] not in ["radici","rune","tela"] else null}
			var f: Dictionary = floors[key]
			f.age += dt
			f.node.position = z[2]+Vector3.UP*.05
			f.node.scale = Vector3(z[3],1,z[3])
			f.node.material_override.set_shader_parameter("reach",z[3])
			f.node.material_override.set_shader_parameter("clock",minf(.34+.08*sin(f.age*3.),f.age) if z[5]>.5 else .5+(.5-z[5])*1.8)
			if f.lamp:
				f.lamp.position = z[2]+Vector3.UP*.8
		for e in p.events:
			if e[0]>last.get(i,0):
				last[i] = e[0]
				play(g,land,e,actor)
	for key in bodies.keys():
		if not alive.has(key):
			g.heft.release(land,bodies[key].node.position,bodies[key].hue,.8)
			bodies[key].node.queue_free()
			bodies.erase(key)
	for key in floors.keys():
		if not lit.has(key):
			g.impact.cool(floors[key].node,.9)
			if floors[key].lamp:
				floors[key].lamp.queue_free()
			floors.erase(key)
	for b in flying.duplicate():
		b.age += dt
		var t: float = minf(1.,b.age/b.time)
		b.node.position = b.from.lerp(b.to,t)+Vector3.UP*sin(PI*t)*b.arc
		if t>=1.:
			b.node.queue_free()
			flying.erase(b)
			g.impact.sparks(land,b.to-Vector3.UP,b.hue)

func clear():
	for b in bodies.values():
		if is_instance_valid(b.node):
			b.node.queue_free()
	for f in floors.values():
		if is_instance_valid(f.node):
			f.node.queue_free()
		if f.lamp and is_instance_valid(f.lamp):
			f.lamp.queue_free()
	for b in flying:
		b.node.queue_free()
	bodies.clear()
	floors.clear()
	flying.clear()

# ----------------------------------------------------------------- company

static func ghost(hue: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://ghost.gdshader")
	m.set_shader_parameter("tint",hue)
	return m

func raise(g,land: Node3D,m: Array,actor: Node3D) -> Dictionary:
	var hue := Color(m[4])
	var node := Node3D.new()
	var b := {"node":node,"look":m[1],"hue":hue,"phase":m[0]*.7,"rise":.5,"before":m[2],"beast":null,"body":null,"wings":null}
	match m[1]:
		"wolf","boar","bear":
			land.add_child(node)
			var beast = Wolf.new()
			node.add_child(beast)
			beast.build(hue)
			beast.scale = {"wolf":Vector3.ONE*.62,"boar":Vector3(.72,.56,.5),"bear":Vector3(1.,.92,.82)}[m[1]]
			b.beast = beast
			spirit(beast,hue,m[1]=="wolf")
		"hawk":
			land.add_child(node)
			var wings: MeshInstance3D = Pinions.pair(node)
			wings.scale = Vector3.ONE*.55
			wings.rotation.x = -1.1
			wings.material_override = ghost(hue)
			b.wings = wings
			Glow.light(node,Vector3.ZERO,Vector2(.7,.5),hue,false)
		"turret","totem":
			land.add_child(node)
			Calling.put(node,"Weapon1" if m[1]=="turret" else "Weapon3",hue)
			for part in node.get_children():
				part.position.y = .9
				part.rotation.x = 0.
			b.lamp = Glow.light(node,Vector3.UP*1.9,Vector2(.8,.9),hue,false)
		_:
			node.free()
			var kind: String = {"double":"hero","imp":"husk","knight":"grave","treant":"pine","skeleton":"husk","bones":"husk","puppet":"husk","spirit":"rune","shade":"dusk"}.get(m[1],"husk")
			node = land.body(m[2])
			b.node = node
			b.body = node
			var dye := {"bones":Color(.72,.94,.8),"skeleton":Color(1.2,1.16,1.02),"puppet":Color(1.05,.74,.5),"treant":Color(.62,.8,.42),"imp":Color(1.1,.5,.4),"knight":Color(.7,.86,1.)}.get(m[1],Color.WHITE) as Color
			node.look = Look.attach(node,kind,dye,hue.to_html(false))
			if m[1]=="double" and actor.get("look") and actor.look.kind=="hero":
				node.look.dress(actor.look.gear if actor.look.gear else Look.FULL)
				node.look.clad = actor.look.clad.duplicate()
				if actor.look.calling:
					Calling.wear(node.look,actor.look.calling[0],actor.look.calling[1],false)
					Look.Garb.copy(actor.look,node.look)
			if m[1] in ["double","spirit","shade","bones","knight","imp"]:
				var veil := ghost(hue)
				for part in node.look.find_children("*","MeshInstance3D",true,false):
					if m[1] in ["spirit","shade"]:
						part.material_override = veil
					else:
						part.material_overlay = veil
			if m[1]=="imp":
				var wings: MeshInstance3D = Pinions.pair(node.look.strap("spine_03"))
				node.look.extras.pop_back()
				wings.rotation.y = PI
				wings.scale = Vector3.ONE*.8
			if m[1]=="puppet":
				b.threads = []
				for i in 2:
					var line := beam(land,Vector3.ZERO,Vector3.UP,Color("fff0d8"),.012)
					b.threads.append(line)
			Foley.at(land,m[2],"fall",-10.,.7)
	b.node.position = m[2]
	g.impact.sparks(land,m[2]+Vector3.UP,hue)
	return b

func spirit(node: Node3D,hue: Color,pure: bool):
	var veil := ghost(hue)
	for part in node.find_children("*","GeometryInstance3D",true,false):
		if part is MultiMeshInstance3D:
			if pure:
				part.multimesh.visible_instance_count = 1
				part.material_override = veil
			else:
				part.material_overlay = veil
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func follow(b: Dictionary,m: Array,actor: Node3D,dt: float):
	var node: Node3D = b.node
	var before: Vector3 = b.before
	node.position = node.position.lerp(m[2],1.-exp(-dt*22.)) if node.position.distance_to(m[2])<5. else m[2]
	b.before = node.position
	var moved := before.distance_to(node.position)
	b.rise = maxf(0.,b.rise-dt)
	b.phase += dt
	var face: Vector3 = m[3]
	if face.length()>.05:
		node.rotation.y = rotate_toward(node.rotation.y,atan2(-face.x,-face.z),dt*12.)
	node.scale = Vector3.ONE*m[5]*(1.-b.rise)
	if b.beast:
		b.beast.run(b.phase,minf(1.,moved/maxf(dt,.001)/5.))
		b.beast.position.z = -.6*sin(PI*m[6]/.4)
	elif b.wings:
		b.wings.rotation.z = sin(b.phase*9.)*.25
		b.wings.scale.x = .55*(.8+.25*sin(b.phase*9.))
		b.wings.position.y = 1.9-1.1*sin(PI*m[6]/.4)+.15*sin(b.phase*2.)
	elif b.body:
		b.body.look.follow(b.body,dt,moved,m[6],0.,0.,0.)
	elif b.has("lamp"):
		b.lamp.scale = Vector3.ONE*(.8+.12*sin(b.phase*4.)+1.4*m[6])
	if b.has("threads"):
		for i in 2:
			stretch(b.threads[i],actor.position+Vector3.UP*1.35,node.position+Vector3((i-.5)*.5,1.3*m[5],0))

func _notification(what):
	if what==NOTIFICATION_PREDELETE:
		bodies.clear()

# ----------------------------------------------------------------- effects

static func beam(land: Node3D,from: Vector3,to: Vector3,hue: Color,wide: float) -> MeshInstance3D:
	var fx := MeshInstance3D.new()
	var tube := CylinderMesh.new()
	tube.top_radius = 1.
	tube.bottom_radius = 1.
	tube.height = 1.
	tube.radial_segments = 8
	tube.rings = 0
	fx.mesh = tube
	fx.material_override = ghost(hue)
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fx.set_meta("wide",wide)
	land.add_child(fx)
	stretch(fx,from,to)
	return fx

static func stretch(fx: MeshInstance3D,from: Vector3,to: Vector3):
	var way := to-from
	var long := maxf(.05,way.length())
	var up := way/long
	var side := up.cross(Vector3.RIGHT if absf(up.x)<.9 else Vector3.BACK).normalized()
	var w: float = fx.get_meta("wide")
	fx.transform = Transform3D(Basis(side*w,up*long,side.cross(up)*w),(from+to)*.5)

func vanish(land: Node3D,from: Vector3,to: Vector3,hue: Color):
	for at in [from,to]:
		var lamp := Glow.light(land,at+Vector3.UP*1.1,Vector2(1.3,2.6),hue,true)
		fade(lamp,.45)

static func fade(node: Node3D,time: float):
	var tween := node.create_tween()
	tween.tween_property(node,"scale:x",.02,time)
	tween.tween_callback(node.queue_free)

func play(g,land: Node3D,e: Array,_actor: Node3D):
	var at: Vector3 = e[2]
	var hue := tint(e[3])
	var size: float = e[4]
	# Too many at once and a phone stutters: the small ones are let go first.
	if budget<1. and e[1] in ["spark","ring","bolt","note"]:
		return
	budget -= 1.
	match e[1]:
		"spark":
			budget += .7
		"ring":
			if g.duel.tactical and g.duel.strict(g): size = minf(size,2.2)
			g.impact.cool(g.impact.ground(land,at,maxf(1.,size),hue,hue.lerp(Color.WHITE,.4)),.1)
			if size>2.4:
				g.heft.release(land,at,hue,minf(1.6,size*.3))
		"fan":
			var way: Vector3 = (e[5]-at).slide(Vector3.UP).normalized()
			for i in 5:
				var line := way.rotated(Vector3.UP,(i-2)*.32)
				shoot(land,at+Vector3.UP*1.1,at+line*size+Vector3.UP*.9,hue,.55,.2,.0)
			g.heft.star(land,at+way*1.2+Vector3.UP*1.2,hue,minf(5.,size*.7))
		"beam":
			var fx := beam(land,at,e[5],hue,clampf(size*.09,.02,.16))
			if at.y<.4:
				fx.position.y += 1.1
			var tween := fx.create_tween()
			tween.tween_method(func(w: float):
				fx.set_meta("wide",w)
				fx.basis = Basis(fx.basis.x.normalized()*w,fx.basis.y,fx.basis.z.normalized()*w),clampf(size*.12,.03,.2),.002,.28)
			tween.tween_callback(fx.queue_free)
			g.impact.sparks(land,e[5],hue)
		"bolt":
			shoot(land,at,e[5]+Vector3.UP*1.1,hue,maxf(.45,size),maxf(.1,at.distance_to(e[5])/26.),.25)
			Foley.at(land,at,"swing",-9.,1.5)
		"column":
			fade(Glow.light(land,at+Vector3.UP*3.4*minf(1.4,size),Vector2(2.2*size,7.*minf(1.5,size)),hue,true),.8)
			g.impact.cool(g.impact.ground(land,at,1.8*size,hue,Color.WHITE),.1)
			g.heft.star(land,at+Vector3.UP,hue,3.*size)
			Foley.at(land,at,"echo",-5.,1.2)
		"burst":
			g.heft.release(land,at,hue,size)
			g.heft.star(land,at+Vector3.UP*1.1,hue,2.6*size)
		"rise":
			g.heft.release(land,at,hue,maxf(.7,size))
			g.impact.cool(g.impact.ground(land,at,1.3*size,hue,hue),.1)
		"shatter":
			g.heft.star(land,at+Vector3.UP*1.1,hue,3.*size)
			g.impact.sparks(land,at+Vector3.UP,hue)
			Foley.at(land,at,"parry",-6.,1.4)
		"slash":
			g.heft.star(land,at+Vector3.UP*1.15,hue,2.8*size)
			Foley.at(land,at,"flesh",-6.,1.1)
		"shield":
			g.heft.flash(_actor,Color(hue,.35),.35)
		"sleep","note":
			for i in 3 if e[1]=="sleep" else 1:
				shoot(land,at+Vector3(.3*i-.3,1.7,0),at+Vector3(.5*i-.4,2.9,.2),hue,.34,.9,.1)

func shoot(land: Node3D,from: Vector3,to: Vector3,hue: Color,size: float,time: float,arc: float):
	if flying.size()>14:
		return
	flying.append({"node":Glow.light(land,from,Vector2.ONE*size,hue,false),"from":from,"to":to,"time":time,"age":0.,"arc":arc,"hue":hue})

# ------------------------------------------------------------ other bodies

# Bear, crow and the beast of before stand where the hero stood.
func shape(g,actor: Node3D,id: String):
	var old = forms.get(actor)
	if old and old.id==id:
		return
	if old:
		if is_instance_valid(old.node):
			old.node.queue_free()
		forms.erase(actor)
	var look = actor.get("look")
	if look:
		look.scale = Vector3.ONE*look.stature
		for mesh in look.find_children("*","MeshInstance3D",true,false):
			if mesh.has_meta("veiled"):
				mesh.material_overlay = null
				mesh.remove_meta("veiled")
	if id=="":
		return
	var node := Node3D.new()
	actor.add_child(node)
	forms[actor] = {"id":id,"node":node}
	var hue: Color = {"bear":Color("c08a50"),"crow":Color("7088c8"),"beast":Color("ff9a4a")}[id]
	if id=="crow":
		var wings: MeshInstance3D = Pinions.pair(node)
		wings.position = Vector3(0,.2,.1)
		wings.scale = Vector3.ONE*1.1
		wings.material_override = ghost(hue)
	else:
		# The spirit of the beast around the body, larger than it.
		var beast = Wolf.new()
		node.add_child(beast)
		beast.build(hue)
		beast.scale = Vector3(1.05,1.,.9) if id=="bear" else Vector3.ONE*1.05
		spirit(beast,hue,true)
		beast.run(0.,0.)
		if look:
			look.scale = Vector3.ONE*look.stature*(1.07 if id=="bear" else 1.11)
	if look:
		var veil := ghost(hue.darkened(.3))
		for mesh in look.find_children("*","MeshInstance3D",true,false):
			if mesh.material_overlay==null and mesh.cast_shadow:
				mesh.material_overlay = veil
				mesh.set_meta("veiled",true)
