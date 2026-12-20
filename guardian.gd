extends RefCounted

const Vesper = preload("res://vesper.gd")
var vesper: Vesper
const Collector = preload("res://collector.gd")
var collector: Collector
const TITLES = {90:"Esattore dei Nomi",-23:"Serafide del Vespro",-5:"Guardia dei pini",-16:"Tessitrice di rune",-30:"Campanaro del Velo"}
const TINT = {-40:"263f64",90:"682546",-23:"482463",-5:"983533",-16:"6437aa",-30:"88224a"}
var actor: Node3D
var warning := MeshInstance3D.new()
var paint := ShaderMaterial.new()
var wait := 0.0
var root := 0.0
var wind := 0.0
var duration := 0.0
var radius := 0.0
var inner := 0.0
var center := Vector3.ZERO
var key: int
var ring_next := false
const ZONES = {90:"collector_zone",-23:"vesper_zone",-5:"pine_zone",-16:"rune_zone",-30:"bell_zone"}
var grass: ShaderMaterial
var halo := Node3D.new()
var clock := 0.0
var underworld := false
var sequence := 0
var furious := false
const REAPER := -40
var wings := []
var lane := 0.
var launch := Vector3.ZERO

func stagger():
	wind = 0.
	warning.hide()
	clear_ground(false)
	wait = maxf(wait,.85)
	root = maxf(root,.45)

func _init(land,z):
	key = z
	grass = land.wind
	actor = land.figure(Vector3(0,0,z),TINT[z],"ff554d")
	actor.rotation.y = PI
	actor.get_node("Armour").add_child(halo)
	halo.position = Vector3(0,1.96,.28)
	match key:
		REAPER:
			actor.scale *= 1.55
		Collector.KEY:
			collector = Collector.new()
			collector.dress(land,actor)
		Vesper.KEY:
			vesper = Vesper.new()
			vesper.dress(actor)
		-5:
			for side in [-1,1]:
				land.shape(halo,Vector3(side*.38,.24,-.26),Vector3(.16,.88,.15),"72442b",.45).rotation.z = -side*.8
				for j in 3:
					var height := .44+j*.12
					land.shape(halo,Vector3(side*(.33+j*.16),height,-.23),Vector3(.105,.5,.1),"dfa456",0).rotation.z = side*(.35-j*.32)
		-16:
			for i in 8:
				var a := i*TAU/8
				land.shape(halo,Vector3(.69*sin(a),.69*cos(a),0),Vector3(.14,.29,.12),"79fff1","stone").rotation.z = -a
			var rim := MeshInstance3D.new()
			var arc := TorusMesh.new()
			arc.inner_radius = .654
			arc.outer_radius = .686
			arc.rings = 32
			arc.ring_segments = 5
			rim.mesh = arc
			rim.material_override = land.materials["79fff1"]
			rim.rotation.x = PI/2
			halo.add_child(rim)
		-30:
			actor.scale *= 1.65
			for i in 7:
				var a := i*TAU/7
				land.shape(halo,Vector3(.21*sin(a),.23,.21*cos(a)-.28),Vector3(.13,.62,.13),"ce9542",0)
			for side in [-1,1]:
				var shoulder := Vector3(.63*side,-.36,-.28)
				land.shape(halo,shoulder,Vector3(.64,.48,.64),"9b572f",.52)
				land.shape(halo,shoulder-Vector3.UP*.23,Vector3(.71,.068,.71),"ffcb78",1)
	paint.shader = preload("res://omen.gdshader")
	warning.mesh = PlaneMesh.new()
	warning.material_override = paint
	warning.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	actor.add_child(warning)
	warning.top_level = true
	# Lock the plane to world axes even when the actor starts facing south.
	warning.basis = Basis.IDENTITY
	warning.hide()

func dress_reaper(land):
	var rim := MeshInstance3D.new()
	var disc := TorusMesh.new()
	disc.inner_radius = .79
	disc.outer_radius = .86
	disc.rings = 36
	disc.ring_segments = 6
	rim.mesh = disc
	rim.rotation.x = PI/2
	halo.add_child(rim)
	for i in 12:
		var a := TAU*i/12
		land.shape(halo,Vector3(.93*sin(a),.93*cos(a),0),Vector3(.078,.38 if i%3==0 else .19,.075),"ffcb78",0).rotation.z = -a
	rim.material_override = land.materials["ffcb78"]
	for side in [-1,1]:
		var wing := Node3D.new()
		actor.get_node("Armour").add_child(wing)
		wing.position = Vector3(side*.25,1.44,.32)
		wings.append(wing)
		for j in 7:
			var feather = land.shape(wing,Vector3(side*(.72-.052*j),.51-j*.145,.03*j),Vector3(.205,1.68-j*.09,.11),"415577" if j%2 else "283346",0)
			feather.rotation.z = -side*(.83+j*.17)
			land.shape(feather,Vector3(0,.27,0),Vector3(.39,.55,1.05),"79fff1",0)
	var haft := Node3D.new()
	actor.get_node("Arm1/Elbow").add_child(haft)
	haft.position = Vector3(0,-.31,-.1)
	haft.rotation = Vector3(-.57,0,-.39)
	land.shape(haft,Vector3(0,.26,0),Vector3(.063,2.35,.063),"976539",1)
	for i in 9:
		var a := i*.2
		land.shape(haft,Vector3(0,1.38-.91*(1.-cos(a)),-.91*sin(a)),Vector3(.064,.21-i*.019,.24),"b7d5e0").rotation.x = -a

func contains(point: Vector3) -> bool:
	var d := point.distance_to(center)
	if d<inner or d>radius:
		return false
	if key==REAPER and lane>0.:
		var offset := Vector2(point.x-center.x,point.z-center.z)
		if sequence==2:
			offset = offset.rotated(PI/4.)
		return minf(absf(offset.x),absf(offset.y))<=lane
	if collector:
		return collector.hits(point-center)
	return not vesper or vesper.pattern<3 or vesper.hits(point-center)

func perfect_window(point: Vector3) -> bool:
	return root<=0 and wind>0 and wind<=.24 and contains(point)

func cue() -> String:
	if key==REAPER:
		return ["","Croce • Vai in diagonale","Falci • Esci dalla X","Eclissi • Salta"][sequence]
	if underworld and key==-5:
		return "Balzo • Esci dal cerchio"
	if collector:
		return collector.cue()
	if vesper:
		return vesper.cue()
	if inner>0:
		return "Rintocco • Esci dalla fascia"
	return "Runa • Spostati" if key==-16 else "Impatto • Schiva"

func prepare(target: Vector3):
	inner = 0
	center = actor.position
	duration = .78
	radius = 2*actor.scale.x
	if key==-16:
		center = target
		duration = 1.15
		radius = 2.25
	elif key==-30:
		if ring_next:
			duration = 1.35
			inner = 2.45
			radius = 6.5
		ring_next = not ring_next
	if underworld and key==-5:
		launch = actor.position
		center = target
		duration = .91
		radius = 2.45
	if underworld and key==-30:
		sequence = sequence%3+1
		ring_next = true
		inner = 0.
		match sequence:
			1:
				center = target
				radius = 2.45
				duration = 1.05
			2:
				radius = 7.5
				inner = 2.3
				duration = 1.32
			3:
				radius = 4.25
				duration = .96
		if furious:
			duration *= .8
	if vesper:
		vesper.prepare(self)
	paint.set_shader_parameter("pattern",2 if inner>0 else (1 if key==-16 else 0))
	if vesper:
		paint.set_shader_parameter("pattern",vesper.pattern)
	if key==REAPER:
		sequence = sequence%3+1
		radius = 9.
		duration = 1. if furious else 1.32
		lane = 0.
		if sequence==3:
			inner = 1.3
			paint.set_shader_parameter("pattern",2)
		else:
			if sequence==2:
				center = target
			lane = 1.45 if furious else 1.15
			paint.set_shader_parameter("pattern",sequence+2)
			paint.set_shader_parameter("lane",lane/radius)
	if collector:
		collector.prepare(self,target)
	wind = duration
	paint.set_shader_parameter("perfect",false)
	paint.set_shader_parameter("frozen",false)
	warning.position = center+Vector3.UP*.075
	warning.scale = Vector3(radius,1,radius)
	paint.set_shader_parameter("hollow",inner/radius)
	paint.set_shader_parameter("progress",0.0)
	warning.show()
	clear_ground(true)

func clear_ground(active: bool):
	if key==REAPER:
		return
	var zone := Vector4(center.x,center.z,radius,inner) if active and wind>0 else Vector4.ZERO
	grass.set_shader_parameter(ZONES[key],zone)

func animate_cast(progress: float):
	var raise := smoothstep(0,.68,progress)*(1.-smoothstep(.76,1.,progress))
	var spread := .19 if key==-5 else (.84 if key==-16 else 1.26)
	for side in [-1,1]:
		var arm := actor.get_node("Arm"+str(side)) as Node3D
		arm.rotation.x = raise*(2.5 if key==-5 else (1.45 if key==-16 else .94))
		arm.rotation.z = side*(.03+spread*raise)
		arm.get_node("Elbow").rotation.x = .13+.62*raise
	if key==REAPER:
		halo.rotation.z = (sequence-1+progress)*PI/2.
		for i in wings.size():
			wings[i].rotation.z = (1 if i else -1)*.63*raise
		var arm = actor.get_node("Arm1")
		arm.rotation.y = (-1.1 if sequence==2 else 1.1)*sin(progress*TAU)*raise
		arm.rotation.x += raise*.81
	if key==-16:
		halo.scale = Vector3.ONE*(1.+.38*raise)
		halo.rotation.z = clock*.55+progress*PI/2
	paint.set_shader_parameter("progress",progress)
	paint.set_shader_parameter("perfect",wind>0 and wind<=.24)

# A cast locks its footprint. The visible bounds are also the damage bounds.
func tick(game,dt: float) -> bool:
	if root>0:
		var paused := minf(root,dt)
		root -= paused
		dt -= paused
		paint.set_shader_parameter("frozen",root>0)
		if dt<=0:
			return false
	if underworld and key in [-30,REAPER]:
		furious = game.remaining[key]<=game.descent.HEALTH[key]/2
	wait -= dt
	clock += dt
	if collector:
		collector.angry = game.remaining[key]<=Collector.HEALTH/2
		if game.near(actor.position,20):
			collector.pose(clock,sin(PI*wind/duration) if wind>0 else 0.)
	if vesper:
		vesper.enraged = game.remaining[key]<=Vesper.HEALTH/2
		vesper.pose(clock,sin(PI*wind/duration) if wind>0 else 0.)
	if wind>0:
		wind = maxf(0,wind-dt)
		var progress := 1.0-wind/duration
		var leap := 0.
		if underworld and key==-5:
			var p := smoothstep(.49,1.,progress)
			actor.position = launch.lerp(center,p)
			leap = preload("res://movement.gd").AIR*(1.-p) if p>0. else 0.
		actor.pose(dt,0.,0.,0.,0.,leap)
		animate_cast(progress)
		if wind==0:
			warning.hide()
			clear_ground(false)
			wait = (.56 if vesper.enraged else .91) if vesper else (1.45 if key==-16 else 1.05)
			if underworld:
				wait = .72 if key==-16 else .81
			if furious:
				wait = .46
			if collector:
				wait = .64 if collector.angry else 1.05
			if underworld and key==-5:
				actor.position = center
				game.impact.sparks(game.land,center,Color("ff9645"))
			if key==REAPER and sequence==3:
				game.impact.sparks(game.land,actor.position,Color("79fff1"))
				actor.position = game.descent.CENTER+Vector3(4 if actor.position.x<=game.descent.CENTER.x else -4,0,2)
				game.impact.sparks(game.land,actor.position,Color("ffcb78"))
			return contains(game.hero.position)
		return false
	var previous := actor.position
	var reach := 1.68*actor.scale.x
	if vesper or key in [-16,REAPER] or (key==-30 and ring_next and wait<=0):
		reach = 6.25
	if underworld and key==-5 and wait<=0:
		reach = 8.
	if collector:
		reach = Collector.RADIUS
	if game.near(actor.position,reach):
		if wait<=0:
			if actor.position.distance_squared_to(game.hero.position)>.0001:
				actor.look_at(game.hero.position)
			prepare(game.hero.position)
	elif not collector and game.near(actor.position,20 if underworld else 10):
		actor.look_at(game.hero.position)
		actor.position = game.land.walkable(actor.position,actor.position.move_toward(game.hero.position,dt*2.35))
	if game.near(actor.position,16) or actor.weight>0:
		actor.pose(dt,previous.distance_to(actor.position),0.,0.,0.)
		if key==-16:
			halo.rotation.z = clock*.55
	return false
