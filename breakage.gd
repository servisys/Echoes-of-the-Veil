extends RefCounted

# Crates, barrels, jars and fences that fall apart under a blow, the Echo or a
# roll. Each one is a handful of pieces drawn together with its neighbours;
# breaking only sets those same pieces in motion.
const Foley = preload("res://foley.gd")
enum {CRATE,BARREL,JAR,FENCE}
const RADIUS := [.62,.5,.4,.72]
const WOOD := ["64504a","6d554b","554439","5b463a"]
const CLAY := ["9a5f43","8a5540","a87650"]
const FALL := 13.
const REST := 7.
# Broken things stand again after a while, once nobody is looking.
const RETURN := 240.
# Middle of the zone, half length, how many groups, what they are made of.
const ZONES := [[Vector2(0,24),9,[CRATE,BARREL,JAR,FENCE]],[Vector2(-23,-1),7,[BARREL,CRATE,FENCE]],[Vector2(42,68),7,[CRATE,BARREL,JAR]],
	[Vector2(-92,-50),10,[JAR,JAR,FENCE]],[Vector2(-144,-96),10,[JAR,FENCE,CRATE]],[Vector2(-194,-157),12,[BARREL,CRATE,JAR]]]
var props := []
var sheets := {}
var moving := []
var land
var clock := 0.
var rng := RandomNumberGenerator.new()

func build(g):
	land = g.land
	rng.seed = 4242
	var keep := [land.MIRA,land.PORT,land.START]
	keep.append_array(land.CHESTS)
	keep.append_array(land.BEACONS)
	keep.append_array(g.satchel.SITES)
	keep.append_array(g.village.SITES)
	keep.append_array(g.brina.TRACKS)
	for spot in [Vector3(-6.6,0,-127.5),Vector3(-8.2,0,-97),Vector3(-3.6,0,-165.4),Vector3(2.7,0,-171),Vector3(0,0,-176)]:
		keep.append(spot)
	for zone in ZONES:
		var made := 0
		var tries := 0
		while made<zone[1] and tries<400:
			tries += 1
			var side := -1. if rng.randf()<.5 else 1.
			var at := Vector3(side*rng.randf_range(3.7,6.4),0,rng.randf_range(zone[0].x,zone[0].y))
			if not vacant(at,keep):
				continue
			made += 1
			var kind: int = zone[2][rng.randi()%zone[2].size()]
			stand(kind,at,PI*.5+rng.randf_range(-.2,.2) if kind==FENCE else rng.randf()*TAU)
			# Company: a smaller thing or two beside the first.
			for i in 0 if kind==FENCE else rng.randi_range(0,2):
				var near := at+Vector3.FORWARD.rotated(Vector3.UP,rng.randf()*TAU)*rng.randf_range(1.05,1.3)
				if absf(near.x)>3.5 and vacant(near,keep,.95):
					stand(JAR if rng.randf()<.5 else kind,near,rng.randf()*TAU)
	sew()

func vacant(at: Vector3,keep: Array,apart:=2.2) -> bool:
	for block in land.blockers:
		if Vector2(at.x-block.x,at.z-block.z).length()<block.y+.7:
			return false
	for point in keep:
		if Vector2(at.x-point.x,at.z-point.z).length()<2.7:
			return false
	for lamp in land.lamps:
		if at.distance_to(lamp)<1.15:
			return false
	for prop in props:
		if at.distance_to(prop.at)<apart:
			return false
	return true

func stand(kind: int,at: Vector3,turn: float):
	var place := Transform3D(Basis(Vector3.UP,turn),at)
	var pieces := []
	var wood: String = WOOD[rng.randi()%WOOD.size()]
	match kind:
		CRATE:
			var s := rng.randf_range(.72,.9)
			for side in 4:
				var wall := Basis(Vector3.UP,side*PI*.5)
				for i in 3:
					pieces.append(board(wall,Vector3(0,s*(.18+.32*i),s*.46),Vector3(s*.94,s*.29,.05),wood))
				pieces.append(board(wall,Vector3(s*.45,s*.5,s*.45),Vector3(.1,s,.1),"493137"))
			for i in 3:
				pieces.append(board(Basis.IDENTITY,Vector3(s*.32*(i-1),s,0),Vector3(s*.3,.05,s*.98),wood))
		BARREL:
			var tall := rng.randf_range(.86,1.02)
			for i in 10:
				var wall := Basis(Vector3.UP,i*TAU/10.)
				for half in [-1,1]:
					pieces.append(board(wall*Basis(Vector3.RIGHT,half*.13),Vector3(0,tall*(.5+.25*half),.315),Vector3(.215,tall*.52,.05),WOOD[(i+int(tall*50.))%4]))
			for y in [.24,.76]:
				pieces.append(["ring",Transform3D(Basis.from_scale(Vector3(.74,.055,.74)),Vector3(0,tall*y,0)),Color("2f2a2c"),0.])
			pieces.append(["ring",Transform3D(Basis.from_scale(Vector3(.6,.05,.6)),Vector3(0,tall*.95,0)),Color(wood),.3])
		JAR:
			var size := rng.randf_range(.75,1.15)
			var clay := Color(CLAY[rng.randi()%3])
			for i in 6:
				for part in ["low","high"]:
					pieces.append([part,Transform3D(Basis(Vector3.UP,i*TAU/6.).scaled(Vector3.ONE*size),Vector3.ZERO),clay.darkened(.08*(i%2)),0.])
		FENCE:
			for side in [-1,1]:
				pieces.append(board(Basis.IDENTITY,Vector3(side*.86,.56,0),Vector3(.12,1.12,.12),"493137"))
			for y in [.36,.84]:
				pieces.append(board(Basis.IDENTITY,Vector3(0,y,.07),Vector3(1.9,.1,.05),"422f30"))
			for i in 5:
				pieces.append(board(Basis(Vector3.BACK,rng.randf_range(-.07,.07)),Vector3(-.6+.3*i,.52,.12),Vector3(.15,rng.randf_range(.88,1.1),.04),wood))
	var prop := {"kind":kind,"at":at,"turn":turn,"parts":[],"broken":false,"since":0.,"spent":false}
	for piece in pieces:
		prop.parts.append({"mesh":piece[0],"rest":place*piece[1],"tint":piece[2],"finish":piece[3]})
	props.append(prop)

func board(wall: Basis,at: Vector3,size: Vector3,tint: String) -> Array:
	return ["box",Transform3D(wall*Basis.from_scale(size),Basis(Vector3.UP,wall.get_euler(EULER_ORDER_YXZ).y)*at),Color(tint),.3]

# One draw for all pieces of a shape within the same stretch of road.
func sew():
	var lots := {}
	for prop in props:
		for part in prop.parts:
			var key := part.mesh+str(floori(prop.at.z/24.)) as String
			if not lots.has(key):
				lots[key] = []
			lots[key].append(part)
	for key in lots:
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_colors = true
		multi.use_custom_data = true
		multi.mesh = shape(lots[key][0].mesh)
		multi.instance_count = lots[key].size()
		for i in lots[key].size():
			var part: Dictionary = lots[key][i]
			part.sheet = multi
			part.slot = i
			multi.set_instance_transform(i,part.rest)
			multi.set_instance_color(i,part.tint)
			multi.set_instance_custom_data(i,Color(part.finish,0,0))
		# Pieces fly a little outside the resting bounds.
		var node := MultiMeshInstance3D.new()
		node.multimesh = multi
		node.material_override = land.scenery.lit
		node.custom_aabb = multi.get_aabb().grow(3.)
		node.visibility_range_end = 46.
		land.add_child(node)
		sheets[key] = node

static func shape(id: String) -> Mesh:
	if id=="box":
		return BoxMesh.new()
	if id=="ring":
		var hoop := CylinderMesh.new()
		hoop.top_radius = .5
		hoop.bottom_radius = .5
		hoop.height = 1.
		hoop.radial_segments = 14
		hoop.rings = 0
		return hoop
	# A sixth of a turned jar, with a thickness that shows once it is broken.
	var line := [[.0,.17],[.12,.27],[.3,.36],[.46,.38]] if id=="low" else [[.46,.38],[.62,.33],[.74,.2],[.82,.17],[.9,.23]]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_smooth_group(-1)
	for j in line.size()-1:
		for k in 2:
			var corner := []
			for thick in [0.,.035]:
				for pair in [[j,k],[j,k+1],[j+1,k+1],[j+1,k]]:
					var a: float = (pair[1]/2.-.5)*TAU/6.
					var r: float = line[pair[0]][1]-thick
					corner.append(Vector3(sin(a)*r,line[pair[0]][0],cos(a)*r))
			for q in [[0,3,2,1],[4,5,6,7],[0,1,5,4],[3,7,6,2],[0,4,7,3],[1,2,6,5]]:
				for i in [0,1,2,0,2,3]:
					tool.add_vertex(corner[q[i]])
	tool.generate_normals()
	return tool.commit()

# Called with the solo simulation. Waves carry both the blow and the Echo.
func tick(g,dt: float):
	clock += dt
	if not g.descent.level and not g.spirit:
		for wave in g.impact.waves:
			if wave.age<(g.impact.LIFT if wave.echo else g.impact.CONTACT):
				continue
			var reach: float = g.impact.extent(wave.age,wave.radius) if wave.echo else wave.radius*.8+.35
			for prop in props:
				if prop.broken or absf(prop.at.z-wave.origin.z)>reach+1.:
					continue
				var away: Vector3 = (prop.at-wave.origin).slide(Vector3.UP)
				if away.length()>reach+RADIUS[prop.kind]*.5:
					continue
				if wave.echo or away.length()<.9 or away.normalized().dot(g.facing)>.35:
					shatter(g,prop,away.normalized())
		if g.roll>0.:
			for prop in props:
				if not prop.broken and prop.at.distance_to(g.hero.position)<RADIUS[prop.kind]+.45:
					shatter(g,prop,g.facing)
	for i in range(moving.size()-1,-1,-1):
		if fly(moving[i],dt):
			moving.remove_at(i)
	if fmod(clock,2.)<dt:
		for prop in props:
			if prop.broken and clock-prop.since>RETURN and prop.at.distance_to(g.hero.position)>40.:
				prop.broken = false
				for part in prop.parts:
					part.pose = part.rest
					part.sheet.set_instance_transform(part.slot,part.rest)

func shatter(g,prop: Dictionary,away: Vector3):
	prop.broken = true
	prop.since = clock
	var heart: Vector3 = prop.at+Vector3.UP*.45
	var wreck := {"age":0.,"parts":prop.parts}
	for part in prop.parts:
		var spot: Vector3 = part.rest*Vector3(0,.65 if part.mesh in ["low","high"] else 0.,.3 if part.mesh in ["low","high"] else 0.)
		var out: Vector3 = (spot-heart).normalized()
		part.pose = part.rest
		part.speed = away*randf_range(1.6,4.4)+out*randf_range(.8,2.6)+Vector3.UP*randf_range(1.,3.8)
		part.axis = Vector3(randf()-.5,randf()-.5,randf()-.5).normalized()
		part.spin = randf_range(-11.,11.)
		part.mid = part.rest.affine_inverse()*spot
		part.still = false
	moving.append(wreck)
	# Older wreckage settles at once, so a phone never moves too many pieces.
	while moving.size()>5:
		moving[0].age = REST+1.
		fly(moving[0],0.)
		moving.pop_front()
	if prop.kind==JAR:
		Foley.at(land,prop.at,"echo",-7.,1.75)
		Foley.at(land,prop.at,"latch",-4.,1.5)
	else:
		Foley.at(land,prop.at,"blow_body",0.,1.25)
		Foley.at(land,prop.at,"latch",2.,.62)
	g.heft.kick(g.camera,.13,away)
	if prop.spent:
		return
	prop.spent = true
	var luck := randf()
	if luck<.3:
		g.loot.lay(g,{"id":-1,"coins":randi_range(1,3),"at":prop.at+away*.7,"level":0},prop.at)
	elif luck<.42:
		g.loot.lay(g,{"id":g.loot.DROP,"coins":0,"at":prop.at+away*.7,"level":0},prop.at)

# True once nothing of it is left to move.
func fly(wreck: Dictionary,dt: float) -> bool:
	wreck.age += dt
	var sink: float = wreck.age-REST
	for part in wreck.parts:
		if sink>1.:
			part.pose = Transform3D(Basis.from_scale(Vector3.ZERO),part.rest.origin)
			part.sheet.set_instance_transform(part.slot,part.pose)
			continue
		if part.still and sink<0.:
			continue
		var pose: Transform3D = part.pose
		var middle := pose*part.mid as Vector3
		if part.still:
			middle.y -= dt*.35
		else:
			part.speed.y -= FALL*dt
			middle += part.speed*dt
			var turn := Basis(part.axis,part.spin*dt)
			pose.basis = turn*pose.basis
			if middle.y<.07:
				middle.y = .07
				part.speed = Vector3(part.speed.x*.45,-part.speed.y*.28,part.speed.z*.45)
				part.spin *= .45
				if part.speed.length()<.75:
					part.still = true
					pose.basis = flat(pose.basis,part.mesh)
		pose.origin = middle-pose.basis*part.mid
		part.pose = pose
		part.sheet.set_instance_transform(part.slot,pose)
	return sink>1.

# Lay a board on its broad side when it comes to rest.
static func flat(b: Basis,id: String) -> Basis:
	if id!="box":
		return b
	var size := b.get_scale()
	var thin := size.min_axis_index()
	var up := b[thin].normalized()
	var goal := Vector3.UP if up.y>=0. else Vector3.DOWN
	if up.cross(goal).length()<.001:
		return b
	return Basis(up.cross(goal).normalized(),up.angle_to(goal)*.93)*b

# Whole things are in the way, broken ones are not.
func hold(target: Vector3) -> Vector3:
	for prop in props:
		if prop.broken or absf(prop.at.z-target.z)>1.2:
			continue
		var flat_gap := Vector3(target.x-prop.at.x,0,target.z-prop.at.z)
		var r: float = RADIUS[prop.kind]
		if flat_gap.length()<r:
			var push := flat_gap.normalized()*r if flat_gap.length()>.001 else Vector3.RIGHT*r
			target.x = prop.at.x+push.x
			target.z = prop.at.z+push.z
	return target
