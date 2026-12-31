extends "res://foe.gd"

const Vesper = preload("res://vesper.gd")
var vesper: Vesper
const Collector = preload("res://collector.gd")
var collector: Collector
const TITLES = {90:"Esattore dei Nomi",-23:"Serafide del Vespro",-5:"Guardia dei pini",-16:"Tessitrice di rune",-30:"Campanaro del Velo"}
const TINT = {-51:"963820",-52:"346e87",-40:"263f64",90:"682546",-23:"482463",-5:"983533",-16:"6437aa",-30:"88224a"}
const Omen = preload("res://omen.gd")
var warning := MeshInstance3D.new()
var paint := ShaderMaterial.new()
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
var valley_variant := false
var furious := false
const Passage = preload("res://transept.gd")
var cut := Vector2.ZERO
const REAPER := -40
const CHANTS := {-16:["Runa che lega",3],-30:["Rintocco del Velo",3],90:["Nome reclamato",3],-23:["Canto del Vespro",3],-40:["Canto delle falci",4],-52:["Canto del gelo",3]}
var wings := []
var lane := 0.
var launch := Vector3.ZERO
var recovery := 0.
var retreat := Vector3.ZERO
# Struck in the slow fight: it comes for the hero from wherever it was hit, and
# goes back to its place, healed, only when he is far away.
const LOST := 26.
const ROAM := 32.
var hunted := false
var homing := false
var post := Vector3.INF

# The rooms below are small and their dwellers always see the hero, except the
# two wardens of the transept, each waiting in a chapel.
func provoke():
	if not underworld or key in [Passage.WEST,Passage.EAST]:
		hunted = true
		homing = false

func forsake(game):
	hunted = false
	homing = true
	stagger()
	cracks = 0
	debt = 0.
	game.remaining[key] = game.encounter.full(game,self)
	game.say("Troppo lontano • Il nemico torna al suo posto e guarisce")

func approach(game,goal: Vector3,step: float):
	var next := actor.position.move_toward(Vector3(goal.x,actor.position.y,goal.z),step)
	if underworld:
		actor.position = game.craft.stride(actor.position,next-actor.position)
	else:
		actor.position = game.land.walkable(actor.position,next)

func stagger():
	if stone:
		return
	weave = ""
	firm = false
	if underworld and key in [-5,-16] and wind>0.:
		actor.animate(0.,0.,0.)
	wind = 0.
	swing = 0.
	chant = ""
	if actor.get("look"):
		actor.look.casting = -1.
	warning.hide()
	clear_ground(false)
	wait = maxf(wait,.85)
	root = maxf(root,.45)

func _init(land,z,dungeon:=false):
	key = z
	grass = land.wind
	wait = 0.
	underworld = dungeon
	if dungeon and z in [-5,-16]:
		actor = preload("res://ash_hound.gd").new() if z==-5 else preload("res://blind_cantor.gd").new()
		actor.build(land)
		actor.add_child(halo)
	else:
		build_knight(land,z)
		wear(land)
	actor.rotation.y = PI
	attach_warning()

# Model, look scale, cloth cast and glow. The procedural figure stays for logic.
const Look = preload("res://champion.gd")
const LOOKS := {-5:["pine",1.36,Color.WHITE,""],-16:["rune",1.26,Color(.74,.7,.76),""],-30:["bell",1.12,Color.WHITE,""],90:["name",1.12,Color(.85,.8,.8),""],-23:["dusk",1.1,Color(.85,.85,.92),""],
	-40:["rune",1.12,Color(.36,.34,.4),"ffb648"],-51:["bell",1.1,Color(.7,.5,.48),"ff2a14"],-52:["rune",1.12,Color(.6,.86,1.15),"8ae0ff"]}

func wear(_land):
	if underworld and key==-30:
		# The King of Thorns wears what he will leave behind.
		actor.look = Look.attach(actor,"hero")
		actor.look.dress([1,1,0,0,2,-1,5])
		actor.look.bear([5,9,14])
		return
	if not LOOKS.has(key):
		return
	var plan: Array = LOOKS[key]
	var look = Look.attach(actor,plan[0],plan[2],plan[3])
	actor.look = look
	look.scale = Vector3.ONE*plan[1]
	match key:
		-16,-52:
			look.mount(halo,"rune","Halo")
		-51:
			look.weapon.free()
			look.weapon = load("res://assets/characters/pine_weapon.glb").instantiate()
			look.grip.add_child(look.weapon)
			look.hold(look.weapon)
			for mesh in look.weapon.find_children("*","MeshInstance3D",true,false):
				mesh.material_override = Look.surface("axe")
		REAPER:
			look.arm("Scythe","rune")
	if vesper:
		plume(vesper.wings)
	if collector:
		for lamp in collector.lanterns:
			for child in lamp.get_children():
				child.free()
			look.mount(lamp,"name","Lamp")

func plume(pair: Array):
	for i in pair.size():
		for child in pair[i].get_children():
			child.free()
		var hinge := Node3D.new()
		pair[i].add_child(hinge)
		actor.look.mount(hinge,"dusk","Wing")
		hinge.rotation.y = PI
		hinge.scale = Vector3(1.35 if i==0 else -1.35,1.35,1.35)
	actor.look.veil(actor)

func build_knight(land,z):
	actor = land.figure(Vector3(0,0,z),TINT[z],"ff554d")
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

func attach_warning():
	Omen.lay(actor,warning,paint,Omen.VEIL if key in [-16,-23] else (Omen.COLD if key in [REAPER,Passage.EAST] else Omen.FIRE))

func dress_warden(land,origin: Vector3):
	var bounds := PackedVector4Array()
	for rect in Passage.ROOMS:
		var low: Vector2 = rect.position+Vector2(origin.x,origin.z)
		bounds.append(Vector4(low.x,low.y,low.x+rect.size.x,low.y+rect.size.y))
	paint.set_shader_parameter("in_chapel",true)
	paint.set_shader_parameter("slabs",bounds)
	var axe := key==Passage.WEST
	actor.scale *= Vector3(1.64,1.36,1.52) if axe else Vector3(1.05,1.48,1.05)
	var smith = preload("res://wanderer.gd").new()
	var hand = actor.get_node("Arm1/Elbow")
	smith.surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	smith.loft([[-.76,.014,.014,0,0],[-.7,.055,.055,0,0,"e4b46d"],
		[-.62,.038,.038,0,0,"453536"],[.78,.036,.036,0,0,"855537"],
		[.85,.069,.069,0,0,"e0ac57"],[1.16,.038,.038,0,0,"856452"]])
	if axe:
		for side in [-1,1]:
			smith.loft([[.52,.001,.001,0,side*.54],[.74,.046,.16,0,side*.35,"c9c4af"],
				[.86,.064,.24,0,side*.22,"58525b"],[1.04,.061,.23,0,side*.23,"48373a"],
				[1.16,.036,.16,0,side*.34,"ba9e72"],[1.27,.001,.001,0,side*.48,"e9dcbf"]])
			for i in 3:
				land.shape(halo,Vector3(side*(.33+.1*i),-.31,-.23),Vector3(.18,.7-i*.1,.19),"a56338",0).rotation.z = -side*.74
	else:
		for i in 9:
			var a := i*TAU/9
			land.shape(halo,Vector3(.68*sin(a),.68*cos(a),0),Vector3(.18,.65,.18),"79fff1",0).rotation.z = -a
		smith.loft([[.8,.04,.04,0,0],[1.26,.17,.17,0,0,"7dbbcd"],[1.55,.001,.001,0,0,"d9fcff"]])
	var held = smith.finish(hand,"Ritual",Vector3(0,-.31,-.1))
	held.rotation.x = -.72
	var shield = actor.get_node("Arm-1/Elbow")
	if axe:
		for i in 3:
			land.shape(shield,Vector3(0,-.23,-.14-i*.05),Vector3(.82-i*.21,.12,.82-i*.21),["a57241","3a2a27","c8a265"][i],1).rotation.x = PI/2
		for i in 8:
			var a := i*TAU/8
			land.shape(shield,Vector3(.34*sin(a),-.23+.34*cos(a),-.21),Vector3(.049,.049,.049),"d9b866","stone")
	else:
		land.shape(shield,Vector3(0,-.52,0),Vector3(.29,.29,.29),"79fff1","stone")
	actor.look.veil(actor)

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
	plume(wings)

func contains(point: Vector3) -> bool:
	if chant:
		return false
	var d := point.distance_to(center)
	if d<inner or d>radius:
		return false
	if key==Passage.WEST or (key==-5 and valley_variant):
		var v := Vector2(point.x-center.x,point.z-center.z)
		return v.length()<.001 or cut.dot(v.normalized())>=.38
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
	if valley_variant:
		return "Spazzata • Passa alle spalle" if key==-5 else "Cerchio runico • Entra al centro"
	if key==Passage.WEST:
		return "Fendente • Aggira il boia"
	if key==Passage.EAST:
		return "Gelo • Salta" if inner else "Gelo • Esci dal cerchio"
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
	recovery = 0.
	inner = 0
	center = actor.position
	duration = .78
	radius = 2*actor.scale.x
	if not underworld and key in [-5,-16]:
		sequence = sequence%3+1
		valley_variant = sequence==3
	if key==-16:
		center = target
		duration = 1.15
		radius = 2.25
		if valley_variant:
			center = actor.position
			inner = 2.1
			radius = 6.4
			duration = 1.42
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
	if key==Passage.WEST or (key==-5 and valley_variant):
		radius = 3.8 if valley_variant else 8.5
		duration = 1.18
		cut = Vector2(target.x-center.x,target.z-center.z).normalized()
		if cut==Vector2.ZERO:
			cut = Vector2.RIGHT
		paint.set_shader_parameter("pattern",5)
		paint.set_shader_parameter("axis",cut)
		paint.set_shader_parameter("threshold",.38)
	if key==Passage.EAST:
		ring_next = not ring_next
		duration = 1.23
		if ring_next:
			center = target
			radius = 2.85
			paint.set_shader_parameter("pattern",1)
		else:
			inner = 1.6
			radius = 8.5
			paint.set_shader_parameter("pattern",2)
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

func sing(id: String):
	chant = id
	duration = SONG
	wind = SONG
	inner = 0.
	clear_ground(false)
	warning.hide()

func clear_ground(active: bool):
	if key not in ZONES:
		return
	var zone := Vector4(center.x,center.z,radius,inner) if active and wind>0 else Vector4.ZERO
	grass.set_shader_parameter(ZONES[key],zone)

func animate_cast(progress: float):
	if actor.get("look"):
		actor.look.casting = progress if progress<1. else -1.
		actor.look.sweeping = valley_variant
	paint.set_shader_parameter("progress",progress)
	paint.set_shader_parameter("perfect",wind>0 and wind<=.24)
	if underworld and key in [-5,-16]:
		return
	var raise := smoothstep(0,.68,progress)*(1.-smoothstep(.76,1.,progress))
	var spread := .19 if key==-5 else (.84 if key==-16 else 1.26)
	for side in [-1,1]:
		var arm := actor.get_node("Arm"+str(side)) as Node3D
		arm.rotation.x = raise*(2.5 if key==-5 else (1.45 if key==-16 else .94))
		arm.rotation.z = side*(.03+spread*raise)
		arm.get_node("Elbow").rotation.x = .13+.62*raise
	if key==Passage.WEST or (key==-5 and valley_variant):
		var chop := smoothstep(.67,.97,progress)
		var arm = actor.get_node("Arm1")
		arm.rotation.x = .18+.94*raise+.48*chop
		arm.rotation.z = .1+.49*raise
		arm.rotation.y = -.49*raise+1.05*chop
		actor.get_node("Armour").rotation.y = -.24*raise+.37*chop
		var offhand = actor.get_node("Arm-1")
		offhand.rotation.z = -.25
		offhand.rotation.x = .18+.22*raise
		offhand.get_node("Elbow").rotation.x = .16
	elif key==Passage.EAST:
		halo.rotation.z = clock*.72
		halo.scale = Vector3.ONE*(1.+.42*raise)
		actor.get_node("Arm-1").rotation.x += .86*raise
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

# Damage is resolved at the marked point. Only then bound back into melee reach.
func recover_space(game):
	if not game.near(center,1.52):
		return
	var back := center.direction_to(launch)
	if back==Vector3.ZERO:
		back = actor.basis.z.normalized()
	# Prefer a diagonal step so the snout clears the player. At the arena rim, choose a clear lateral landing.
	for angle in [PI/4.,-PI/4.,0.,PI/2.,-PI/2.,PI*.75,-PI*.75,PI]:
		var aim: Vector3 = game.hero.position+back.rotated(Vector3.UP,angle)*2.12
		var point: Vector3 = game.land.walkable(center,aim)
		if point.distance_to(game.hero.position)>=1.98 and point.distance_to(center)<=2.6:
			retreat = point
			recovery = .27
			return

# A cast locks its footprint. The visible bounds are also the damage bounds.
func tick(game,dt: float) -> bool:
	if post==Vector3.INF:
		post = actor.position
	if hunted and not underworld and (not game.near(actor.position,LOST) or actor.position.distance_to(post)>ROAM):
		forsake(game)
	if not (underworld and key in [-5,-16]):
		actor.threatened = wind>0. or hunted or game.near(actor.position,9.)
	break_wait = maxf(0.,break_wait-dt)
	age(dt)
	if root>0:
		var paused := minf(root,dt)
		root -= paused
		dt -= paused
		paint.set_shader_parameter("frozen",root>0)
		if dt<=0:
			# A staggered body still shows the blow that stopped it.
			if actor.get("look"):
				actor.look.follow(actor,paused,0.,0.,0.,0.,0.)
				actor.recoil = maxf(0.,actor.recoil-paused)
			return false
	if underworld and key in [-30,REAPER]:
		furious = game.remaining[key]<=game.descent.HEALTH[key]/2
	var pace: float = game.duel.pace(self)
	if game.duel.tactical and game.duel.mind(game,self,dt):
		return false
	# Whom it goes for: the hero, or a companion who has drawn it.
	var aim: Vector3 = game.duel.prey(game,self) if game.duel.on else game.hero.position
	wait -= dt*pace
	clock += dt
	if collector:
		collector.angry = game.remaining[key]<=Collector.HEALTH/2
		if game.near(actor.position,20):
			collector.pose(clock,sin(PI*wind/duration) if wind>0 else 0.)
	if vesper:
		vesper.enraged = game.remaining[key]<=Vesper.HEALTH/2
		vesper.pose(clock,sin(PI*wind/duration) if wind>0 else 0.)
	if swing>0. and wind<=0.:
		return game.duel.swinging(game,self,dt)
	if wind>0:
		wind = maxf(0,wind-dt*(1. if chant else pace))
		var progress := 1.0-wind/duration
		if underworld and key==-5 and not chant:
			var p := smoothstep(.49,1.,progress)
			actor.position = launch.lerp(center,p)
		if underworld and key in [-5,-16]:
			actor.animate(dt,0.,progress)
		else:
			actor.pose(dt,0.,0.,0.,0.)
		animate_cast(progress)
		if wind==0:
			if not chant:
				Omen.strike(game.land,warning)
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
				recover_space(game)
				game.impact.sparks(game.land,center,Color("ff9645"))
			if key==REAPER and sequence==3 and not chant:
				game.impact.sparks(game.land,actor.position,Color("79fff1"))
				actor.position = game.descent.CENTER+Vector3(4 if actor.position.x<=game.descent.CENTER.x else -4,0,2)
				game.impact.sparks(game.land,actor.position,Color("ffcb78"))
			return game.duel.landed(game,self,contains(game.hero.position))
		return false
	if recovery>0.:
		recovery = maxf(0.,recovery-dt)
		var t := 1.-recovery/.27
		actor.position = center.lerp(retreat,smoothstep(.04,1.,t))
		if actor.position.distance_squared_to(game.hero.position)>.0001:
			actor.look_at(game.hero.position)
		actor.bound(dt,t)
		return false
	var previous := actor.position
	var reach := 1.68*actor.scale.x
	if vesper or key in [-16,REAPER] or (key==-30 and ring_next and wait<=0):
		reach = 6.25
	if underworld and key==-5:
		reach = 8. if wait<=0 else 2.16
	if collector:
		reach = Collector.RADIUS
	if key in [Passage.WEST,Passage.EAST]:
		reach = 8.5
	if hunted and reach>6.5 and (collector or key in [Passage.WEST,Passage.EAST]):
		# Whoever was struck from afar does not stop at the edge of its own blow.
		reach = 6.5
	if actor.position.distance_to(aim)<=reach:
		if wait<=0:
			if actor.position.distance_squared_to(aim)>.0001:
				actor.look_at(aim)
			game.duel.compose(game,self,aim)
		elif game.duel.jab(game,self,actor.position.distance_to(aim)):
			return true
	elif hunted:
		var goal: Vector3 = aim
		if actor.position.distance_squared_to(goal)>.0001:
			actor.look_at(goal)
		# As fast as the others against who fights from afar (husk.gd).
		var usual: float = 4.7 if game.duel.far(game) and not game.near(actor.position,reach+1.) else 2.35
		approach(game,goal,dt*(game.duel.gait(game,self,usual,actor.position.distance_to(aim)) if game.duel.tactical else usual))
	elif key not in [Passage.WEST,Passage.EAST] and not collector and game.near(actor.position,20 if underworld else 10):
		actor.look_at(game.hero.position)
		actor.position = game.land.walkable(actor.position,actor.position.move_toward(game.hero.position,dt*2.35))
	elif homing:
		approach(game,post,dt*3.4)
		homing = actor.position.distance_to(post)>.6 and actor.position!=previous
	if game.near(actor.position,16) or actor.weight>0:
		actor.pose(dt,previous.distance_to(actor.position),0.,0.,0.)
		if key==-16:
			halo.rotation.z = clock*.55
	return false
