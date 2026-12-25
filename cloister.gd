extends RefCounted

const CENTER = Vector3(0,0,-820)
const SHRINES = [Vector3(-10,0,-815),Vector3(0,0,-831),Vector3(10,0,-815)]
const ORDERS = [[0,2,1],[1,0,2],[2,1,0],[0,1,2],[1,2,0],[2,0,1]]
const NAMES = ["Cenere","Stella","Marea"]
const WORDS = ["Cenere • Ho bruciato le lettere per salvare i nomi.","Stella • Li ho incisi nel cielo, lontano dai re.","Marea • Ora il lago li pronuncia a ogni luna."]
var chamber: Node3D
var gateway: Node3D
var gems := []
var seals := []
var clock := 0.0
var wakes: Array[MeshInstance3D] = []
var ages := PackedFloat32Array()
var cursor := 0
const LIFETIME := .92

func inside(game) -> bool:
	return game.spirit and absf(game.hero.position.z-CENTER.z)<120.

func restore(game):
	if inside(game):
		var offset: Vector3 = game.hero.position-CENTER
		offset.y = 0
		game.hero.position = CENTER+offset.limit_length(16.6)
	if game.hero.position.z< -600 and not game.archive.inside(game) and not game.isle.within(game.hero.position) and not game.sea.within(game.hero.position) and not (game.spirit and game.discovered and game.path.owned[1]):
		game.hero.position = game.land.ABBEY

func ring(parent,pos,r,tint):
	var mesh := TorusMesh.new()
	mesh.inner_radius = r-.052
	mesh.outer_radius = r+.052
	mesh.rings = 48
	mesh.ring_segments = 5
	var hoop := MeshInstance3D.new()
	hoop.mesh = mesh
	hoop.material_override = tint
	hoop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(hoop)
	hoop.position = pos
	return hoop

func arcade(land):
	var blocks := MultiMesh.new()
	blocks.transform_format = MultiMesh.TRANSFORM_3D
	blocks.use_colors = true
	blocks.mesh = BoxMesh.new()
	var stone := StandardMaterial3D.new()
	stone.vertex_color_use_as_albedo = true
	blocks.mesh.material = stone
	blocks.instance_count = 16*2*7
	var index := 0
	for i in 16:
		var frame := Basis(Vector3.UP,(i+.5)*TAU/16)
		for side in [-1,1]:
			var last := Vector3(side*3.9,3.8,-19.62)
			for j in range(1,8):
				var t := j/7.
				var next := Vector3(side*3.9*(1.-t*t),3.8+4.8*t-t*t,-19.62)
				var delta := next-last
				var basis := Basis(Vector3.BACK,-atan2(delta.x,delta.y)).scaled_local(Vector3(.61,delta.length()*.99,.88))
				blocks.set_instance_transform(index,Transform3D(frame*basis,CENTER+frame*((last+next)*.5)))
				blocks.set_instance_color(index,Color("daa570" if j==7 else ("525886" if j%2 else "424975")))
				last = next
				index += 1
	var arches := MultiMeshInstance3D.new()
	arches.multimesh = blocks
	chamber.add_child(arches)
	var motes := CPUParticles3D.new()
	motes.amount = 190
	motes.lifetime = 7.
	motes.preprocess = 7.
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	motes.emission_box_extents = Vector3(15,.1,15)
	motes.gravity = Vector3(0,.15,0)
	motes.direction = Vector3.UP
	motes.initial_velocity_min = .1
	motes.initial_velocity_max = .6
	motes.mesh = land.primitives["stone"]
	motes.material_override = land.materials["ffcb78"]
	motes.scale_amount_min = .021
	motes.scale_amount_max = .066
	chamber.add_child(motes)
	motes.position = CENTER

func build(land):
	chamber = Node3D.new()
	land.add_child(chamber)
	var floor_node := MeshInstance3D.new()
	var surface := PlaneMesh.new()
	surface.size = Vector2(102,102)
	floor_node.mesh = surface
	var material := ShaderMaterial.new()
	material.shader = preload("res://mirror_lake.gdshader")
	floor_node.material_override = material
	chamber.add_child(floor_node)
	floor_node.position = CENTER-Vector3.UP*.012
	var tile := PlaneMesh.new()
	for i in 6:
		var wake := MeshInstance3D.new()
		wake.mesh = tile
		var foam := ShaderMaterial.new()
		foam.shader = preload("res://wake.gdshader")
		wake.material_override = foam
		wake.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wake.hide()
		chamber.add_child(wake)
		wakes.append(wake)
		ages.append(LIFETIME)
	var teal = land.materials["79fff1"]
	var gold = land.materials["ffcb78"]
	ring(chamber,CENTER+Vector3.UP*.035,16.9,teal)
	for i in 16:
		var angle := i*TAU/16
		var point := CENTER+Vector3.FORWARD.rotated(Vector3.UP,angle)*20
		var height := 6.8+1.6*cos(i*2.7)
		land.shape(chamber,point+Vector3.UP*height*.5,Vector3(1.3,height,1.3),"313657",.79)
		for y in [.45,height]:
			land.shape(chamber,point+Vector3.UP*y,Vector3(1.6,.24,1.6),"a87c55",1)
		land.shape(chamber,point+Vector3.UP*(height+1.),Vector3(.34,1.39,.34),"79fff1","stone")
		for j in 3:
			var peak := point-CENTER
			peak = peak.rotated(Vector3.UP,j*.12)*2.1
			var rock = land.shape(chamber,CENTER+peak+Vector3.DOWN*3,Vector3(11,10+sin(i*6.8+j)*6,12),"28304b","stone")
			rock.rotation.z = .56*cos(i+j)
	arcade(land)
	for i in 4:
		var pos: Vector3 = SHRINES[i] if i<3 else CENTER
		ring(chamber,pos+Vector3.UP*.07,2.1,teal)
		var orb = land.shape(chamber,pos+Vector3.UP*1.65,Vector3(.57,1.28,.57),"79fff1","stone")
		gems.append(orb)
		var sigil = ring(chamber,pos+Vector3.UP*1.65,1.1,gold)
		sigil.rotation.x = PI/2
		seals.append(sigil)
		for j in i+1:
			var a := (j-i*.5)*.51
			land.shape(sigil,Vector3(sin(a)*1.13,0,-cos(a)*1.13),Vector3(.14,.17,.43),"ffcb78","stone").rotation.y = -a

func refresh(game):
	var land = game.land
	var active := inside(game)
	land.atmosphere.sky.sky_material.set_shader_parameter("beyond",game.spirit)
	land.atmosphere.fog_density = .026 if game.spirit else land.HAZE
	land.atmosphere.fog_light_color = Color("292b56") if active else (Color("226572") if game.spirit else land.mist)
	if game.spirit and game.discovered and game.path.owned[1] and not gateway:
		gateway = ring(land,land.CHESTS[0]+Vector3.UP*1.65,1.51,land.materials["79fff1"])
		gateway.rotation.x = PI/2
	if gateway:
		gateway.visible = game.spirit and not active and game.discovered and game.path.owned[1]
	if active and not chamber:
		build(land)
	if chamber:
		chamber.visible = active
	if not active:
		for wake in wakes:
			wake.hide()
		return
	var route = ORDERS[game.path.job]
	for i in 4:
		var n: int = route.find(i) if i<3 else 3
		gems[i].material_override = land.materials["ffcb78" if n<game.path.verses else "79fff1"]
		seals[i].visible = game.path.verses==n or (game.path.verses==4 and i==3)

func footfall(hero,previous_phase: float,dash: bool):
	# A boot plants as its thigh reaches maximum forward swing.
	if signf(cos(previous_phase))==signf(cos(hero.phase)):
		return
	var knee = hero.get_node("Leg1/Knee" if sin(hero.phase)>0 else "Leg-1/Knee")
	var sole: Vector3 = knee.global_transform*Vector3(0,-.44,-.054)
	var wake := wakes[cursor]
	wake.position = Vector3(sole.x,.006,sole.z)
	wake.rotation.y = hero.rotation.y
	wake.scale = Vector3(1.15,1,1.85) if dash else Vector3.ONE
	wake.material_override.set_shader_parameter("dash",dash)
	wake.material_override.set_shader_parameter("age",0.)
	wake.show()
	ages[cursor] = 0.
	cursor = (cursor+1)%wakes.size()

func tick(dt):
	for i in wakes.size():
		if wakes[i].visible:
			ages[i] += dt
			if ages[i]>=LIFETIME:
				wakes[i].hide()
			else:
				wakes[i].material_override.set_shader_parameter("age",ages[i]/LIFETIME)
	clock += dt
	for i in 4:
		gems[i].position.y = 1.65+.24*sin(clock*1.7+i)
		gems[i].rotation.y = clock*1.8
		seals[i].rotation.y = clock*.6+i
		seals[i].position.y = gems[i].position.y

func target(game) -> Vector3:
	if not inside(game):
		return game.land.CHESTS[0] if game.discovered else game.land.GUIDE
	if game.path.verses>=3:
		return CENTER
	return SHRINES[ORDERS[game.path.job][game.path.verses]]

func objective(game):
	if not game.discovered:
		return "T   Parla alla Guida   •   F   Torna all’abbazia"
	if not inside(game):
		if game.path.verses==4:
			return "F   Torna alla campana e apri Patto"
		return "T   Entra nel Chiostro   •   F   Torna" if game.path.owned[1] else "T   Cerca il sigillo lunare a est   •   F   Torna"
	if game.path.verses==4:
		return "F   Torna alla campana   •   P   Patto in vita"
	if game.path.verses==3:
		return "T   Risveglia il nome al centro   •   F   Torna"
	var index = ORDERS[game.path.job][game.path.verses]
	return "Chiostro   •   T   Ascolta %s   %d/3   •   F   Torna"%[NAMES[index],game.path.verses]

func interact(game):
	if not inside(game):
		if game.discovered and game.path.owned[1] and game.near(game.land.CHESTS[0],2.5):
			game.hero.position = CENTER+Vector3.BACK*12
			game.yaw = 0
			game.facing = Vector3.FORWARD
			game.hero.rotation.y = 0
			game.cancel_motion()
			game.say("Chiostro sommerso • Ascolta le tre voci nella luce.")
		return
	if game.path.verses==4:
		game.say(game.path.SECRETS[game.path.job]+" • Torna alla campana.")
	elif not game.near(target(game),2.1):
		game.say("Segui il cerchio dorato. Usa Orienta.")
	elif game.path.verses==3:
		game.path.verses = 4
		game.say("Disciplina ritrovata • "+game.path.SECRETS[game.path.job])
	else:
		game.say(WORDS[ORDERS[game.path.job][game.path.verses]])
		game.path.verses += 1

func frame_view(camera: Vector3,focus: Vector3) -> Vector3:
	# Keep the boom inside the gallery, preserving its pitch even by a pillar.
	var delta := camera-focus
	var flat := Vector2(delta.x,delta.z)
	var start := Vector2(focus.x-CENTER.x,focus.z-CENTER.z)
	if (start+flat).length_squared()>18.6*18.6:
		var along := start.dot(flat.normalized())
		var reach := sqrt(along*along+18.6*18.6-start.length_squared())-along
		camera = focus+delta*(reach/flat.length())
	for gem in gems:
		var p: Vector3 = gem.position
		var nearest := Geometry3D.get_closest_point_to_segment(p,camera,focus)
		gem.visible = (p-focus).dot(camera-focus)<0 or nearest.distance_squared_to(p)>1.21
	return camera
