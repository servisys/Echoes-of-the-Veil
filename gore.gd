extends RefCounted

# Steel in flesh: cuts that stay on the body, blood in the air and on the
# ground, limbs that come off, bodies that remain. It only shows what the
# fight has already decided: no timer, reach or damage changes here.
const Foley = preload("res://foley.gd")
const GRAIN = preload("res://assets/materials/gore.webp")
# Models with parts of their own in gore.glb.
const FLESH := ["husk","grave","rune","pine","bell","name","dusk","herald"]
const JOINT := {"Head":["Head","neck_01"],"Arm":["upperarm_r","clavicle_r"],"Arml":["upperarm_l","clavicle_l"],"Leg":["calf_r","thigh_r"],"Legl":["calf_l","thigh_l"],"Half":["spine_01","pelvis"]}
# Bones a blade can meet and the thickness of the body there. Arms and legs
# count for less, so that a blow at the trunk is seen on the trunk.
const TARGETS := [["Head",.10],["neck_01",.07],["spine_03",.15],["spine_02",.14],["spine_01",.14],["pelvis",.15],["upperarm_l",-.06],["upperarm_r",-.06],["thigh_l",.03],["thigh_r",.03]]
const STAINS := 150
const PIECES := 24
const BODIES := 6
const REST := 45.
static var shapes := {}
static var stuff := {}
var land: Node3D
var clock := 0.
var bodies := []
var loose := []
var wounded := []
var pool: MultiMesh
var next := 0
var turn := 0
var order := ["Head","Half","Belly","Arm","Leg","Half","Head","Arml"]
# The camera leans in when a body comes apart.
var close := 0.
# Time thickens for a moment on the blows that deserve it.
const THICK := .26
var slow_until := 0
var lens: Control
# Fresh pools the hero can step into: place, size, birth.
var pools := []
var soles := 0.
var tread := 0.
var foot := 1.
var last := Vector3.ZERO

static func shape(id: String) -> Mesh:
	if shapes.is_empty():
		var scene: Node3D = load("res://assets/characters/gore.glb").instantiate()
		for mesh: MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
			shapes[String(mesh.name)] = mesh.mesh
		scene.free()
	return shapes.get(id)

static func meat() -> StandardMaterial3D:
	if not stuff.has("meat"):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.roughness = .22
		m.metallic_specular = .7
		m.emission_enabled = true
		m.emission = Color(.05,.004,.004)
		stuff.meat = m
	return stuff.meat

static func drop() -> Mesh:
	if not stuff.has("drop"):
		var ball := SphereMesh.new()
		ball.radius = .0062
		ball.height = .066
		ball.radial_segments = 5
		ball.rings = 3
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(.42,.005,.010)
		m.roughness = .16
		m.emission_enabled = true
		m.emission = Color(.11,.001,.002)
		ball.material = m
		stuff.drop = ball
	return stuff.drop

static func sheet() -> Mesh:
	if not stuff.has("sheet"):
		var plane := PlaneMesh.new()
		plane.subdivide_width = 13
		plane.subdivide_depth = 3
		plane.custom_aabb = AABB(Vector3(-1.2,-1.6,-2.),Vector3(2.4,2.6,2.4))
		stuff.sheet = plane
	return stuff.sheet

# Living flesh under the look: not a ghost, not the bell, not a borrowed hero.
static func bleeds(actor: Node3D) -> bool:
	var look = actor.get("look")
	return look!=null and look.visible and look.kind in FLESH and not look.has_meta("ghost")

func setup(where: Node3D):
	land = where
	pace(1.)
	pool = MultiMesh.new()
	pool.transform_format = MultiMesh.TRANSFORM_3D
	pool.use_custom_data = true
	var tile := PlaneMesh.new()
	tile.size = Vector2.ONE*2.
	pool.mesh = tile
	pool.instance_count = STAINS
	for i in STAINS:
		pool.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3.DOWN*50.))
		pool.set_instance_custom_data(i,Color(0,1e6,0,0))
	var ground := MultiMeshInstance3D.new()
	ground.name = "Stains"
	ground.multimesh = pool
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground.custom_aabb = AABB(Vector3(-400,-60,-500),Vector3(800,120,1000))
	var m := ShaderMaterial.new()
	m.shader = preload("res://stain.gdshader")
	m.set_shader_parameter("grain",GRAIN)
	ground.material_override = m
	stuff.stain = m
	land.add_child(ground)

func stain(place: Vector3,size: float,drops:=0.,delay:=0.,spread:=0.,along:=Vector3.ZERO):
	var turned := Basis(Vector3.UP,randf()*TAU).scaled(Vector3(size,1.,size))
	if along.length()>.01:
		turned = Basis(Vector3.UP,atan2(along.x,along.z))*Basis.from_scale(Vector3(size*.62,1.,size*1.3))
	pool.set_instance_transform(next,Transform3D(turned,place+Vector3.UP*(.066+next*.0003)))
	pool.set_instance_custom_data(next,Color(randf(),clock+delay,spread,drops))
	if size>=.55:
		pools.append([place,size*.62,clock+delay+spread*.3])
		if pools.size()>16:
			pools.pop_front()
	next = (next+1)%STAINS

# Drops in the air. They land as stains where they would really fall.
func spray(point: Vector3,direction: Vector3,amount: int,force: float,floor_: float,width:=34.):
	var fx := CPUParticles3D.new()
	fx.amount = amount*2
	fx.lifetime = .85
	fx.one_shot = true
	fx.explosiveness = .94
	fx.direction = direction
	fx.spread = width
	fx.initial_velocity_min = force*.35
	fx.initial_velocity_max = force
	fx.gravity = Vector3.DOWN*11.
	fx.particle_flag_align_y = true
	fx.scale_amount_min = .25
	fx.scale_amount_max = 2.1
	fx.mesh = drop()
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fx.position = point
	fx.finished.connect(fx.queue_free)
	land.add_child(fx)
	for i in clampi(amount/11,1,10):
		var v := direction.normalized().rotated(Vector3.UP,randf_range(-.6,.6))*force*randf_range(.3,.85)
		var high := maxf(.05,point.y-floor_)
		var time := (v.y+sqrt(maxf(0.,v.y*v.y+22.*high)))/11.
		stain(Vector3(point.x+v.x*time,floor_,point.z+v.z*time),randf_range(.22,.6),randf_range(.4,1.),time,0.,Vector3(v.x,0,v.z))

func mist(point: Vector3,size: float):
	var fx := MeshInstance3D.new()
	if not stuff.has("puff"):
		stuff.puff = QuadMesh.new()
		stuff.puff.custom_aabb = AABB(Vector3.ONE*-1.3,Vector3.ONE*2.6)
	fx.mesh = stuff.puff
	var m := haze()
	fx.material_override = m
	fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fx.position = point
	land.add_child(fx)
	fx.scale = Vector3.ONE*size
	var tween := fx.create_tween()
	tween.tween_method(func(t: float): m.set_shader_parameter("age",t),0.,1.,.75)
	tween.tween_callback(fx.queue_free)

static func haze() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://mist.gdshader")
	m.set_shader_parameter("grain",GRAIN)
	m.set_shader_parameter("seed",randf())
	return m

# Torn pieces that fly and stay on the ground.
func gibs(point: Vector3,way: Vector3,amount: int,floor_: float,size:=1.):
	for i in amount:
		var bit := MeshInstance3D.new()
		bit.mesh = shape("Gib%d"%(i%3))
		bit.material_override = meat()
		land.add_child(bit)
		bit.position = point+Vector3(randf_range(-.15,.15),randf_range(-.15,.2),randf_range(-.15,.15))
		bit.scale = Vector3.ONE*size*randf_range(.7,1.35)
		var speed := (way*randf_range(.4,1.5)+Vector3.UP*randf_range(.5,1.6)).rotated(Vector3.UP,randf_range(-1.1,1.1))*randf_range(2.2,4.2)
		loose.append({"node":bit,"speed":speed,"spin":Vector3(randf_range(-1,1),randf_range(-1,1),randf_range(-1,1))*13.,"floor":floor_+.035,"age":0.,"drip":0. if i%2 else 9.,"still":false})

func thicken(time: float):
	if Foley.silent:
		return
	slow_until = maxi(slow_until,Time.get_ticks_msec()+int(time*1000.))
	pace(THICK)

# More steps of a shorter time, so that slow motion stays smooth.
static func pace(rate: float):
	Engine.time_scale = rate
	Engine.physics_ticks_per_second = int(60./rate)

static func veil() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://splash.gdshader")
	m.set_shader_parameter("grain",GRAIN)
	m.set_shader_parameter("seed",randf())
	return m

func splash(point: Vector3,direction: Vector3,size: float):
	for i in 3 if size>1.1 else 2:
		var fx := MeshInstance3D.new()
		fx.mesh = sheet()
		var m := veil()
		fx.material_override = m
		fx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		land.add_child(fx)
		fx.position = point
		if direction.cross(Vector3.UP).length()>.05:
			fx.look_at(point+direction)
		fx.rotate_object_local(Vector3.BACK,randf_range(-.9,.9)+i*1.3)
		fx.scale = Vector3.ONE*size*randf_range(.8,1.15)
		var tween := fx.create_tween()
		tween.tween_method(func(t: float): m.set_shader_parameter("age",t),0.,1.,.46+.1*i)
		tween.tween_callback(fx.queue_free)

# Where the steel meets the body, on the surface that faces the attacker.
func touch(look,from: Vector3,to: Vector3,toward: Vector3) -> Dictionary:
	var best := {}
	var least := INF
	var size: float = look.global_basis.get_scale().y
	for spec in TARGETS:
		var bone: int = look.skeleton.find_bone(spec[0])
		if bone<0 or look.lost.has(spec[0]):
			continue
		var pose: Transform3D = look.skeleton.global_transform*look.skeleton.get_bone_global_pose(bone)
		var heart: Vector3 = pose*Vector3(0,.07,0)
		var near := Geometry3D.get_closest_point_to_segment(heart,from,to)
		var gap: float = near.distance_to(heart)-spec[1]*size
		if gap<least:
			least = gap
			var skin: Vector3 = heart+toward*maxf(.06,absf(spec[1]))*size
			skin.y = clampf(near.y,skin.y-.10*size,skin.y+.10*size)
			best = {"bone":bone,"name":spec[0],"at":skin,"pose":pose}
	return best

func cut(look,mark: Dictionary,direction: Vector3,length: float):
	if not look.has_meta("cuts"):
		var body: MeshInstance3D = look.pieces.Pine if look.pieces.has("Pine") else (look.pieces.Hero if look.pieces.has("Hero") else look.skeleton.get_node_or_null("Body"))
		if not body:
			return
		var m := ShaderMaterial.new()
		m.shader = preload("res://blood.gdshader")
		m.set_shader_parameter("grain",GRAIN)
		m.set_shader_parameter("scale",look.global_basis.get_scale().y)
		body.material_overlay = m
		look.set_meta("cuts",[])
		look.set_meta("blood",m)
		wounded.append(look)
	var list: Array = look.get_meta("cuts")
	if list.size()>=4:
		list.pop_front()
	var inverse: Transform3D = mark.pose.affine_inverse()
	list.append({"bone":mark.bone,"at":inverse*mark.at,"along":(inverse.basis*direction).normalized(),"size":length,"born":clock})
	drench(look)

# Cuts travel with the bones they were made on.
func drench(look):
	var at := PackedVector4Array()
	var along := PackedVector4Array()
	at.resize(4)
	along.resize(4)
	var list: Array = look.get_meta("cuts")
	for i in list.size():
		var pose: Transform3D = look.skeleton.get_bone_global_pose(list[i].bone)
		var p: Vector3 = pose*list[i].at
		var d: Vector3 = (pose.basis*list[i].along).normalized()
		at[i] = Vector4(p.x,p.y,p.z,.02+clock-list[i].born)
		along[i] = Vector4(d.x,d.y,d.z,list[i].size)
	var m: ShaderMaterial = look.get_meta("blood")
	m.set_shader_parameter("at",at)
	m.set_shader_parameter("along",along)
	m.set_shader_parameter("soak",minf(.62,.32+.08*list.size()))
	m.set_shader_parameter("down",(look.skeleton.global_basis.inverse()*Vector3.DOWN).normalized())

# What the next blow will look like if it kills. Shuffled, so that nothing
# repeats twice in a row and every end is seen.
func choose() -> String:
	if turn%order.size()==0:
		var last: String = order[-1]
		order.shuffle()
		if order[0]==last:
			order.push_back(order.pop_front())
	turn += 1
	return order[(turn-1)%order.size()]

static func blunt(g) -> bool:
	var found: int = g.loot.worn[0]
	return found in [1,3,4] if found>=0 else g.satchel.weapon==2

# A blow of the hero lands. Called on the frame the fight resolves it.
func hit(g,actor: Node3D,away: Vector3,strong: bool,echo: bool,slain: bool):
	var look = actor.look
	var size: float = actor.scale.y
	var floor_ := actor.position.y
	var mark: Dictionary
	var sweep: Vector3 = away
	if echo:
		mark = touch(look,actor.position+Vector3.UP*randf_range(.7,1.5)*size,actor.position+Vector3.UP*1.2*size,-away)
		sweep = (away+Vector3.UP*.7).normalized()
	else:
		var steel: Array = g.hero.look.edge()
		sweep = steel[2]
		if g.hero.look.clip=="Thrust":
			sweep = away
		elif sweep.length()<.1:
			sweep = away.rotated(Vector3.UP,PI/2.*g.hero.hand)
		sweep = sweep.normalized()
		# The side the blade comes from is the side that opens.
		mark = touch(look,steel[0],steel[1],(-away-sweep.slide(Vector3.UP)*(0. if g.hero.look.clip=="Thrust" else .9)).normalized())
	if mark.is_empty():
		return
	var across: Vector3 = sweep.slide(away)
	across = across.normalized() if across.length()>.2 else Vector3.UP.rotated(away,randf_range(-.5,.5))
	cut(look,mark,across,.05 if g.hero.look.clip=="Thrust" and not echo else (.17 if strong else .12))
	look.jolt(sweep*.65+away*.6,1.35 if strong else .85)
	var out: Vector3 = (sweep*.8-away*.25+Vector3.UP*.45).normalized() if not echo else sweep
	spray(mark.at,out,110 if strong or slain else 60,7.2 if strong or slain else 5.4,floor_)
	mist(mark.at,1.9*size if strong or slain else 1.15*size)
	if g.hero.look.clip=="Thrust" and not echo:
		# The point comes out of the back.
		spray(mark.at+away*.34*size,(away+Vector3.UP*.12).normalized(),44,7.,floor_,16.)
		splash(mark.at+away*.3*size,(away+Vector3.UP*.1).normalized(),.8*size)
	splash(mark.at,out,(1.6 if strong or slain else 1.05)*size)
	# The edge cuts, the deciding blow reaches the bone, a mace breaks it.
	if blunt(g) and not echo:
		Foley.play(g.land,"crush",-2.5 if strong or slain else -3.,.92 if strong else 1.05)
	else:
		Foley.play(g.land,"deep" if strong or slain else "flesh",-4. if echo else (-3. if strong or slain else -1.))
	if not echo:
		g.hero.look.stain(.34 if strong else .2)
		g.hero.look.soil(.10 if slain else (.05 if strong else .025))
	if slain:
		end(g,look,away,sweep,echo,size,floor_)
	elif strong and not echo and look.kind=="husk" and not blunt(g) and not look.lost.has("upperarm_l") and failing(g,actor):
		# It keeps coming with one arm.
		sever(look,"Arml",sweep*2.4+away*.8+Vector3.UP*2.6,size,floor_)
		close = maxf(close,.5)

static func failing(g,actor: Node3D) -> bool:
	for key in g.foes:
		if g.foes[key].actor==actor:
			return g.remaining[key]<.55*g.encounter.full(g,g.foes[key])
	return false

func end(g,look,away: Vector3,sweep: Vector3,echo: bool,size: float,floor_: float):
	var kill: String = g.hero.look.ending if not echo else ""
	var clip := "Death"
	if echo:
		clip = "Backfall"
		var chest: Vector3 = look.global_position+Vector3.UP*1.2*size
		if turn%2:
			clip = "Collapse"
			sever(look,"Half",(away*1.2+Vector3.UP*1.3)*3.2,size,floor_)
		else:
			for part in ["Arm" if randf()<.5 else "Arml","Leg","Head"]:
				sever(look,part,(away*randf_range(.7,1.3)+Vector3.UP*randf_range(.6,1.2)).rotated(Vector3.UP,randf_range(-.8,.8))*3.4,size,floor_)
		turn += 1
		gibs(chest,away,7,floor_,size)
		spray(chest,(away*.5+Vector3.UP).normalized(),90,7.5,floor_,60.)
	elif blunt(g):
		# A heavy head does not cut: the skull gives way.
		clip = "Backfall"
		var skull: Vector3 = look.global_position+Vector3.UP*1.6*size
		sever(look,"Head",Vector3.ZERO,size,floor_,true)
		gibs(skull,away,6,floor_,.8*size)
		spray(skull,(away+Vector3.UP*.5).normalized(),110,7.5,floor_,50.)
	else:
		match kill:
			"Head":
				clip = "Topple"
				sever(look,"Head",sweep*2.1+away*1.1+Vector3.UP*3.1,size,floor_)
				if randf()<.4:
					sever(look,"Arml",away*2.6+Vector3.UP*1.8-sweep,size,floor_)
			"Half":
				clip = "Collapse"
				sever(look,"Half",sweep*1.5+away*1.7+Vector3.UP*2.3,size,floor_)
				gibs(look.global_position+Vector3.UP*1.05*size,sweep,3,floor_,size)
			"Belly":
				clip = "Clutch"
				spill(look)
				gibs(look.global_position+Vector3.UP*size,sweep,2,floor_,.8*size)
			"Arm","Arml":
				clip = "Topple" if randf()<.5 else "Backfall"
				sever(look,kill,sweep*2.4+away*.8+Vector3.UP*2.4,size,floor_)
				if randf()<.45:
					sever(look,"Head",away*1.9+Vector3.UP*2.9,size,floor_)
			"Leg":
				clip = "Collapse"
				sever(look,"Leg",sweep*2.+away*.6+Vector3.UP*1.4,size,floor_)
			_:
				clip = "Clutch" if randf()<.4 else "Backfall"
	look.ending = clip
	Foley.after(g.land,.16,look.global_position,"gush",-4.)
	# The blow carries the body back, out of the hero's feet.
	if kill or echo:
		close = 1.
	if lens:
		lens.spatter(5 if kill in ["Head","Half"] or echo else 2)
	if kill in ["Head","Half"] or g.foes.size()<=1:
		thicken(.5)
	bodies.append({"look":look,"age":0.,"drift":away*(1.5 if clip in ["Topple","Clutch"] else .7),"floor":floor_,"pooled":0,"size":size})
	while bodies.size()>BODIES:
		sink(bodies.pop_front().look)

func sink(look):
	if not is_instance_valid(look) or not look.is_inside_tree():
		return
	wounded.erase(look)
	var tween: Tween = look.create_tween()
	tween.tween_property(look,"position:y",look.position.y-1.2,2.2).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(look.queue_free)

# The bone shrinks to nothing, a stump closes the gap, the part flies off.
func sever(look,part: String,speed: Vector3,size: float,floor_: float,crushed:=false):
	var names: Array = JOINT[part]
	var skeleton: Skeleton3D = look.skeleton
	var bone := skeleton.find_bone(names[0])
	var above := skeleton.find_bone(names[1])
	if bone<0 or above<0 or look.lost.has(names[0]):
		return
	var left := part.ends_with("l")
	var mesh := shape("%s_%s"%[look.kind,part.trim_suffix("l")])
	if not mesh:
		return
	var pose: Transform3D = skeleton.global_transform*skeleton.get_bone_global_pose(bone)
	var rest: Transform3D = skeleton.global_transform*skeleton.get_bone_global_rest(bone)
	if crushed:
		mesh = null
	var drawn := MeshInstance3D.new()
	drawn.mesh = mesh
	if mesh:
		drawn.set_surface_override_material(0,look.skin())
		drawn.set_surface_override_material(1,meat())
	if left:
		drawn.scale.x = -1.
	var chunk := Node3D.new()
	chunk.add_child(drawn)
	land.add_child(chunk)
	# Parts are modelled in the rest pose; carry the bone's turn over to them.
	var turned := (pose.basis.orthonormalized()*rest.basis.orthonormalized().inverse())*skeleton.global_basis.orthonormalized()
	chunk.global_transform = Transform3D(turned.scaled(Vector3.ONE*look.global_basis.get_scale().y),pose.origin)
	loose.append({"node":chunk,"speed":speed,"spin":Vector3(randf_range(-1,1),randf_range(-1,1),randf_range(-1,1)).normalized()*(randf_range(2.5,4.) if part=="Half" else randf_range(6.,11.)),"floor":floor_+(.095 if part=="Head" else (.14 if part=="Half" else .055))*size,"flat":part=="Half","age":0.,"drip":0.,"still":false})
	if part in ["Arm","Half"] and is_instance_valid(look.weapon) and look.weapon.is_inside_tree():
		# The hand opens and the weapon falls on its own.
		var steel: Transform3D = look.weapon.global_transform
		var arm := Node3D.new()
		land.add_child(arm)
		arm.global_transform = steel
		for child in look.weapon.get_children():
			child.reparent(arm)
		loose.append({"node":arm,"speed":speed*.6+Vector3(randf_range(-1,1),.6,randf_range(-1,1)),"spin":Vector3(3,1,4),"floor":floor_+.05,"age":0.,"drip":9.,"still":false,"flat":true})
	look.lose(names[0])
	var hook := BoneAttachment3D.new()
	skeleton.add_child(hook)
	hook.bone_name = names[1]
	var joint: Vector3 = skeleton.get_bone_rest(bone).origin
	var axis := joint.normalized() if joint.length()>.01 else Vector3.UP
	var seat := Node3D.new()
	hook.add_child(seat)
	var side := axis.cross(Vector3(.3,.1,.9)).normalized()
	seat.transform = Transform3D(Basis(side,axis,side.cross(axis)),joint-axis*.015)
	var stump := MeshInstance3D.new()
	stump.mesh = shape("Stump")
	stump.material_override = meat()
	stump.scale = Vector3.ONE*(.088 if part=="Head" else (.15 if part=="Half" else .082))
	seat.add_child(stump)
	var jet := CPUParticles3D.new()
	jet.amount = 200
	jet.lifetime = .75
	jet.one_shot = true
	jet.explosiveness = .0
	jet.lifetime_randomness = .3
	jet.local_coords = false
	jet.direction = Vector3.UP
	jet.spread = 13.
	jet.initial_velocity_min = 1.6
	jet.initial_velocity_max = 6.
	jet.gravity = Vector3.DOWN*10.
	jet.particle_flag_align_y = true
	jet.scale_amount_min = .6
	jet.scale_amount_max = 2.2
	jet.mesh = drop()
	jet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	jet.one_shot = false
	seat.add_child(jet)
	var tween := jet.create_tween()
	for i in 7:
		tween.tween_property(jet,"initial_velocity_max",1.7,.22)
		tween.tween_property(jet,"initial_velocity_max",5.6-i*.6,.11)
	tween.tween_callback(func(): jet.emitting = false)
	for i in 8:
		stain(Vector3(pose.origin.x,floor_,pose.origin.z)+Vector3(randf_range(-1.,1.),0,randf_range(-1.,1.)),randf_range(.25,.62),.7,.3+i*.22)
	Foley.play(land,"sever",-3.5,.9 if part=="Head" else 1.)

# An opened belly lets go of what it held.
func spill(look):
	var hook := BoneAttachment3D.new()
	look.skeleton.add_child(hook)
	hook.bone_name = "spine_01"
	var bone: int = look.skeleton.find_bone("spine_01")
	var seat := Node3D.new()
	hook.add_child(seat)
	# Upright in the rest pose, on the front of the belt.
	seat.transform = Transform3D(look.skeleton.get_bone_global_rest(bone).basis.orthonormalized().inverse(),Vector3.ZERO)
	var loops := MeshInstance3D.new()
	loops.mesh = shape("Entrails")
	loops.material_override = meat()
	loops.position = Vector3(0,.05,.17)
	loops.scale = Vector3(1.,.15,.5)
	seat.add_child(loops)
	look.set_meta("belly",loops)
	loops.create_tween().tween_property(loops,"scale",Vector3.ONE*1.15,.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# A blow lands on the hero.
func hurt(g,from: Vector3):
	var away: Vector3 = (g.hero.position-from).slide(Vector3.UP).normalized()
	var chest: Vector3 = g.hero.position+Vector3.UP*randf_range(1.05,1.45)
	spray(chest,(away+Vector3.UP*.4).normalized(),46,5.4,g.hero.position.y)
	splash(chest,(away+Vector3.UP*.3).normalized(),1.)
	mist(chest,1.1)
	g.hero.look.soil(.06)
	if lens:
		lens.spatter(2)
	Foley.play(g.land,"flesh",-7.,.9)

func tick(g,dt: float):
	clock += dt
	close = maxf(0.,close-dt*1.05)
	if slow_until and Time.get_ticks_msec()>slow_until:
		slow_until = 0
		pace(1.)
	if not lens and g.get("hud"):
		lens = preload("res://lens.gd").new()
		g.hud.add_child(lens)
		g.hud.move_child(lens,0)
	walk(g,dt)
	if stuff.has("stain"):
		stuff.stain.set_shader_parameter("clock",clock)
	for i in range(wounded.size()-1,-1,-1):
		var look = wounded[i]
		if not is_instance_valid(look):
			wounded.remove_at(i)
		elif look.is_inside_tree():
			drench(look)
	for i in range(bodies.size()-1,-1,-1):
		var body = bodies[i]
		var look = body.look
		if not is_instance_valid(look):
			bodies.remove_at(i)
			continue
		body.age += dt
		if body.age<.6 and look.get_parent()==land:
			look.position += body.drift*dt
		if body.pooled==0 and body.age>1.5:
			body.pooled = 1
			var heart: Vector3 = (look.skeleton.global_transform*look.skeleton.get_bone_global_pose(look.skeleton.find_bone("pelvis" if look.lost.has("spine_01") else "spine_02"))).origin
			stain(Vector3(heart.x,body.floor,heart.z),1.8*body.size,0.,0.,8.)
			var cuts: Array = look.get_meta("cuts",[])
			if look.lost.size():
				var end_: Vector3 = (look.skeleton.global_transform*look.skeleton.get_bone_global_pose(look.skeleton.find_bone(look.lost.keys()[0]))).origin
				stain(Vector3(end_.x,body.floor,end_.z),1.1*body.size,0.,.1,6.)
			if look.has_meta("belly"):
				var loops: Node3D = look.get_meta("belly")
				var heap := MeshInstance3D.new()
				heap.mesh = shape("Heap")
				heap.material_override = meat()
				land.add_child(heap)
				var at := loops.global_position
				heap.position = Vector3(at.x,body.floor,at.z)
				heap.rotation.y = randf()*TAU
				heap.scale = Vector3.ONE*1.25*body.size
				loose.append({"node":heap,"age":0.,"still":true})
		# The dead do not need to be redrawn wet for ever.
		if body.age>4.:
			wounded.erase(look)
		if body.age>REST or look.global_position.distance_to(g.hero.position)>55.:
			sink(look)
			bodies.remove_at(i)
	for i in range(loose.size()-1,-1,-1):
		var part = loose[i]
		part.age += dt
		if part.age>REST or i<loose.size()-PIECES:
			part.node.queue_free()
			loose.remove_at(i)
			continue
		if part.still:
			continue
		var node: Node3D = part.node
		part.speed.y -= 12.*dt
		node.position += part.speed*dt
		var turning: float = part.spin.length()
		if turning>.05:
			node.global_basis = Basis(part.spin/turning,turning*dt)*node.global_basis
		if part.age>=part.drip and part.drip<2. and node.position.y>part.floor+.1:
			part.drip = part.age+.09
			stain(Vector3(node.position.x,part.floor-.05,node.position.z),randf_range(.10,.24),.8,.25)
		if node.position.y<=part.floor:
			node.position.y = part.floor
			if part.speed.y<-1.4:
				stain(Vector3(node.position.x,part.floor-.05,node.position.z),randf_range(.22,.42),.4)
				Foley.at(land,node.global_position,"blow_body",-9.,1.3)
			part.speed = Vector3(part.speed.x*.55,-part.speed.y*.28,part.speed.z*.55)
			part.spin *= .5
			if part.get("flat",false):
				# Steel ends up lying down.
				var up: Vector3 = node.global_basis.y.normalized()
				var lie := up.slide(Vector3.UP)
				if lie.length()>.05 and up.cross(lie).length()>.001:
					node.global_basis = Basis(up.cross(lie).normalized(),minf(.7,up.angle_to(lie)))*node.global_basis
			if part.speed.length()<.5:
				part.still = part.age>.6 or not part.get("flat",false)
				if part.still:
					stain(Vector3(node.position.x,part.floor-.05,node.position.z),.3,0.,0.,5.)

# Soles pick up blood and leave it, step after step.
func walk(g,dt: float):
	g.hero.look.dry(dt)
	var here: Vector3 = g.hero.position
	var gone := here.distance_to(last)
	last = here
	if gone>1.5 or g.jump>0. or g.forms.beast():
		return
	for spot in pools:
		if clock>spot[2] and clock-spot[2]<30. and here.distance_to(spot[0])<spot[1]:
			soles = 1.
			return
	if soles<=0. or gone<=0.:
		return
	tread += gone
	if tread>.74:
		tread = 0.
		foot = -foot
		var way: Vector3 = -g.hero.global_basis.z.slide(Vector3.UP).normalized()
		stain(here+way.cross(Vector3.UP)*.13*foot,.10+.06*soles,.25,0.,0.,way)
		soles -= .085

func clear():
	slow_until = 0
	pace(1.)
	if lens:
		lens.clear()
	pools.clear()
	soles = 0.
	for body in bodies:
		if is_instance_valid(body.look):
			body.look.queue_free()
	for part in loose:
		part.node.queue_free()
	bodies.clear()
	loose.clear()
	wounded.clear()
	for i in STAINS:
		pool.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3.ONE*.001),Vector3.DOWN*50.))
		pool.set_instance_custom_data(i,Color(0,1e6,0,0))
