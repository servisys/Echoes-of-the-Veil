extends RefCounted

# What the sea without water is made of: a pan of cracked salt, ships that
# stayed upright when the water left, those who turned round and became salt,
# and a lighthouse with nothing to warn. Lengths in metres around C.
const Isle = preload("res://isola_scena.gd")
const Hearth = preload("res://hearth.gd")
const Glow = preload("res://passage.gd")
const C := Vector3(0,0,-1700)
const ARCH := Vector3(0,0,55)
const TULLIO := Vector3(-4.4,0,45)
const LAMPS := [Vector3(9.5,0,29),Vector3(-10.5,0,7),Vector3(9,0,-13)]
const TOWER := Vector3(-9.5,0,-33)
const FOOT := Vector3(-6.4,0,-31)
const ARENA := Vector3(3,0,-37)
const GATE := Vector3(0,0,-57)
const RIBS := Vector3(0,0,14)
# Spots that later errands need free: Berto, two sheets of paper.
const KEPT := [Vector3(-5.6,0,-23.),Vector3(7.4,0,19.5),Vector3(-6.6,0,-4.5)]
# The paint of the hulls on the horizon, see open_up in approdo.gd.
var shore_paint := ShaderMaterial.new()
var stage: Node3D
var solid := []
var flames := []
var lights := []
var beam: Node3D
var beacon: Node3D
var timber := ShaderMaterial.new()
var water := ShaderMaterial.new()
var hulks: MultiMeshInstance3D
var turned_mesh: Mesh
# The crowd of salt, and the tide that comes back at the end of the chapter.
var crowd := []
var standing := {}
var tide: MeshInstance3D
# The bed of the sea, made again when new ground is walked: mare_vita.gd.
var pan: MeshInstance3D

# Half the width of the walkable pan.
static func shore(z: float) -> float:
	return 14.6+1.7*sin(z*.11)+1.1*sin(z*.27+1.)-3.5*smoothstep(-46.,-58.,z)-4.*smoothstep(48.,60.,z)

func build(land):
	var rng := RandomNumberGenerator.new()
	rng.seed = 1700
	arch(land)
	for i in 3:
		var at: Vector3 = C+LAMPS[i]
		solid.append(Vector3(LAMPS[i].x,.62,LAMPS[i].z))
		# A ship's lantern hung from what is left of a mast.
		land.shape(land,at+Vector3(0,1.8,0),Vector3(.24,3.7,.24),"392b30",.8).rotation.z = .05*(i-1)
		land.shape(land,at+Vector3(.42,3.38,0),Vector3(1.1,.12,.12),"422f30")
		land.shape(land,at+Vector3(.2,3.05,0),Vector3(.07,.7,.07),"422f30").rotation.z = -.7
		for y in [2.32,3.]:
			land.shape(land,at+Vector3(.86,y,0),Vector3(.42,.07,.42),"594031",1)
		for k in 4:
			var off := Vector3(.15,2.66,.15).rotated(Vector3.UP,k*PI/2)
			land.shape(land,at+Vector3(.86,0,0)+off,Vector3(.04,.68,.04),"392b30")
		for k in 6:
			var a := TAU*k/6.+i
			land.shape(land,at+Vector3(sin(a)*.6,.1,cos(a)*.6),Vector3(.7,.5,.55)*rng.randf_range(.7,1.2),"6b6878","stone").rotation.y = a
	lighthouse(land)
	camp(land)

# The arch of the pass seen from the other side.
func arch(land):
	for side in [-1,1]:
		for j in 7:
			land.shape(land,C+ARCH+Vector3(side*(2.8-.02*j*j),.5+j*.82,1.6),Vector3(1.5-.05*j,.95,1.7),["676379","5a5868","6b6878"][j%3],"stone").rotation.y = j*.7
	for j in 9:
		var a := PI*(j+.5)/9.
		land.shape(land,C+ARCH+Vector3(cos(a)*2.4,5.9+sin(a)*1.3,1.6),Vector3(1.1,.95,1.6),"676379","stone").rotation.z = a

func lighthouse(land):
	solid.append(Vector3(TOWER.x,3.1,TOWER.z))
	var at := C+TOWER
	for j in 15:
		var wide := 4.7-j*.15
		land.shape(land,at+Vector3.UP*(.5+j*1.),Vector3(wide,1.02,wide),"8d8279" if (j/3)%2 else "743d35",.965)
	for j in 10:
		var a := TAU*j/10.
		land.shape(land,at+Vector3(sin(a)*2.45,.2,cos(a)*2.45),Vector3(1.4,.8,1.1),"676379","stone").rotation.y = a
	land.shape(land,at+Vector3.UP*15.2,Vector3(4.,.35,4.),"494453",1)
	land.shape(land,at+Vector3.UP*17.6,Vector3(2.7,.25,2.7),"494453",1)
	land.shape(land,at+Vector3.UP*18.4,Vector3(2.7,1.5,2.7),"282939",0)
	for j in 8:
		var a := TAU*j/8.
		land.shape(land,at+Vector3(sin(a)*1.15,16.5,cos(a)*1.15),Vector3(.1,2.2,.1),"392b30")
		land.shape(land,at+Vector3(sin(a)*1.9,15.8,cos(a)*1.9),Vector3(.07,.9,.07),"392b30")
	var door := (FOOT-TOWER).normalized()
	var face := atan2(door.x,door.z)
	for spec in [[Vector3(0,1.15,2.28),Vector3(1.25,2.3,.2),"633e32"],[Vector3(0,2.4,2.26),Vector3(1.7,.25,.35),"494453"],[Vector3(-.75,1.2,2.24),Vector3(.25,2.5,.35),"494453"],[Vector3(.75,1.2,2.24),Vector3(.25,2.5,.35),"494453"]]:
		land.shape(land,at+spec[0].rotated(Vector3.UP,face),spec[1],spec[2]).rotation.y = face

# Tullio lives under a boat turned upside down.
func camp(land):
	var at := C+TULLIO
	for i in 7:
		var a := TAU*i/7.
		land.shape(land,at+Vector3(2.3+sin(a)*.55,.08,-1.+cos(a)*.55),Vector3(.34,.26,.3),"515164","stone")
	for side in [-1,1]:
		land.shape(land,at+Vector3(-2.6,.7,side*1.5),Vector3(.18,1.4,.18),"392b30")
	for spec in [[Vector3(-1.1,.3,-1.7),.6],[Vector3(-1.5,.26,1.9),.5]]:
		land.shape(land,at+spec[0],Vector3.ONE*spec[1],"64504a").rotation.y = spec[1]*3.
	solid.append(Vector3(TULLIO.x-2.6,1.9,TULLIO.z))
	solid.append(Vector3(TULLIO.x+2.3,.7,TULLIO.z-1.))

# Runs once the grain exists. Everything here hides with the stage.
func plant(land,wilds,grain: Texture2D):
	stage = Node3D.new()
	stage.name = "SeaStage"
	land.add_child(stage)
	stage.position = C
	stage.visible = false
	timber.shader = preload("res://hull.gdshader")
	land.scenery.dress(timber)
	water.shader = preload("res://water.gdshader")
	water.set_shader_parameter("grain",grain)
	water.set_shader_parameter("roofed",1.)
	pan = MeshInstance3D.new()
	pan.mesh = ground()
	var salt := ShaderMaterial.new()
	salt.shader = preload("res://saltpan.gdshader")
	salt.set_shader_parameter("grain",grain)
	salt.set_shader_parameter("cracks",preload("res://assets/materials/cracks.png"))
	salt.set_shader_parameter("heart",C)
	pan.material_override = salt
	pan.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(pan)
	fleet()
	for i in 3:
		var at: Vector3 = LAMPS[i]+Vector3(.86,2.42,0)
		var fire := Node3D.new()
		stage.add_child(fire)
		fire.position = at
		Hearth.flame(fire,Vector3.ZERO,Vector2(.55,.75))
		Glow.light(fire,Vector3(0,.3,0),Vector2(2.6,2.6),Color("ffb060"),false)
		fire.hide()
		flames.append(fire)
		lights.append(lamp(fire,Vector3(0,.2,0),7.5))
	var camp_fire := TULLIO+Vector3(2.3,.1,-1.)
	Hearth.flame(stage,camp_fire,Vector2(.8,1.))
	lamp(stage,camp_fire+Vector3.UP*.7,6.5)
	turned(grain)
	horizon(grain)
	mist(land,wilds,grain)
	lantern_room()
	tide = MeshInstance3D.new()
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(170.,190.)
	tide.mesh = sheet
	# Out here the water takes the colour of the dawn.
	var open_water: ShaderMaterial = water.duplicate()
	open_water.set_shader_parameter("roofed",0.)
	open_water.set_shader_parameter("deep",Color("12383e"))
	open_water.set_shader_parameter("shine",Color("93a09c"))
	tide.material_override = open_water
	tide.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(tide)
	land.mirror.add(tide,open_water)
	tide.hide()

func lamp(parent: Node3D,at: Vector3,reach: float) -> OmniLight3D:
	var light := OmniLight3D.new()
	parent.add_child(light)
	light.position = at
	light.light_color = Color("ff9a4a")
	light.light_energy = 2.4
	light.omni_range = reach
	light.distance_fade_enabled = true
	light.distance_fade_begin = 20
	light.distance_fade_length = 8
	return light

func ground() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var noise := FastNoiseLite.new()
	noise.seed = 17
	noise.frequency = .045
	var across := []
	for i in 33:
		var t := (i-16)/16.
		across.append(signf(t)*(absf(t)*16.+62.*pow(absf(t),4.)))
	var rows := 58
	for j in rows:
		var z := 92.-j*184./(rows-1)
		for x: float in across:
			st.add_vertex(Vector3(x,rise(noise,x,z),z))
	for j in rows-1:
		for i in 32:
			var q := j*33+i
			for k in [q,q+33,q+1,q+1,q+33,q+34]:
				st.add_index(k)
	st.generate_normals()
	return st.commit()

# Flat where one walks, dunes of salt where nobody can.
static func rise(noise: FastNoiseLite,x: float,z: float) -> float:
	var out := maxf(absf(x)-shore(clampf(z,-58.,58.))-.9,maxf(z-59.,-59.5-z))
	if out<=0.:
		return 0.
	return smoothstep(0.,14.,out)*(1.5+2.6*(noise.get_noise_2d(x,z)+.5))+.02*out

# The same bed with level ground in it, "coast" says how far out a point is.
func widen(coast: Callable):
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var noise := FastNoiseLite.new()
	noise.seed = 17
	noise.frequency = .045
	for j in 93:
		for i in 97:
			var x := -96.+i*2.
			var z := 92.-j*2.
			var out := minf(maxf(absf(x)-shore(clampf(z,-58.,58.))-.9,maxf(z-59.,-59.5-z)),coast.call(Vector2(x,z)))
			st.add_vertex(Vector3(x,0. if out<=0. else smoothstep(0.,14.,out)*(1.5+2.6*(noise.get_noise_2d(x,z)+.5))+.02*out,z))
	for j in 92:
		for i in 96:
			var q := j*97+i
			for k in [q,q+97,q+1,q+1,q+97,q+98]:
				st.add_index(k)
	st.generate_normals()
	pan.mesh = st.commit()

func anchor_ship(mesh: Mesh,at: Vector3,turn: Vector3) -> MeshInstance3D:
	var ship := MeshInstance3D.new()
	ship.mesh = mesh
	ship.material_override = timber
	ship.position = at
	ship.rotation = turn
	ship.extra_cull_margin = 1.
	stage.add_child(ship)
	return ship

func fleet():
	# Bare ribs: the way leads through the body of the ship.
	var bones := wreck(3,17.,3.6,3.5,1.,false)
	anchor_ship(bones,RIBS+Vector3(0,-.75,0),Vector3(0,0,0))
	for j in 7:
		for side in [-1,1]:
			solid.append(Vector3(side*3.55,.45,RIBS.z-6.+j*2.))
	var big := wreck(5,19.,3.4,5.6,.16,true)
	anchor_ship(big,Vector3(-13.6,-.9,29.),Vector3(.02,.22,.16))
	hold_ship(Vector3(-13.6,0,29.),.22,19.,3.)
	var torn := wreck(8,16.,3.,4.8,.42,true)
	anchor_ship(torn,Vector3(13.4,-.8,6.),Vector3(-.03,-.3,-.2))
	hold_ship(Vector3(13.4,0,6.),-.3,16.,2.7)
	anchor_ship(torn,Vector3(12.6,-.8,-44.),Vector3(.02,2.7,.16))
	hold_ship(Vector3(12.6,0,-44.),2.7,16.,2.7)
	anchor_ship(big,Vector3(-14.8,-.9,-12.),Vector3(-.02,-.1,.22))
	hold_ship(Vector3(-14.8,0,-12.),-.1,19.,3.)
	# Two hulls make the walls of Secca, with the gate between their bows.
	for side in [-1,1]:
		anchor_ship(big,Vector3(side*9.6,-.8,-62.),Vector3(0,side*1.35,-.05*side))
	gate()
	# Tullio's roof and other small boats.
	var small := Isle.hull()
	for spec in [[TULLIO+Vector3(-2.6,2.35,0),Vector3(PI,0,0)],[Vector3(6.,-.12,41.),Vector3(0,.7,.38)],[Vector3(-7.4,-.1,18.),Vector3(.05,2.2,-.42)],[Vector3(4.6,-.15,-24.5),Vector3(0,1.2,.36)],[Vector3(-11.6,-.1,-45.),Vector3(0,.4,-.36)]]:
		var boat := MeshInstance3D.new()
		boat.mesh = small
		boat.material_override = Isle.timber()
		boat.position = spec[0]
		boat.rotation = spec[1]
		stage.add_child(boat)
		if spec[0].y<0.:
			solid.append(Vector3(spec[0].x,1.25,spec[0].z))

func hold_ship(at: Vector3,turn: float,length: float,girth: float):
	for k in 5:
		var t := (k-2)/2.
		var p := at+Vector3(0,0,t*length*.38).rotated(Vector3.UP,turn)
		solid.append(Vector3(p.x,girth*(1.-.4*t*t),p.z))

func gate():
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9:
		beam_box(st,Vector3(-1.6+i*.4,0,-.05*(i%2)),Vector3(-1.6+i*.4+.03*sin(i*4.),3.5+.35*sin(i*2.3),0),.19,.1,Color(.8,.8,.82))
	for y in [.8,2.6]:
		beam_box(st,Vector3(-1.9,y,.12),Vector3(1.9,y+.1,.12),.13,.12,Color(.7,.68,.68))
	for side in [-1,1]:
		beam_box(st,Vector3(side*2.1,-.3,0),Vector3(side*2.2,5.2,0),.24,.24,Color(.7,.68,.68))
	beam_box(st,Vector3(-2.9,4.6,0),Vector3(2.9,4.75,0),.2,.2,Color(.75,.72,.7))
	st.generate_normals()
	anchor_ship(st.commit(),GATE+Vector3(0,0,-1.3),Vector3.ZERO)
	# Lit windows far behind the gate: somebody lives there.
	for spec in [[-7.5,4.,-70.],[-3.6,5.6,-74.],[2.4,4.7,-72.],[7.2,6.3,-76.],[10.5,3.9,-69.]]:
		Glow.light(stage,Vector3(spec[0],spec[1],spec[2]),Vector2(1.5,1.5),Color("ffb060"),false)

# A plank or a rib: a box between two points.
static func beam_box(st: SurfaceTool,a: Vector3,b: Vector3,wide: float,thick: float,tint: Color,flat:=Vector3.ZERO):
	var along := (b-a).normalized()
	var side := flat if flat!=Vector3.ZERO else (Vector3.BACK if absf(along.z)<.8 else Vector3.RIGHT)
	var u := along.cross(side).normalized()*wide*.5
	var v := along.cross(u).normalized()*thick*.5
	var ring := [u+v,-u+v,-u-v,u-v]
	st.set_smooth_group(-1)
	for i in 4:
		var p: Vector3 = ring[i]
		var q: Vector3 = ring[(i+1)%4]
		var far := a.distance_to(b)
		var start := a.y+a.x*.37+a.z*.61
		for corner in [[a+p,0.,0.],[b+p,far,0.],[a+q,0.,1.],[a+q,0.,1.],[b+p,far,0.],[b+q,far,1.]]:
			st.set_color(tint)
			st.set_uv(Vector2(start+corner[1],start*.7+i*.31+corner[2]*(thick if i%2 else wide)))
			st.add_vertex(corner[0])
	for end in [a,b]:
		var order := [0,1,2,0,2,3] if end==b else [0,2,1,0,3,2]
		for i in order:
			st.set_color(tint)
			st.set_uv(Vector2(ring[i].x,ring[i].y))
			st.add_vertex(end+ring[i])

# A ship built as ships are: keel, ribs, planks. Loss is the share of planks
# that is gone. The breach is always worse on one side.
static func wreck(seed_value: int,length: float,beam_: float,high: float,loss: float,mast: bool) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var at := func(t: float,s: float) -> Vector3:
		# t from stern to bow, s from the keel (0) to the rail (±1).
		var fine := pow(1.-pow(absf(t),2.4+.8*float(t<0.)),.6)
		var a := absf(s)*PI*.5
		var wide: float = beam_*fine*pow(sin(a),.72)*(1.+.08*absf(s))
		var tall: float = high*(1.+.28*t*t)
		return Vector3(signf(s)*wide,tall*pow(absf(s),1.75)+.9*pow(absf(t),4.),-t*length*.5)
	var wood := func(y: float) -> Color:
		# The salt climbed the timber as far as the water once stood.
		return Color(.62,.56,.54).lerp(Color(1.55,1.58,1.62),smoothstep(high*.42,0.,y+rng.randf_range(-.3,.3)))
	for j in 16:
		var a := -1.+j/8.
		beam_box(st,Vector3(0,.9*pow(absf(a),4.)-.1,-a*length*.5),Vector3(0,.9*pow(absf(a+.125),4.)-.1,-(a+.125)*length*.5),.34,.4,wood.call(.2),Vector3.RIGHT)
	for j in 15:
		var t := -.92+j*1.84/14.
		for side in [-1.,1.]:
			var top := 1.08 if loss<.9 else rng.randf_range(.72,1.12)
			var last: Vector3 = at.call(t,0.)
			for i in range(1,8):
				var s := top*i/7.
				var p: Vector3 = at.call(t,side*minf(s,1.))+Vector3.UP*maxf(0.,s-1.)*high
				beam_box(st,last,p,.2 if loss<.9 else .13,.24 if loss<.9 else .17,wood.call(p.y)*Color(.86,.84,.84),Vector3.BACK)
				last = p
	if loss<.9:
		var hole := Vector2(rng.randf_range(-.3,.3),rng.randf_range(.35,.6))
		for side in [-1.,1.]:
			for i in 11:
				var s := (i+.6)/11.4
				for j in 14:
					var t := -.95+j*1.9/14.
					var gone := loss*(.45+.9*s)
					if side>0. and Vector2(t+.07-hole.x,(s-hole.y)*.7).length()<.2+.25*loss or rng.randf()<gone:
						continue
					var p: Vector3 = at.call(t,side*s)
					var q: Vector3 = at.call(t+1.9/14.,side*s)
					var out := Vector3(side*.12,-.02,0)
					# Out of the hull, so that planks lie on the ribs.
					var above: Vector3 = at.call(t,side*minf(1.,s+.05))
					var wide := maxf(.16,p.distance_to(at.call(t,side*maxf(0.,s-.0877)))*.97)
					var sag := Vector3(0,-rng.randf_range(0.,.4),0) if rng.randf()<loss*.3 else Vector3.ZERO
					beam_box(st,p+out,q+out+sag,.06,wide,wood.call(p.y),(above-p).normalized() if above.distance_to(p)>.01 else Vector3.UP)
		for j in 6:
			var t := -.7+j*.26
			var l: Vector3 = at.call(t,-.86)
			var r: Vector3 = at.call(t,.86)
			if rng.randf()>loss:
				beam_box(st,l,r,.18,.2,wood.call(high))
	if mast:
		var foot := Vector3(0,.2,-.06*length)
		var peak := foot+Vector3(.5,high*2.05,.35)
		beam_box(st,foot,peak,.34,.34,wood.call(high))
		var yard := foot.lerp(peak,.74)
		beam_box(st,yard+Vector3(-3.1,.45,0),yard+Vector3(2.7,-.4,.2),.16,.16,wood.call(high))
		# Rags of the sail.
		for i in 6:
			var x := -2.7+i*.93
			var y := .4-.14*i
			var drop := rng.randf_range(.8,2.9)
			for corner in [Vector3(x,y,0),Vector3(x+.86,y-.13,0),Vector3(x+.2,y-drop,.35),Vector3(x+.86,y-.13,0),Vector3(x+.7,y-drop*.7,.3),Vector3(x+.2,y-drop,.35)]:
				st.set_smooth_group(-1)
				st.set_color(Color(1.15,1.13,1.1))
				st.set_uv(Vector2(corner.y,corner.x))
				st.add_vertex(yard+corner)
	st.generate_normals()
	return st.commit()

# One of them: alone with a hand on the eyes, or with a child.
static func figure(parent: Node3D,kind: int) -> Mesh:
	var smith = preload("res://wanderer.gd").new()
	smith.surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lean := .05+.07*kind
	smith.loft([[-.1,.44,.40,0,0,"ffffff"],[.12,.38,.33,0,0,"ffffff"],[.62,.27,.23,0,.01,"ffffff"],[.98,.235,.19,0,.02,"ffffff"],[1.24,.30,.2,0,.0,"ffffff"],
		[1.42,.31,.18,0,-lean*.4,"ffffff"],[1.52,.16,.13,0,-lean*.7,"ffffff"],[1.57,.1,.1,0,-lean,"ffffff"],[1.64,.125,.14,0,-lean,"ffffff"],[1.76,.135,.155,0,-lean,"ffffff"],[1.86,.09,.1,0,-lean,"ffffff"],[1.9,.01,.01,0,-lean,"ffffff"]],10)
	# One hand on the eyes, or a child by the hand.
	if kind==0:
		smith.loft([[1.34,.07,.07,.3,0,"ffffff"],[1.5,.06,.06,.33,-.2,"ffffff"],[1.66,.05,.05,.12,-.24,"ffffff"],[1.7,.01,.01,.05,-.24,"ffffff"]],6)
	else:
		smith.loft([[-.1,.24,.22,.5,-.08,"ffffff"],[.45,.14,.12,.48,-.08,"ffffff"],[.8,.17,.11,.47,-.08,"ffffff"],[.88,.06,.06,.47,-.08,"ffffff"],[.98,.1,.1,.47,-.1,"ffffff"],[1.12,.01,.01,.47,-.1,"ffffff"]],8)
	var one = smith.finish(parent,"Turned%d"%kind,Vector3.ZERO)
	var mesh: Mesh = one.mesh
	one.free()
	return mesh

# The ones who looked back. All of them face the arch.
func turned(grain):
	var crust := crust_of(grain)
	var rng := RandomNumberGenerator.new()
	rng.seed = 71
	for kind in 2:
		var shape := figure(stage,kind)
		var spots := []
		for i in 90:
			if spots.size()>=15:
				break
			var z := rng.randf_range(-50.,46.)
			var side := -1. if rng.randf()<.5 else 1.
			var x: float = side*rng.randf_range(4.6,shore(z)+3.)
			var at := Vector3(x,0,z)
			if solid.any(func(b): return Vector2(b.x-x,b.z-z).length()<b.y+.7) or LAMPS.any(func(p): return p.distance_to(at)<4.2) or ARENA.distance_to(at)<9. or KEPT.any(func(p): return p.distance_to(at)<3.) or TULLIO.distance_to(at)<5. or FOOT.distance_to(at)<3.:
				continue
			spots.append(Transform3D(Basis(Vector3.UP,PI+rng.randf_range(-.35,.35)).scaled(Vector3.ONE*rng.randf_range(.88,1.08)),at))
			if absf(x)<shore(z):
				standing[solid.size()] = true
				solid.append(Vector3(x,.5,z))
		var many := MultiMeshInstance3D.new()
		many.multimesh = MultiMesh.new()
		many.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		many.multimesh.mesh = shape
		many.multimesh.instance_count = spots.size()
		for i in spots.size():
			many.multimesh.set_instance_transform(i,spots[i])
		many.material_override = crust
		stage.add_child(many)
		crowd.append(many)
		if kind==0:
			turned_mesh = shape

static var coat: ShaderMaterial
static func crust_of(grain: Texture2D=null) -> ShaderMaterial:
	if not coat:
		coat = ShaderMaterial.new()
		coat.shader = preload("res://crust.gdshader")
	if grain:
		coat.set_shader_parameter("grain",grain)
	return coat

# Dark hulls on the horizon, half sunk in the haze.
func horizon(grain):
	var veil := shore_paint
	veil.shader = preload("res://keep.gdshader")
	veil.set_shader_parameter("grain",grain)
	veil.set_shader_parameter("foot",Vector2(11.,0.))
	veil.set_shader_parameter("breath",Vector3(.30,.26,.24))
	veil.set_shader_parameter("thick",.72)
	var hulk := wreck(21,19.,3.4,5.6,.0,true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var many := MultiMeshInstance3D.new()
	many.multimesh = MultiMesh.new()
	many.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	many.multimesh.mesh = hulk
	many.multimesh.instance_count = 11
	for i in 11:
		var a := TAU*i/11.+rng.randf_range(-.15,.15)
		var far := rng.randf_range(95.,135.)
		var size := rng.randf_range(1.2,2.1)
		many.multimesh.set_instance_transform(i,Transform3D(Basis.from_euler(Vector3(0,rng.randf()*TAU,rng.randf_range(-.3,.3))).scaled(Vector3.ONE*size),Vector3(sin(a)*far*.8,-1.,cos(a)*far)))
	many.material_override = veil
	many.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.add_child(many)
	hulks = many

func mist(land,wilds,grain):
	var haze := ShaderMaterial.new()
	haze.shader = preload("res://valley_mist.gdshader")
	haze.set_shader_parameter("grain",grain)
	var quad := QuadMesh.new()
	quad.size = Vector2(17.,2.6)
	var spots := []
	for i in 16:
		var z := 50.-i*7.
		spots.append(Transform3D(Basis.IDENTITY,Vector3((11. if i%2 else -11.)+2.*sin(i*3.),.5,z)))
	var node = wilds.batch(land,quad,spots,0,false,0,haze)
	land.remove_child(node)
	stage.add_child(node)

func lantern_room():
	beacon = Node3D.new()
	stage.add_child(beacon)
	beacon.position = TOWER+Vector3.UP*16.5
	Hearth.flame(beacon,Vector3(0,-.7,0),Vector2(1.5,1.9))
	Glow.light(beacon,Vector3.ZERO,Vector2(9.,9.),Color("ffd9a0"),false)
	beam = Node3D.new()
	beacon.add_child(beam)
	var ray := ShaderMaterial.new()
	ray.shader = preload("res://beam.gdshader")
	var quad := PlaneMesh.new()
	quad.size = Vector2(1.,1.)
	for way in 2:
		for turn in 2:
			var blade := MeshInstance3D.new()
			blade.mesh = quad
			blade.material_override = ray
			blade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			blade.scale = Vector3(15.,1.,62.)
			blade.position = Vector3(0,0,-31.)
			var arm := Node3D.new()
			beam.add_child(arm)
			arm.rotation = Vector3(-.06,PI*way,PI*.5*turn)
			arm.add_child(blade)
	beacon.hide()
