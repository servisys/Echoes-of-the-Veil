extends Node3D

const START = Vector3(0,0,10)
const ABBEY = Vector3(0,0,-35)
const MIRA = Vector3(1.7,0,7)
const PORT = Vector3(0,0,42)
const BEACONS = [Vector3(-10,0,45),Vector3(10,0,45),Vector3(0,0,57)]
const GUIDE = Vector3(-7,0,-29)
const CHESTS = [Vector3(9,0,-28),Vector3(-8,0,22),Vector3(11,0,55)]
# Only reached in co-op. Far beyond the grave road.
const CRYPT = Vector3(0,0,-1200)
const PAIRS = [[Vector3(-4,0,3),Vector3(4,0,3)],[Vector3(-4,0,-4),Vector3(4,0,-4)],[Vector3(0,0,-5),Vector3(0,0,4)]]
const Ridge = preload("res://observatory.gd")
const Court = preload("res://corte.gd")
var ridge := Ridge.new()
# The open lands on both sides of the road: their ground and what stands there.
const Terra = preload("res://lande_terra.gd")
var terra := Terra.new()
var open := preload("res://lande_scena.gd").new()
var soil: ShaderMaterial
var wild_leaves: Material
var south_limit := 118
var north_limit := -39.
var road := preload("res://lapidi.gd").new()
var bane := preload("res://bane.gd").new()
var rise := preload("res://rise.gd").new()
var isle := preload("res://isola.gd").new()
var sea := preload("res://mare.gd").new()
var raid := preload("res://raid.gd").new()
var alba := preload("res://alba.gd").new()
var nevi := preload("res://nevi.gd").new()
var palude := preload("res://palude.gd").new()
var largo := preload("res://largo.gd").new()
# The lands far from the road, in the order of reame_terra.gd.
var arcipelago := preload("res://arcipelago.gd").new()
var realms := [alba,nevi,palude,largo,arcipelago]
var sides := preload("res://fazioni.gd").new()
var pines := []
var peaks: Array[MeshInstance3D] = []
var wind := ShaderMaterial.new()
var canopy := ShaderMaterial.new()
# Every bed of grass and flowers, thinned out on slow phones.
var meadow := []
var materials := {}
var primitives := {}
var scenery := preload("res://scenery.gd").new()
var blockers: Array[Vector3] = []
var squares := {}
var counted := -1
# Solo only: things that fall apart, see breakage.gd.
var debris
var buildings: Array[AABB] = []
var sightline := preload("res://sightline.gd").new()
var rng := RandomNumberGenerator.new()
const MIST := Color("262c3b")
const FILL := Color("7d92bd")
const FILL_FORCE := .3
const HAZE := .026
# The endings give the valley another air.
var mist := MIST
var fill := FILL
var moon: DirectionalLight3D
var atmosphere := Environment.new()
var fires := []
var garlands := []
var lamps := []
# Height of the broken pillars, by place.
var pillars := {}
var plates := []
var chests := []
var mira: Node3D
var guide: Node3D
var ivo: Node3D
var lights := Node3D.new()
# Colours of the picture and what hangs in the air. Made in _ready, because a
# server keeps a valley that never enters the scene.
var mood
var heavens
# The waters that repeat what stands around them.
var mirror
var air

func shape(parent, pos, size, tint, kind = "box") -> MeshInstance3D:
	var node := MeshInstance3D.new()
	if not primitives.has(kind):
		match kind:
			"box":
				primitives[kind] = BoxMesh.new()
			"sphere","stone":
				var ball := SphereMesh.new()
				ball.radial_segments = 9 if kind=="stone" else 14
				ball.rings = 3 if kind=="stone" else 7
				primitives[kind] = ball
			_:
				var column := CylinderMesh.new()
				column.radial_segments = 14 if kind==1 else 9
				column.rings = 0
				column.top_radius = float(kind)*0.5
				column.height = 1
				primitives[kind] = column
	node.mesh = primitives[kind]
	if not materials.has(tint):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(tint)
		if tint in ["ffcb78","79fff1","ff554d"]:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		materials[tint] = mat
	node.material_override = materials[tint]
	parent.add_child(node)
	node.position = pos
	node.scale = size
	return node

func resident(pos,id):
	var actor = preload("res://resident.gd").new().dress(self,pos,id)
	# Body, coat dye and hair of each role. The miller shares the smith's build.
	var plan: Array = [["mira",Color.WHITE,"a5583a"],["ferry",Color.WHITE,"3a2a22"],["mira",Color(1.3,1.06,1.3),Color(1.9,1.9,2.)],
		["ferry",Color(1.42,1.08,.86),"5a3a26"],["mira",Color(1.02,1.22,.86),"4a3428"],["smith",Color.WHITE,Color(1.3,1.25,1.2)]][id]
	var dye: Color = plan[1] if id<5 or pos.z<60 else Color(1.12,1.1,1.05)
	actor.set_meta("look",preload("res://champion.gd").attach(actor,plan[0],dye,"",Color(plan[2])))
	sightline.register(actor)
	return actor

func figure(pos, cloth, eyes) -> Node3D:
	return preload("res://wanderer.gd").new().build(self,pos,cloth,eyes)

# Most enemies wear a skinned character over this rig, which stays hidden and
# only gives the pose. Modelling it anew for each of them froze the game for a
# moment whenever a camp came near: they are copies of one.
var rig: Node3D
func body(pos: Vector3) -> Node3D:
	if not rig:
		rig = figure(Vector3.ZERO,"3a3634","ff554d")
		remove_child(rig)
	var copy: Node3D = rig.duplicate()
	add_child(copy)
	copy.position = pos
	return copy

func _exit_tree():
	if rig:
		rig.free()
		rig = null

func lamp(pos):
	lamps.append(pos)
	shape(self,pos+Vector3.UP*0.85,Vector3(0.16,1.7,0.16),"423133")
	shape(self,pos+Vector3.UP*1.8,Vector3(0.38,0.52,0.38),"ffcb78",1)
	shape(self,pos+Vector3.UP*2.15,Vector3(0.65,0.35,0.65),"252537",0)
	for y in [.21,1.44,1.56,2.04]:
		shape(self,pos+Vector3.UP*y,Vector3(.46,.076,.46),"594031",1)
	for i in 4:
		var offset := Vector3(.149,1.8,.149).rotated(Vector3.UP,i*PI/2)
		shape(self,pos+offset,Vector3(.045,.5,.045),"392b30")
	shape(self,pos+Vector3.UP*2.38,Vector3(.13,.21,.13),"ce9245",0)
	var light := OmniLight3D.new()
	add_child(light)
	light.position = pos+Vector3.UP*1.8
	light.light_color = Color("ff913f")
	light.light_energy = 2.45
	air.torch(light)
	light.omni_range = 5.7
	light.distance_fade_enabled = true
	light.distance_fade_begin = 14
	light.distance_fade_length = 6

func house(pos: Vector3):
	blockers.append(Vector3(pos.x,4.1,pos.z))
	buildings.append(AABB(pos-Vector3(2.85,0,2.85),Vector3(5.7,4.4,5.7)))
	var style := (1 if pos.x>0 else 0)+(2 if pos.z>10 else 0)
	var plaster: String = ["9e8170","8d8279","947464","a98d70"][style]
	var trim: String = ["554439","455853","743d35","51465a"][style]
	shape(self,pos+Vector3.UP*1.6,Vector3(5,3.2,5),plaster)
	shape(self,pos+Vector3.UP*.31,Vector3(5.28,.62,5.28),"676379")
	for i in 12:
		shape(self,pos+Vector3.UP*(3.25+i*0.23),Vector3(5.1-i*0.42,0.24,5),"6d554b")
	for height in [0.36,2.55,3.12]:
		shape(self,pos+Vector3.UP*height,Vector3(5.26,0.19,5.27),"372b32")
	for side in [-1,1]:
		var slope: float = -side*0.83
		var roof := pos+Vector3(side*1.4,4.35,0)
		shape(self,roof,Vector3(4.3,0.28,6),"282939").rotation.z = slope
		for i in 12:
			var point := roof+Vector3((i-5.5)*0.35,0.14,0).rotated(Vector3.BACK,slope)
			shape(self,point,Vector3(0.32,0.065,6.03),"393748" if i%2 else "3f394a").rotation.z = slope
		for k in [-2.44,-0.82,0.82,2.44]:
			shape(self,pos+Vector3(side*2.52,1.6,k),Vector3(0.21,3.2,0.15),"392b30")
			shape(self,pos+Vector3(k,1.6,side*2.52),Vector3(0.15,3.2,0.21),"392b30")
		for k in [-1.62,1.62]:
			var frame := pos+Vector3(side*2.54,1.62,k)
			shape(self,frame,Vector3(0.14,1.42,0.92),"35262e")
			shape(self,frame+Vector3.RIGHT*side*0.08,Vector3(0.04,1.2,0.73),"ffcb78")
			shape(self,frame+Vector3.RIGHT*side*0.13,Vector3(0.07,1.2,0.07),"433135")
			shape(self,frame+Vector3.RIGHT*side*0.13,Vector3(0.07,0.08,0.83),"433135")
			shape(self,pos+Vector3(k,1.5,side*2.59),Vector3(2.18,0.14,0.16),"493137").rotation.z = signf(k)*0.68
		# Recessed loft window and raking beams follow each gable.
		for edge in [-1,1]:
			shape(self,pos+Vector3(edge*1.15,4.37,side*2.59),Vector3(3.55,.18,.23),"392b30").rotation.z = -edge*.82
			shape(self,pos+Vector3(edge*.61,3.75,side*2.58),Vector3(.1,1.22,.19),"493137")
		shape(self,pos+Vector3(0,3.8,side*2.62),Vector3(.92,1.24,.13),"35262e")
		shape(self,pos+Vector3(0,3.8,side*2.7),Vector3(.68,1.08,.04),"ffcb78")
		shape(self,pos+Vector3(0,3.8,side*2.74),Vector3(.07,1.12,.07),"392b30")
		shape(self,pos+Vector3(0,4.4,side*2.54),Vector3(0.19,2.55,0.19),"382937")
		shape(self,pos+Vector3(0,1.56,side*2.62),Vector3(0.7,1.15,0.05),"ffcb78")
		shape(self,pos+Vector3(0,1.56,side*2.67),Vector3(0.09,1.2,0.08),"453036")
	var face := -signf(pos.x)
	for i in 6:
		shape(self,pos+Vector3(face*2.65,1.1,(i-2.5)*0.19),Vector3(0.08,2.2,0.17),"633e32")
	for i in 3:
		shape(self,pos+Vector3(face*(2.84+i*0.32),0.25-i*0.1,0),Vector3(0.36,0.2,1.66),"74676a")
	# Street face. Keep braces and ironwork within the existing camera bounds.
	for s in [-1,1]:
		shape(self,pos+Vector3(face*2.73,1.18,s*.644),Vector3(.19,2.38,.152),"372b32")
		shape(self,pos+Vector3(face*2.736,2.14,s*.49),Vector3(.14,.125,.6),"633e32").rotation.x = s*.82
		shape(self,pos+Vector3(face*2.71,1.65,s*2.19),Vector3(.085,1.34,.27),trim)
		for y in [1.12,2.12]:
			shape(self,pos+Vector3(face*2.768,y,s*2.19),Vector3(.045,.085,.29),"372b32")
		for y in [.88,2.38]:
			shape(self,pos+Vector3(face*2.69,y,s*1.62),Vector3(.29,.12,1.19),"493137")
		for j in 3:
			shape(self,pos+Vector3(face*2.61,.39+j*.41,s*2.48),Vector3(.24,.36,.48),"74676a")
	for y in [.56,1.85]:
		shape(self,pos+Vector3(face*2.71,y,0),Vector3(.058,.096,1.08),"27232b")
		for s in [-1,1]:
			shape(self,pos+Vector3(face*2.756,y,s*.45),Vector3(.055,.058,.061),"b28a54","stone")
	shape(self,pos+Vector3(face*2.75,1.23,.38),Vector3(.12,.23,.13),"b28a54","stone")
	shape(self,pos+Vector3(face*2.68,2.38,0),Vector3(.29,.21,1.69),"493137")
	for i in 8:
		shape(self,pos+Vector3(face*2.77,2.72,(i-3.5)*.775),Vector3(.42,.17,.12),"392b30").rotation.z = -face*.43
	var stack := pos+Vector3(-face*1,4.8,1 if style<2 else -1)
	shape(self,stack,Vector3(.65,3.,.7),"544850")
	for y in [1.18,1.51]:
		shape(self,stack+Vector3.UP*y,Vector3(.83,.17,.88),"494453")
	shape(self,stack+Vector3.UP*1.77,Vector3(.47,.48,.47),"543d36",.8)

func clear_view(focus: Vector3, desired: Vector3) -> Vector3:
	var result := desired
	for building in buildings:
		var hit = building.intersects_segment(focus,result)
		if hit!=null and hit.distance_to(focus)>0.25:
			result = hit.move_toward(focus,0.18)
	if abroad(result):
		result.y = maxf(result.y,terra.at(result.x,result.z)+.55)
	elif Ridge.upon(result):
		result.y = maxf(result.y,Ridge.elevation(result.x)+.9)
	elif result.x< -328. and terra.within(result):
		# The rock itself comes between: the eye stops in front of it.
		var before := 1.
		for i in range(1,11):
			var p := focus.lerp(result,i/10.)
			var clear := p.y-terra.at(p.x,p.z)-.4
			if clear<0.:
				result = focus.lerp(result,maxf(.2,(i-1+before/(before-clear))/10.))
				break
			before = maxf(clear,.01)
		result.y = maxf(result.y,terra.at(result.x,result.z)+.5)
	elif absf(result.x)>13. and (terra.within(result) or result.z<-41. and result.z>-160. or result.z>116. and result.z<198. and absf(result.x)>26.):
		result.y = maxf(result.y,terra.at(result.x,result.z)+.55)
	return result

# The far land a point belongs to, or nothing.
func abroad(at: Vector3):
	if at.z>-2400.:
		return null
	var i := preload("res://reame_terra.gd").which(at)
	return realms[i] if i>=0 else null

# The far land that has something to say now: the one underfoot first.
func guide_of(g):
	var here = abroad(g.hero.position)
	if here:
		# A story of its people, once chosen, leads there too.
		return here if here.guiding(g) and (here.tracked>=0 or not g.vite.leading(g)) else null
	for realm in realms:
		if realm.guiding(g):
			return realm
	return null

# The far land a line of the diary belongs to, by its name.
func realm_of(id: String):
	for realm in realms:
		if id.begins_with(realm.tag):
			return realm
	return null

# The blockers around a point, in their order. Every enemy asks at every step,
# so they are kept by squares of 8 m, each with what lies up to 4 m beyond it.
func close_by(p: Vector3) -> Array:
	if counted!=blockers.size():
		counted = blockers.size()
		squares.clear()
		for one in blockers:
			var reach := one.y+4.
			for i in range(floori((one.x-reach)/8.),floori((one.x+reach)/8.)+1):
				for j in range(floori((one.z-reach)/8.),floori((one.z+reach)/8.)+1):
					squares.get_or_add(Vector2i(i,j),[]).append(one)
	return squares.get(Vector2i(floori(p.x/8.),floori(p.z/8.)),[])

func walkable(previous: Vector3, target: Vector3) -> Vector3:
	var older := by_road(previous,target)
	# On both sides of Senzavolto, see citta_vita.gd.
	if target.z> -155.5 or target.z< -256. or absf(target.x)>100. or absf(previous.x)<11. and previous.z< -203.:
		return older
	if road.court.wider:
		return road.court.wider.hold(target,older) if absf(target.x)>7. else older
	# Reopened out there, a moment before the ground is.
	return target if road.tower.ending and not road.court.wider and absf(previous.x)>14. and previous.distance_to(target)<3. else older

func by_road(previous: Vector3, target: Vector3) -> Vector3:
	var vault := preload("res://descent.gd").CENTER
	if previous.distance_squared_to(vault)<144.:
		return vault+(target-vault).limit_length(8.)
	if preload("res://fondocorvo.gd").within(previous):
		return preload("res://fondocorvo.gd").hold(previous,target)
	if road.tower.within(previous):
		return road.tower.hold(target)
	if isle.within(previous):
		return isle.hold(target)
	if sea.within(previous):
		return sea.hold(target)
	if raid.on() and raid.scene.within(previous):
		return raid.hold(previous,target)
	var far = abroad(previous)
	if far:
		return far.hold(previous,target)
	if previous.z< -300:
		return CRYPT+(target-CRYPT).clamp(Vector3(-7,0,-7),Vector3(7,0,7))
	var high := Ridge.upon(previous)
	if high:
		target.z = clampf(target.z,40,60)
	var on_trail := target.z>=40 and target.z<=60 and previous.x<61.
	if on_trail and target.x>13:
		high = true
		target.x = minf(target.x,54)
	elif target.x<=13:
		high = false
	var open_side := absf(previous.x)>13. or terra.within(target)
	if not open_side:
		target.x = clampf(target.x,-13,54 if high else 13)
	target.y = 0
	target.z = clampf(target.z,north_limit,south_limit)
	if target.z< -42.7 and target.z> -46.5 and absf(target.x)>1.75:
		if previous.z>= -42.7:
			target.z = -42.7
		elif previous.z<= -46.5:
			target.z = -46.5
		else:
			target.x = clampf(target.x,-1.75,1.75)
	# The gate in the walls of Senzavolto.
	if target.z< -150.9 and target.z> -155.2 and absf(target.x)>1.05:
		if previous.z>= -150.9:
			target.z = -150.9
		elif previous.z<= -155.2:
			target.z = -155.2
		else:
			target.x = clampf(target.x,-1.05,1.05)
	target = Court.hold(previous,target)
	if open_side and not high:
		target = terra.hold(previous,target)
	if target.z>25 and target.z<38 and absf(target.x)>2 and absf(target.x)<=13:
		if previous.z<=25:
			target.z = 25
		elif previous.z>=38:
			target.z = 38
		else:
			target.x = clampf(target.x,-2,2)
	for obstacle in close_by(target):
		var center := Vector3(obstacle.x,0,obstacle.z)
		if target.distance_to(center)<obstacle.y:
			target = center+center.direction_to(target)*obstacle.y
	if debris:
		target = debris.hold(target)
	target.y = (Ridge.elevation(target.x) if high else terra.at(target.x,target.z))+Court.rise(target.z)
	return target

# The channel under the bridge, and the river of the open lands.
func river_open(x: float,z: float) -> bool:
	return absf(z-31.5)<5.6 if absf(x)<14. else terra.at(x,z)<-.75

func _ready():
	mirror = preload("res://mirror.gd").new()
	preload("res://full.gd").fit()
	mood = preload("res://mood.gd").new()
	air = preload("res://air.gd").new()
	rng.seed = 378
	var sky := WorldEnvironment.new()
	sky.environment = atmosphere
	atmosphere.background_mode = Environment.BG_COLOR
	atmosphere.background_color = MIST
	atmosphere.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	atmosphere.ambient_light_color = FILL
	atmosphere.ambient_light_energy = FILL_FORCE
	atmosphere.fog_enabled = true
	atmosphere.fog_light_color = atmosphere.background_color
	atmosphere.fog_density = HAZE
	add_child(sky)
	mood.setup(self)
	mood.lean(0)
	add_child(mood)
	moon = DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-32,142,0)
	moon.light_color = Color("a8c1f0")
	moon.light_energy = 1.05
	moon.shadow_enabled = true
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	moon.directional_shadow_max_distance = 24
	add_child(moon)
	# The level strip of the road. The open lands join it at both sides.
	var north := shape(self,Vector3(0,-0.61,-8.5),Vector3(28.04,1.2,67),"324347")
	var south := shape(self,Vector3(0,-0.61,78),Vector3(28.04,1.2,80),"384347")
	var beyond := [shape(self,Vector3(0,-0.75,-226),Vector3(1320,1.2,130),"324347"),shape(self,Vector3(-497,-0.75,-102),Vector3(326,1.2,120),"324347"),shape(self,Vector3(497,-0.75,-102),Vector3(326,1.2,120),"324347"),shape(self,Vector3(0,-0.61,158),Vector3(28.04,1.2,80),"384347"),shape(self,Vector3(0,-0.75,258),Vector3(1320,1.2,120),"384347"),shape(self,Vector3(-497,-0.75,158),Vector3(326,1.2,80),"384347"),shape(self,Vector3(497,-0.75,158),Vector3(326,1.2,80),"384347")]
	var river := shape(self,Vector3(-21,-0.66,63),Vector3(710,0.12,110),"265766")
	var water := ShaderMaterial.new()
	water.shader = preload("res://river.gdshader")
	river.name = "CrossingWater"
	river.material_override = water
	for i in 28:
		shape(self,Vector3(0,-0.08,24.75+i*0.5),Vector3(4.8,0.18,0.48),"664638" if i%2 else "795641")
	for z in range(-39,24):
		for x in range(-2,3):
			shape(self,Vector3(x+sin(z*0.2)+cos(z*24+x)*.44,-.009,z+.4*sin(z*31+x*13)),Vector3(.12+.13*absf(sin(z*14+x)),.035,.16),["897867","938478","786647"][(z*7+x*5+x*x)%3],"stone").rotation.y = rng.randf_range(-0.06,0.06)
	for side in [-1,1]:
		for z in [4,-8,-21,44,59]:
			var post := Vector3(side*4.08,0,z)
			shape(self,post+Vector3.UP*2.,Vector3(.108,4.,.108),"392b30",1)
			shape(self,post+Vector3.UP*4.18,Vector3(.19,.57,.19),"977048",0)
			shape(self,Vector3(side*3.48,3.76,z),Vector3(1.45,.085,.085),"977048")
			shape(self,Vector3(side*3.74,3.46,z),Vector3(.065,.92,.065),"594031").rotation.z = side*.84
		for z in [4,14]:
			house(Vector3(side*7,0,z))
		for z in [10,1,-12,-23,-34]:
			lamp(Vector3(side*3,0,z))
		for z in [25,38]:
			lamp(Vector3(side*2.35,0,z))
		for z in range(26,38,2):
			shape(self,Vector3(side*2.35,0.5,z),Vector3(0.2,1,0.2),"392826")
		shape(self,Vector3(side*2.35,0.9,31.5),Vector3(0.15,0.15,13),"795641")
		for z in [-24,-30,-36,51,59]:
			var x = side*(5 if z<0 else 9)
			blockers.append(Vector3(x,0.98,z))
			var courses := 14 if z==-36 else rng.randi_range(3,9)
			pillars[Vector2i(int(x),z)] = courses*.6
			for j in courses:
				# Any gap between two courses shows the sky through the pillar.
				shape(self,Vector3(x,0.3+j*0.6,z),Vector3(1.32,0.602,1.32),"676379",1)
		for j in 10:
			shape(self,Vector3(side*(4.8-0.48*j),8.4+j*0.43,-36),Vector3(0.68,1.15,1.55),"817988").rotation.z = side*0.73
		for j in 17:
			var tall := rng.randf_range(13,36)
			for spec in [Vector3(347. if side>0 else -628.,4,j*11-50),Vector3(side*(32+j*(20 if side>0 else 37)),3,-178-3*(j%3))]:
				var peak := shape(road.town.crags if spec.z< -170. and absf(spec.x)<125. else self,spec,Vector3(30,tall*1.25,26),"495867","stone")
				peak.rotation.z = side*.18
				peaks.append(peak)
		for j in 100:
			var p := Vector3(side*rng.randf_range(4,21),0,rng.randf_range(-49,67))
			if p.z>19 and p.z<62 or p.z< -21 and absf(p.x)<12 or p.z>0 and absf(p.x)<11:
				continue
			p.y = terra.at(p.x,p.z)
			blockers.append(Vector3(p.x,0.67,p.z))
			if absf(p.x)<11 and j%4==0:
				preload("res://thorn.gd").grow(self,p,721+j+side*100)
			else:
				shape(self,p+Vector3.UP*2,Vector3(0.55,4,0.55),"342730",0.6)
				pines.append(p)
		for i in 80:
			var bank := Vector3(side*rng.randf_range(3,19),0,[25,38][i%2]+rng.randf_range(-0.5,0.5))
			bank.y = maxf(-.5,terra.at(bank.x,bank.z))
			shape(self,bank,Vector3.ONE*rng.randf_range(0.3,1.4),"50525b","stone")
	abbey_bell()
	for p in BEACONS:
		shape(self,p+Vector3.UP*0.5,Vector3(1.2,1,1.2),"494453",0.7)
		shape(self,p+Vector3.UP,Vector3(1,0.34,1),"aa7649",1.5)
	hamlet()
	citadel()
	west_front()
	road.build(self)
	bane.build(self)
	rise.build(self)
	isle.build(self)
	sea.build(self)
	var ashes: Array = [get_node("AshGround"),get_node("AshRoad")]
	ridge.build(self)
	open.build(self,terra)
	preload("res://remains.gd").new().build(self)
	scenery.collect(self)
	scenery.kindle(self)
	ridge.mount(self)
	preload("res://wilds.gd").new().landscape(self,[north,south,ridge.floor_mesh(self)]+ashes+beyond,pines)
	water.set_shader_parameter("grain",scenery.lit.get_shader_parameter("grain"))
	preload("res://pools.gd").new().build(self)
	air.setup(self)
	heavens = preload("res://heavens.gd").new()
	heavens.setup(self)
	mirror.add(river,water,river_open)
	mirror.setup(self)
	for one in [north,south]+beyond:
		one.layers = mirror.UNSEEN
	mira = resident(MIRA,0)
	road.town.settle(self)
	mira.rotation.y = PI
	ivo = resident(PORT,1)
	guide = preload("res://pilgrim.gd").build(self,GUIDE)
	add_child(lights)
	for i in 14:
		shape(lights,ABBEY.lerp(GUIDE,i/14.0)+Vector3.UP*0.3,Vector3.ONE*0.13,"79fff1","sphere")
	shape(guide,Vector3.UP*2.98,Vector3(0.24,0.24,0.24),"ffcb78").rotation.z = PI/4
	for p in BEACONS:
		var fire := Node3D.new()
		add_child(fire)
		fire.position = p+Vector3.UP*1.2
		preload("res://hearth.gd").bed(self,fire,Vector3.ZERO,.5,1.8,"cold",self)
		fires.append(fire)
	for p in CHESTS:
		var chest := Node3D.new()
		add_child(chest)
		chest.position = p
		chest.rotation.y = -signf(p.x)*PI*.5
		shape(chest,Vector3.UP*.38,Vector3(1.34,.66,.85),"492934")
		shape(chest,Vector3.UP*.7,Vector3(.86,1.34,.86),"754433",1).rotation.z = PI*.5
		for side in [-1,1]:
			var x: float = side*.49
			shape(chest,Vector3(x,.38,0),Vector3(.108,.69,.91),"b48749")
			shape(chest,Vector3(x,.7,0),Vector3(.93,.108,.93),"d7ac62",1).rotation.z = PI*.5
		for y in [.13,.68]:
			shape(chest,Vector3.UP*y,Vector3(1.4,.066,.93),"d7ac62")
		shape(chest,Vector3(0,.64,.49),Vector3(.32,.32,.07),"d7ac62").rotation.z = PI*.25
		shape(chest,Vector3(0,.64,.55),Vector3(.2,.2,.08),"79fff1" if p.x>0 else "ffcb78").rotation.z = PI*.25
		chests.append(chest)

func crypt_room():
	shape(self,CRYPT-Vector3.UP*0.26,Vector3(16,0.5,16),"363244")
	for side in [-1,1]:
		for i in range(-7,8,2):
			for point in [Vector3(i,0,side*7.8),Vector3(side*7.8,0,i)]:
				shape(self,CRYPT+point+Vector3.UP*0.55,Vector3(1.95,1.1,1.95),"484254")
				shape(self,CRYPT+point+Vector3.UP*1.14,Vector3(1.97,0.08,1.97),"9a7554")
		for z in [-6,6]:
			lamp(CRYPT+Vector3(side*6,0,z))
	for pair in PAIRS:
		for pos in pair:
			var disc := shape(self,CRYPT+pos+Vector3.UP*0.05,Vector3(2.7,0.04,2.7),"79fff1",1)
			shape(disc,Vector3.UP*0.6,Vector3(0.9,1,0.9),"23464f",1)
			plates.append(disc)

func hamlet():
	for z in range(62,119):
		for x in [-1,0,1]:
			var pos := Vector3(x+sin(z*0.3)*0.45,0,z)
			shape(self,pos,Vector3(.19,.035,.15),"827463","stone").rotation.y = rng.randf_range(-0.15,0.15)
	for side in [-1,1]:
		for z in [67,74,85,96,107,114]:
			lamp(Vector3(side*3,0,z))
		for z in range(68,133,4):
			var tall := rng.randf_range(24,44)
			var at := Vector3(side*23,4,z-7) if z>=122 else Vector3(side*(30+(z-68)*(6 if side>0 else 11)),4,214)
			peaks.append(shape(self,at,Vector3(18 if z>=122 else 27,tall,18 if z>=122 else 24),"303146","stone"))
		for i in 44:
			var pos := Vector3(side*rng.randf_range(14.5,20),0,rng.randf_range(62,122))
			if terra.track(pos.x,pos.z)>0. or pos.z>114. or Terra.Viva.clear(Vector2(pos.x,pos.z)):
				continue
			pos.y = terra.at(pos.x,pos.z)
			terra.block(pos,.6)
			shape(self,pos+Vector3.UP*3,Vector3(0.6,6,0.6),"342834",0.4)
			pines.append(pos)
		for z in [74,85,96,107]:
			var base := Vector3(side*9,0,z)
			blockers.append(Vector3(base.x,3.8,z))
			buildings.append(AABB(base-Vector3(2.6,0,2.6),Vector3(5.2,4.2,5.2)))
			for x in [-2,2]:
				for d in [-2,2]:
					shape(self,base+Vector3(x,1.28,d),Vector3(0.27,2.56,0.27),"422f30")
				for k in 7:
					shape(self,base+Vector3(x,k*0.32+0.16,0),Vector3(0.23,0.3,4),"64504a")
				shape(self,base+Vector3(x*0.55,3.55,0),Vector3(3.1,0.22,4.7),"34313d").rotation.z = -x*0.36
			for i in 6:
				shape(self,base+Vector3(rng.randf_range(-1.6,1.6),0.42,side*2),Vector3(0.65,0.84,0.65),"514e59","sphere")
			shape(self,base+Vector3(0,2.4,0),Vector3(4.4,0.27,4.4),"4a3332")
			shape(self,base+Vector3(1.25,3,1),Vector3(0.72,4.2,0.72),"514655")
			river_house(base,-side,z in [74,107])
	for i in 16:
		var angle := TAU*i/16
		var point := Vector3(sin(angle)*1.6,0,111+cos(angle)*1.6)
		for j in 3:
			shape(self,point+Vector3.UP*(0.15+j*0.3),Vector3(0.61,0.28,0.45),"847274").rotation.y = angle
	blockers.append(Vector3(0,2,111))
	shape(self,Vector3(0,0.33,111),Vector3(3,0.12,3),"14333c",1)
	salt_cliffs()

func river_house(base: Vector3,face: int,lit: bool):
	var door := -.83 if lit else .83
	shape(self,base+Vector3.UP*.23,Vector3(4.44,.46,4.35),"514655")
	for end in [-1,1]:
		shape(self,base+Vector3(0,1.32,end*2.),Vector3(3.92,2.24,.19),"64504a")
		shape(self,base+Vector3(0,2.9,end*2.),Vector3(2.12,.88,.15),"422f30")
		for side in [-1,1]:
			shape(self,base+Vector3(side*.96,1.31,end*2.15),Vector3(.14,2.64,.15),"392b30").rotation.z = side*.73
			shape(self,base+Vector3(side*.9,2.96,end*2.12),Vector3(2.55,.18,.15),"392b30").rotation.z = -side*.74
		shape(self,base+Vector3(face*2.2,1.24,door+end*.59),Vector3(.17,2.28,.14),"372b32")
	shape(self,base+Vector3(face*2.18,1.24,door),Vector3(.14,2.14,1.1),"493137")
	shape(self,base+Vector3(face*2.27,1.27,door),Vector3(.11,.12,2.06),"64504a").rotation.x = 1.08
	for h in [.42,1.98]:
		shape(self,base+Vector3(face*2.31,h,door),Vector3(.075,.12,1.1),"35262e")
	shape(self,base+Vector3(face*2.32,.19,door),Vector3(.53,.32,1.4),"514655")
	var frame := base+Vector3(face*2.17,1.49,-door)
	shape(self,frame,Vector3(.16,1.38,1.13),"35262e")
	shape(self,frame+Vector3.RIGHT*face*.1,Vector3(.06,1.12,.93),"ffcb78" if lit else "243541")
	for j in [-1,0,1]:
		shape(self,frame+Vector3(face*.14,0,.32*j),Vector3(.07,1.2,.09),"493137")
	if not lit:
		shape(self,frame+Vector3.RIGHT*face*.19,Vector3(.06,.19,1.38),"64504a").rotation.x = -.34
	shape(self,frame+Vector3(face*.1,-.66,0),Vector3(.38,.12,1.35),"493137")

func salt_cliffs():
	var shades := ["5a3f3c","6e4c44","8a6a5c","a08f84","77594f"]
	for side in [-1,1]:
		for z in range(123,191,6):
			var base := Vector3(side*rng.randf_range(18.9,22),0,z)
			var height := rng.randi_range(5,11)
			# Four breaches lead out of the pass: see sale_terra.gd.
			var open_: bool = z in [135,141,159,165]
			for i in height:
				var width := 12.0-i*.64+rng.randf_range(-.55,.55)
				if open_:
					continue
				shape(self,base+Vector3.UP*(.88+i*1.72),Vector3(width,1.82,width),shades[i%5],.92).rotation.y = sin(z)*.4
			for i in 8:
				var pos := Vector3(side*rng.randf_range(10,15),0,z+rng.randf_range(-3,3))
				var size := Vector3(1.7,1.9,1.4)*rng.randf_range(.33,1.28)
				if terra.track(pos.x,pos.z)<=0.:
					shape(self,pos,size,shades[i%5],"stone")
		for j in 29:
			var stem := Vector3(side*rng.randf_range(8.7,13),0,rng.randf_range(122,181))
			for k in 6:
				var tip := shape(self,stem+Vector3.UP*.26,Vector3(.17,rng.randf_range(.66,1.3),.15),"3f3d35" if k%2 else "6a6350",0)
				tip.rotation = Vector3(.5+k*.14,TAU*k/6,0)
		for j in 9:
			var a := j*PI/16
			var block := Vector3(side*4*cos(a),4+4*sin(a),177)
			shape(self,block,Vector3(1.4,.74,2.1),"8a6a5c" if j%2 else "a08f84").rotation.z = a*side
		for i in 6:
			shape(self,Vector3(side*4,i*.67+.33,177),Vector3(1.5,.65,2.2),"6e4c44")
		for z in [129,149,175]:
			shape(self,Vector3(side*11,3.8,z),Vector3(1.7,7.6,1.7),"5a3f3c",.41)
			shape(self,Vector3(side*11,7.9,z),Vector3(.51,1.6,.51),"ffcb78","stone")
	for pos in preload("res://salt_pass.gd").STONES:
		for j in 3:
			shape(self,pos+Vector3.UP*(.21+j*.4),Vector3(2.4-j*.55,.42,2.4-j*.55),"a08f84",.89)
	for i in range(-5,6):
		peaks.append(shape(self,Vector3(i*6,2,191),Vector3(17,28+cos(i*5)*11,15),"6e4c44","stone"))

func citadel():
	for side in [-1,1]:
		var base := Vector3(side*5,0,-36)
		for y in [0.42,3.8,7.88,9.12]:
			shape(self,base+Vector3.UP*y,Vector3(2.42,.45,2.42),"454256",.93)
		shape(self,base+Vector3.UP*10.83,Vector3(2.38,3.34,2.38),"234650",0)
		shape(self,base+Vector3.UP*4.8,Vector3(1.78,9,1.78),"515164",.91)
		shape(self,base+Vector3(0,6,1),Vector3(.84,3.4,.08),"115449")
		shape(self,base+Vector3(0,4.4,1.05),Vector3(.88,.16,.09),"ecb952")
		for j in 8:
			shape(self,base+Vector3(side*.61,j*.69+.345,.38),Vector3(1.3-j*.07,.67,2.2-j*.11),"646072")
		for j in 10:
			shape(self,Vector3(side*(4.8-.48*j),9.2+j*.43,-36),Vector3(.7,1.2,2.1),"363847").rotation.z = side*.73
	shape(self,Vector3(0,10.06,-34.83),Vector3(3.02,.18,3.02),"8c5422",1).rotation.x = PI/2
	shape(self,Vector3(0,10.06,-34.68),Vector3(2.72,2.72,.05),"79fff1")

func abbey_bell():
	# Roll the lip back up into the hollow underside of the casting.
	var smith = preload("res://wanderer.gd").new()
	smith.surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	smith.loft([[5.25,.04,.04,0,0],[4.92,1.,1.,0,0,"291e1b"],
		[4.13,1.52,1.52,0,0,"39291f"],[3.98,1.81,1.81,0,0,"483124"],
		[4.02,1.96,1.96,0,0,"a8683d"],[4.12,1.94,1.94,0,0,"d49551"],
		[4.27,1.66,1.66,0,0,"7f4828"],[4.55,1.43,1.43,0,0,"b17743"],
		[4.62,1.45,1.45,0,0,"e4b768"],[4.69,1.36,1.36,0,0,"815438"],
		[5.22,1.12,1.12,0,0,"9f6738"],[6.15,.96,.96,0,0,"816047"],
		[6.88,.94,.94,0,0,"6c5041"],[6.97,1.,1.,0,0,"c89862"],
		[7.06,.96,.96,0,0,"dca766"],[7.31,.91,.91,0,0,"7c4c33"],
		[7.55,.55,.55,0,0,"ad804b"],[7.61,.01,.01,0,0,"775536"]])
	var bell = smith.finish(self,"AbbeyBell",Vector3(0,0,-36))
	bell.visibility_range_end = 63.
	shape(self,Vector3(0,9.3,-36),Vector3(.31,3.8,.31),"52403a")
	shape(self,Vector3(0,4.1,-36),Vector3(.19,1.53,.19),"47332b",1)
	shape(self,Vector3(0,3.38,-36),Vector3(.59,.71,.59),"b47d41","sphere")
	for i in 12:
		var angle := TAU*i/12
		var point := Vector3(sin(angle)*1.15,5.32,-36+cos(angle)*1.15)
		var seal := shape(self,point,Vector3(.28,.28,.09),"d6ab66")
		seal.basis = Basis(Vector3.UP,angle)*Basis(Vector3.BACK,PI/4)*Basis.from_scale(seal.scale)

func west_front():
	# The road leaves through this door. Its leaves are built by lapidi.gd.
	var foot := Vector3(0,0,-45)
	shape(self,foot+Vector3.UP*7.7,Vector3(5.2,5.4,2),"354458")
	for side in [-1,1]:
		shape(self,foot+Vector3(side*4.75,5.2,0),Vector3(4.5,10.4,2),"354458")
		buildings.append(AABB(foot+Vector3(-7 if side<0 else 2.5,0,-1),Vector3(4.5,10.4,2.7)))
		shape(self,foot+Vector3(side*2.83,2.28,1.23),Vector3(.74,4.56,1),"515164")
		for i in 8:
			var a := (i+.5)*PI/16
			shape(self,foot+Vector3(side*2.82*cos(a),4.56+2.82*sin(a),1.23),Vector3(.73,.53,1),"646072").rotation.z=side*a
		shape(self,foot+Vector3(side*5,5.9,1.22),Vector3(1.48,6.1,.19),"872f41")
		shape(self,foot+Vector3(side*5,3.34,1.36),Vector3(1.52,.23,.12),"d8a44e")
		shape(self,foot+Vector3(side*5,6.7,1.39),Vector3(.83,.83,.08),"e4b85c").rotation.z=PI/4
		for i in 6:
			shape(self,foot+Vector3(side*6.66,.86+i*1.7,1.3),Vector3(1.28,1.68,2.6-i*.26),"515164")
	for i in 11:
		shape(self,foot+Vector3(i*1.24-6.2,10.75,0),Vector3(.76,.88,2),"49576c")
	# Above the door and two narrow lancets flanking it.

	for s in [-1,1]:
		shape(self,foot+Vector3(3.78*s,5.92,1.25),Vector3(1.05,4.65,.21),"232032")
		shape(self,foot+Vector3(3.78*s,5.92,1.4),Vector3(.75,4.23,.05),"79fff1")
