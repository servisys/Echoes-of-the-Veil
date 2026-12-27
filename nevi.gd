extends "res://reame.gd"

# The Nevi Mute, north of Monte Corvo, where every word freezes and nobody
# raises their voice. Three lost voices, in any order: the pipes of ice that
# sing a phrase to give back, the lake that breaks under whoever stands still,
# the whistle at the top of a gully where the snow comes down in waves. Then
# Maestro Evaristo and three endings. A sledge takes the hero there.
const Texts = preload("res://nevi_testi.gd")
const Land = preload("res://nevi_terra.gd")
const Stand = preload("res://nevi_scena.gd")
const Foe = preload("res://nevi_foe.gd")
const Steed = preload("res://steed.gd")
const GATE := Vector3(-356.4,0,-9.6)
const LAND := Vector3(Land.LANDING.x,0,Land.LANDING.y-3300.)
enum {PIPES,LAKE,WHISTLE}
const TUNE := [.7,.84,1.,1.26]
const HEARING := 16.
# Seconds one may stand on the ice, and between two waves of snow.
const STILL := 1.7
const PAUSE := 7.
const FALL := 3.2
const TOP := -130.
const BOTTOM := -50.
var sledge: Node3D
var horse
var last := Vector3.ZERO
var echoed := 0.
var ears := 0.
# The phrase of the pipes: notes, how far heard, how far given back.
var phrase := []
var playing := -1.
var given := -1
var rounds := 0
var ring := [0.,0.,0.,0.]
# The ice underfoot and the snow above.
var still := 0.
var crack: MeshInstance3D
var stood := Vector3.INF
var snow := 0.
# The last fight.
var beat := 0.
var marks_ := []
var storm := 22.
var ringed: MeshInstance3D

func _init():
	T = Texts
	index = 1
	id = "nevi"
	zone = "nevi"
	first = 9500
	C = Ground.MIDDLES[1]
	landing = LAND
	gate = GATE
	inward = [Vector3(-206,0,142),Vector3(-198,0,130),Vector3(-188,0,120),Vector3(Land.LANDING.x,0,Land.LANDING.y)]
	outward = [GATE,Vector3(-362,0,-8),Vector3(-369,0,-7.6),Vector3(-377,0,-8)]
	sites = [Land.PIPES,Land.LAKE,Land.WHISTLE]
	arena = Land.CHOIR
	camps = [
		[Vector2(-34,-14),[Foe.MUTE,Foe.MUTE]],
		[Vector2(22,-60),[Foe.MUTE,Foe.CHORISTER,Foe.MUTE]],
		[Vector2(134,-14),[Foe.LISTENER,Foe.MUTE,Foe.CHORISTER]],
		[Vector2(-160,-22),[Foe.MUTE,Foe.LISTENER]],
		[Vector2(-88,126),[Foe.LISTENER,Foe.LISTENER,Foe.MUTE]],
		[Vector2(26,-138),[Foe.PRIOR,Foe.MUTE,Foe.CHORISTER]],
		[Vector2(172,-112),[Foe.TENOR,Foe.CHORISTER,Foe.LISTENER]],
		[Vector2(148,108),[Foe.CONTRALTO,Foe.MUTE,Foe.CHORISTER]],
		[Vector2(-138,-108),[Foe.BASS,Foe.MUTE,Foe.MUTE]],
		[Vector2(96,-26),[Foe.MUTE,Foe.CHORISTER]],
		[Vector2(-10,124),[Foe.MUTE,Foe.LISTENER,Foe.MUTE]],
	]
	empty_lists()

func make_scene():
	var s := Stand.new()
	s.T = T
	return s

func make_foe(land,key: int,sort: int,at: Vector3):
	return Foe.new(land,key,sort,at,land.terra)

func add(g,key: int,sort: int,at: Vector3,awake:=false):
	var foe = super.add(g,key,sort,at,awake)
	if awake:
		foe.asleep = false
	return foe

func boss_sort() -> int:
	return Foe.EVARISTO

func wakes(c: int,i: int) -> bool:
	return not ending or not camps[c][1][i]==Foe.CHORISTER

# ------------------------------------------------------------ the sledge

func vessel(g) -> Node3D:
	if not sledge:
		harness(g)
	return sledge

func harness(g):
	gate.y = g.land.terra.at(gate.x,gate.z)
	sledge = Stand.sledge()
	g.land.add_child(sledge)
	horse = Steed.new()
	sledge.add_child(horse)
	horse.build()
	horse.position = Vector3(0,0,-2.9)
	moor(g)

func moor(g):
	var at := GATE+Vector3(-2.4,0,-1.2) if not within(g.hero.position) or not g.ride.out else LAND+Vector3(-3.,0,-3.4)
	sledge.position = Vector3(at.x,g.land.terra.at(at.x,at.z),at.z)
	sledge.rotation = Vector3(0,PI*.5 if at.z>-2000. else -PI*.5,0)
	last = sledge.position

func moments(g,dt: float):
	# The voices wait where they are until somebody frees them.
	listen(g,dt)
	for i in 4:
		ring[i] = maxf(0.,ring[i]-dt*1.5)
		scene.pipes[i].visible = ring[i]>.05
		scene.glows[i].light_energy = 3.*ring[i]

func tick(g,dt: float):
	if not sledge and open(g):
		harness(g)
	if sledge:
		var gone := sledge.position.distance_to(last)
		if sledge.position.distance_to(g.hero.position)<90.:
			horse.pose(dt,gone if gone<3. else 0.,0.)
		last = sledge.position
	super.tick(g,dt)

# What sleeps in the ice hears the Echo, and hears its neighbours fight.
func listen(g,dt: float):
	var loud: bool = g.echo>echoed+.5
	echoed = g.echo
	ears -= dt
	if ears>0. and not loud:
		return
	ears = .4
	for key in g.foes:
		var foe = g.foes[key]
		if key<first or key>=first+WAVES or not foe.asleep:
			continue
		var at: Vector3 = foe.actor.position
		if loud and at.distance_to(g.hero.position)<HEARING:
			foe.alert = true
			continue
		for other in g.foes.values():
			if other!=foe and other.alert and other.actor.position.distance_to(at)<8.:
				foe.alert = true

func weather(g,_dt: float):
	if not scene or not scene.flakes:
		return
	scene.flakes.visible = inside and ending not in [1,2]
	scene.flakes.emitting = scene.flakes.visible
	scene.flakes.position = g.hero.position+Vector3(0,8,0)

# ----------------------------------------------------------- the pipes

func by_pipe(g) -> int:
	for i in 4:
		if g.near(spot(scene.pipe_at(i)),2.7):
			return i
	return -1

func at_organ(g) -> bool:
	return from_middle(g).distance_to(Land.PIPES)<2.6

func trial_verb(g) -> String:
	if step!=TRIALS:
		return ""
	if not nails&(1<<PIPES) and playing<0.:
		if by_pipe(g)>=0 and given>=0:
			return "Suona"
		if at_organ(g):
			return "Ascolta"
	if not nails&(1<<LAKE) and g.near(spot(Land.LAKE),2.4) or not nails&(1<<WHISTLE) and g.near(spot(Land.WHISTLE),2.4):
		return "Prendi"
	return ""

func trial_act(g):
	if g.near(spot(Land.LAKE),2.4):
		nail(g,LAKE)
	elif g.near(spot(Land.WHISTLE),2.4):
		nail(g,WHISTLE)
	elif by_pipe(g)>=0:
		sound(g,by_pipe(g))
	else:
		if phrase.is_empty():
			compose()
		playing = 0.
		given = -1
		g.say("Ascolta • Poi ripeti la frase, dalla prima canna all’ultima")

func compose():
	phrase = []
	for k in 3+rounds:
		phrase.append((randi()%4 if phrase.is_empty() else (phrase[-1]+1+randi()%3)%4))

func strike(g,i: int):
	ring[i] = 1.
	Foley.at(g.land,spot(scene.pipe_at(i)),"bell",-1.,TUNE[i])

func sound(g,i: int):
	strike(g,i)
	if phrase[given]!=i:
		given = -1
		g.say("Nota sbagliata • Qualcuno si è svegliato. Torna al centro e ascolta di nuovo")
		if not g.foes.has(first+WAVES):
			ring_of(g,2,WAVES,[Foe.MUTE,Foe.LISTENER],Land.PIPES,9.,randf()*TAU)
		return
	given += 1
	if given<phrase.size():
		return
	given = -1
	phrase = []
	rounds += 1
	if rounds>=3:
		nail(g,PIPES)
	else:
		g.say("Giusta • La canna più alta comincia a vibrare   •   %d di 3"%rounds)

func organ(g,dt: float):
	if from_middle(g).distance_to(Land.PIPES)>22.:
		playing = -1.
		given = -1
		return
	if playing<0.:
		return
	var before := playing
	playing += dt
	for k in phrase.size():
		var when := .5+k*.75
		if before<when and playing>=when:
			strike(g,phrase[k])
	if playing>.9+phrase.size()*.75:
		playing = -1.
		given = 0
		g.say("Tocca a te • Raggiungi le canne nello stesso ordine")

# ------------------------------------------------------------- the lake

func glass(g,dt: float):
	var p := from_middle(g)
	var on_ice := Land.lake(p.x,p.y)<.97
	if not on_ice:
		still = 0.
	elif stood.distance_to(g.hero.position)>1.3:
		stood = g.hero.position
		still = maxf(0.,still-.7)
	else:
		still += dt
	if on_ice and not crack:
		crack = Omen.field(g.land,g.hero.position,2.3,Omen.COLD)
	if crack:
		crack.position = g.hero.position+Vector3.UP*.06
		Omen.ripen(crack,on_ice and still>.25,still/STILL)
	if still<STILL:
		return
	still = 0.
	Foley.play(g.land,"slam",0.,1.5)
	Foley.play(g.land,"gush",-2.,.7)
	var way := (p-Land.LAKE).normalized() if p.distance_to(Land.LAKE)>1. else Vector2(0,1)
	var out := Land.LAKE
	while Land.lake(out.x,out.y)<1.08:
		out += way
	bruise = 0.
	hurt(g,12,g.hero.position,"Il ghiaccio cede • Non fermarti mai finché sei sul lago")
	g.cancel_motion()
	g.hero.position = hold(spot(out),spot(out))
	stood = Vector3.INF

# ------------------------------------------------------------- the snow

func front() -> float:
	var t := fmod(snow,PAUSE+FALL)-PAUSE
	return lerpf(TOP,BOTTOM,t/FALL) if t>=0. else 999.

func in_gully(p: Vector2) -> bool:
	return p.y<BOTTOM-2. and p.y>TOP and absf(p.x-Land.gully(p.y))<11.

func sheltered(p: Vector2) -> bool:
	return Stand.SHELTERS.any(func(s): return p.y>s.y and p.y<s.y+5.2 and absf(p.x-s.x)<2.3)

func gully(g,dt: float):
	var p := from_middle(g)
	if absf(p.x-Land.gully(p.y))>34. or p.y>BOTTOM+16. or p.y<TOP-16.:
		snow = 2.
		scene.roll(999.,0.)
		return
	var before := front()
	snow += dt
	var now := front()
	if before>900. and now<900.:
		Foley.play(g.land,"roar",-4.,.45)
		Foley.play(g.land,"crush",0.,.5)
	scene.roll(now,clock)
	if now<900. and in_gully(p) and absf(p.y-now)<2.6 and not sheltered(p):
		if hurt(g,12,g.hero.position+Vector3(0,0,-3),"La neve ti trascina giù • Riparati sotto un masso, dal lato del panno rosso"):
			var q := Vector2(Land.gully(p.y+13.),minf(p.y+13.,BOTTOM+4.))
			g.cancel_motion()
			g.hero.position = hold(spot(q),spot(q))

func trial_tick(g,dt: float):
	if step!=TRIALS:
		quiet()
		return
	if not nails&(1<<PIPES):
		organ(g,dt)
	if not nails&(1<<LAKE):
		glass(g,dt)
	elif crack:
		crack.hide()
	if not nails&(1<<WHISTLE):
		gully(g,dt)
	elif scene.slide.visible:
		scene.roll(999.,0.)

func quiet():
	if crack:
		crack.hide()
	if scene and scene.slide and scene.slide.visible:
		scene.roll(999.,0.)

func trial_reset(g):
	playing = -1.
	given = -1
	phrase = []
	rounds = 0
	still = 0.
	quiet()
	started(g)

func trial_dress():
	scene.voices[0].visible = not nails&(1<<LAKE)
	scene.voices[1].visible = not nails&(1<<WHISTLE)
	scene.soil.set_shader_parameter("thaw",float(ending==1))

func trial_target(g,goal: Vector3) -> Vector3:
	if step!=TRIALS:
		return goal
	var p := from_middle(g)
	if not nails&(1<<PIPES) and p.distance_to(Land.PIPES)<T.SITE_REACH[PIPES]:
		return spot(Land.PIPES)
	if not nails&(1<<WHISTLE) and in_gully(p):
		return spot(Land.WHISTLE)
	return goal

func trial_guide(g,q,which: int,goal: Vector3) -> String:
	match which:
		PIPES:
			if given>=0:
				return q.step(g,T.CHAPTER+" • Frase %d di 3"%(rounds+1),goal,0.,"Ripeti: nota %d di %d"%[given+1,phrase.size()],"T Suona la canna",[KEY_E],"Avvicinati alle canne nell’ordine in cui si sono accese.")
			return q.step(g,T.CHAPTER+" • Frase %d di 3"%(rounds+1),goal,2.6,"Raggiungi il centro delle canne","T Ascolta" if playing<0. else "Guarda quali canne si accendono",[KEY_E] if playing<0. else [],"Le canne suonano una frase. Ricordati l’ordine e ripetila. Un errore sveglia chi dorme.")
		LAKE:
			return q.step(g,"Lago di Vetro",goal,2.4,"Non fermarti sul ghiaccio","T Prendi la voce",[KEY_E],"La voce è al centro del lago. Il ghiaccio regge chi cammina e cede sotto chi sta fermo.")
	return q.step(g,"Il Fischio",goal,2.4,"Sali fino alla luce","T Prendi la voce",[KEY_E],"La neve scende a ondate. Aspetta sotto un masso, dal lato del panno rosso, poi corri al successivo.")

func trial(g,q,goal: Vector3) -> String:
	var p := from_middle(g)
	if not nails&(1<<WHISTLE) and in_gully(p) and not Combat.focus(g):
		var wait := PAUSE-fmod(snow,PAUSE+FALL)
		return q.step(g,"Il Fischio",goal,0.,"Al riparo: la neve scende" if wait<=0. else ("La neve scende tra %d s"%ceili(wait) if wait<3.5 else "Sali al prossimo masso"),"",[],"Aspetta sotto un masso, dal lato del panno rosso. Quando la neve è passata, corri al masso dopo.")
	return super.trial(g,q,goal)

# --------------------------------------------------------- the last fight

func started(g):
	for m in marks_:
		m[0].queue_free()
	marks_.clear()
	beat = 3.
	storm = 22.
	if scene:
		for spike in scene.spikes:
			spike.hide()
	if ringed:
		ringed.hide()
	if g.foes.has(first+BOSS):
		g.foes[first+BOSS].slack = 1.05

func fight(g,dt: float,foe,here: Vector2):
	var half: bool = g.remaining[first+BOSS]<=foe.vital/2
	if half and not foe.called:
		foe.called = true
		foe.slack = .95
		Foley.play(g.land,"roar",0.,.5)
		g.say("Evaristo • «Più forte! Copriteli!»   La tormenta si chiude intorno a voi")
	storm = move_toward(storm,12. if half else 22.,dt*1.6)
	var gap := here.distance_to(arena)
	if half:
		if not ringed:
			ringed = blizzard()
			g.land.add_child(ringed)
		ringed.show()
		ringed.position = spot(arena)
		ringed.scale = Vector3(storm,1.,storm)
		ringed.rotation.y -= dt*.5
		if gap>storm:
			hurt(g,7,g.hero.position,"La tormenta ti morde • Torna verso il centro")
	beat -= dt
	if beat<=0. and foe.wind<=0.:
		beat = 4.6 if half else 6.2
		Foley.play(g.land,"bell",-2.,1.9)
		for i in 5 if half else 3:
			var p := here if i==0 else arena+Vector2.from_angle(randf()*TAU)*randf_range(2.,storm-2. if half else 14.)
			marks_.append([Omen.field(g.land,spot(p)+Vector3.UP*.08,2.2,Omen.COLD),0.,p,i])
	for m in marks_.duplicate():
		m[1] += dt/1.5
		Omen.ripen(m[0],m[1]<1.,m[1])
		var spike: Node3D = scene.spikes[m[3]]
		spike.visible = m[1]>.55
		spike.position = spot(m[2])+Vector3.UP*(1.7+22.*maxf(0.,1.-m[1]))
		if m[1]>=1.:
			if here.distance_to(m[2])<2.2:
				hurt(g,15,spot(m[2]),"Un ghiacciolo ti colpisce • Spostati quando il ghiaccio si illumina")
			g.impact.sparks(g.land,spot(m[2])+Vector3.UP*.5,Color("bfe6ff"))
			m[0].queue_free()
			marks_.erase(m)
			spike.hide()

# A wall of snow that turns: open above and below.
func blizzard() -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.04
	mesh.bottom_radius = 1.
	mesh.height = 5.
	mesh.cap_top = false
	mesh.cap_bottom = false
	mesh.radial_segments = 40
	mesh.rings = 1
	node.mesh = mesh
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://blizzard.gdshader")
	paint.set_shader_parameter("grain",scene.grain)
	node.material_override = paint
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node
