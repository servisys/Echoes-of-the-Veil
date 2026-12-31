extends RefCounted

# The eastern shore, where a clockmaker stopped the hour before dawn so that
# her daughter would not see it. Three nails hold the hour still: a sundial,
# an hourglass, a pendulum. Pull them out, face her on the great dial, and say
# what becomes of the morning. Seven people of Quasigiorno have an errand each.
# The ground is alba_terra.gd, what stands on it alba_scena.gd, the enemies
# alba_foe.gd, the words alba_testi.gd. The place is built while the black
# boat crosses the lake: nobody who stays on the other shore pays for it.
const Ground = preload("res://alba_terra.gd")
const Scene = preload("res://alba_scena.gd")
const Foe = preload("res://alba_foe.gd")
const T = preload("res://alba_testi.gd")
const Look = preload("res://champion.gd")
const Omen = preload("res://omen.gd")
const Ranks = preload("res://ranks.gd")
const Foley = preload("res://foley.gd")
const Combat = preload("res://combat_guide.gd")
const Realm = preload("res://reame.gd")
const C := Ground.C
const LAND := C+Vector3(Ground.PIER.x-6.,.32,Ground.PIER.y)
# The boat on this side: from the landing out into the mist.
const LAKE := [Vector3(-196,0,16.8),Vector3(-206,0,17.8),Vector3(-219,0,21),Vector3(-233,0,23),Vector3(-246,0,22.5)]
const FIRST := 9300
const WAVES := 9440
const AMBUSH := 9460
const BOSS := 9490
const LAST := 9499
const NEAR := 64.
const FORGET := 84.
# Nobody comes back in sight; how long they rest is told in reame.gd.
const SIGHT := 48.
enum {CALL,MEET,NAILS,DUEL,CHOICE,DONE}
enum {SUNDIAL,GLASS,PENDULUM}
enum {BREAD,HIDE,CAPTAIN,MIDWIFE,WATCHES,RACE,LETTERS}
const MAIN := 7
# The people of the other shore who get the letters, in lande.gd.
const READERS := [1,5,2]
const CAMPS := [
	[Vector2(-26,-66),[Foe.LATE,Foe.LATE,Foe.LATE]],
	[Vector2(44,-70),[Foe.WIDOW,Foe.LATE,Foe.HASTY]],
	[Vector2(20,34),[Foe.LATE,Foe.LATE,Foe.HASTY]],
	[Vector2(120,58),[Foe.WIDOW,Foe.LATE,Foe.LATE]],
	[Vector2(-140,-16),[Foe.LATE,Foe.LATE]],
	[Vector2(-90,132),[Foe.HASTY,Foe.HASTY,Foe.HASTY]],
	[Vector2(-20,142),[Foe.WIDOW,Foe.LATE,Foe.LATE]],
	[Vector2(150,136),[Foe.WARDEN,Foe.LATE,Foe.LATE]],
	[Vector2(72,-138),[Foe.WARDEN,Foe.LATE,Foe.HASTY]],
	[Vector2(180,-46),[Foe.LAST_ONE,Foe.HASTY,Foe.HASTY]],
	[Vector2(-150,130),[Foe.PUNCTUAL,Foe.LATE,Foe.LATE]],
	[Vector2(-78,-128),[Foe.MIDNIGHT,Foe.LATE,Foe.LATE]],
	[Vector2(103,-62),[Foe.LATE,Foe.LATE,Foe.HASTY]],
]
# The camps of the three who wear a stolen watch.
const THIEVES := [10,11,9]
const HOMES := [Vector2(-71.2,-.4),Vector2(-76,17),Vector2(-55,110.8),Vector2(60.4,86.4),Vector2(-93.4,.6),Vector2(-133,88.4),Vector2(-92.4,14.6)]
const GINEPRO := Vector2(-87.5,7.5)
const MOTHER := Vector2(150,20.5)
# Watches of the fallen: seconds before they get up, and how often they do.
const TICKING := 3.4
const AGAIN := 2
const POUR := 46.
const RING := 13.5
const LAP := 30.
const TITLES := ["F Gira lo specchio","F Capovolgi la clessidra","F Tira la leva"]
const SITES := [Ground.DIAL,Ground.GLASS,Ground.NAVE]
# The name of its lines in the diary.
var tag := "Alba"
# As every other land beyond the roads calls them, see reame.gd.
var first := FIRST
var camps := CAMPS
var step := CALL
var nails := 0
var ending := 0
# 0 unknown, 1 taken, 2 done and not yet told, 3 closed.
var tasks := [0,0,0,0,0,0,0]
# Three bits for each of bread, proofs, watches and letters; the times found.
var marks := [0,0,0,0]
var finds := 0
var verdict := 0
var lit := 0
var opened := 0
# An errand, MAIN for the story, -1 for nothing.
var tracked := -1
var spoken := false
var scene
var terra
var todo := []
var plan := []
var every := false
var inside := false
var clock := 0.
var rests := {}
var watches := []
var people := []
var plates := []
var ginepro: Node3D
var mother: Node3D
var skies := -1
# How thick the mist of the moment is.
var veil := 0.
# The three nails.
var turns := [2,4,3]
var pour := -1.
var waves := 0
var swing := 0.
var bruise := 0.
# The hands of the great dial.
var hour := 0.
var minute := 2.4
var pace := 1.
# Bees, the lap of the horse, the midwife on her way.
var swarm: MultiMeshInstance3D
var bees := 0.
var sting := 0.
var lap := -1.
var lantern := 0
var walking := false
var ambush := 0

# ------------------------------------------------------------- the save

func store(data):
	for key in ["step","nails","ending","tasks","marks","finds","verdict","lit","opened","tracked","spoken"]:
		data.set_value("alba",key,get(key))
	data.set_value("alba","rests",Realm.written(rests))

static func whole(data,key: String,most: int) -> int:
	var n = data.get_value("alba",key,0)
	return clampi(n,0,most) if n is int else 0

static func list(data,key: String,many: int,most: int) -> Array:
	var out := []
	var from = data.get_value("alba",key,[])
	for i in many:
		out.append(clampi(from[i],0,most) if from is Array and i<from.size() and from[i] is int else 0)
	return out

func restore(data):
	step = whole(data,"step",DONE)
	nails = whole(data,"nails",7) if step>=NAILS else 0
	if step>NAILS:
		nails = 7
	elif nails==7:
		step = DUEL
	ending = whole(data,"ending",3) if step==DONE else 0
	if step==DONE and not ending:
		step = CHOICE
	rests = Realm.reread(data.get_value("alba","rests",{}),FIRST,LAST)
	tasks = list(data,"tasks",7,3)
	marks = list(data,"marks",4,7)
	finds = whole(data,"finds",4)
	for k in 4:
		var i: int = [BREAD,CAPTAIN,WATCHES,LETTERS][k]
		if tasks[i]==0:
			marks[k] = 0
		elif tasks[i]>1:
			marks[k] = 7
		elif marks[k]==7:
			tasks[i] = 2
	finds = 0 if not tasks[HIDE] else (4 if tasks[HIDE]>1 else mini(finds,3))
	verdict = clampi(whole(data,"verdict",2),1,2) if tasks[CAPTAIN]==3 else 0
	lit = whole(data,"lit",(1<<Scene.TOWERS.size())-1)
	opened = whole(data,"opened",(1<<Scene.HOARDS.size())-1)
	var said = data.get_value("alba","spoken",false)
	spoken = said is bool and said
	var t = data.get_value("alba","tracked",-1)
	tracked = t if t is int and (t==MAIN and step<DONE or t>=0 and t<MAIN and tasks[t] in [1,2]) else -1

# ------------------------------------------------------------- the place

static func within(at: Vector3) -> bool:
	return Ground.within(at)

func built() -> bool:
	return terra!=null and todo.is_empty()

func open(g) -> bool:
	return g.stage>=3 and not g.party and g.land.road.tower.ending!=0 and g.isle.open(g)

# What the builder needs, kept until somebody sails.
func plant(land,wilds,grain):
	plan = [land,wilds,grain]

func prepare(pieces:=100000):
	if not scene:
		scene = Scene.new()
		todo = scene.steps(plan[0],plan[1],plan[2])
		terra = scene.terra
		plan[0].terra.beyond[0] = terra
		scene.stage.hide()
		# What its living people add, see alba_vita.gd.
		var away: Array = plan[0].open.AWAY.alba
		var stand = away[1].new()
		plan[0].open.vite["alba"] = stand
		todo += stand.pieces(scene,away[0].new())
		for id in ["husk","rune","grave","name"]:
			todo.append(func():
				Look.read(id)
				Look.surface(id))
		for i in LOOKS.size():
			todo.append(populate.bind(plan[0],i))
	while todo and pieces>0:
		todo.pop_front().call()
		pieces -= 1

func hold(before: Vector3,target: Vector3) -> Vector3:
	return terra.hold(before,target) if terra else target

func spot(p: Vector2) -> Vector3:
	# Before the land is built its ground is taken as level.
	return terra.spot(p) if terra else C+Vector3(p.x,0,p.y)

# Awake again beside the last fire one has lit, or on the landing.
func refuge(at: Vector3) -> Vector3:
	var best := LAND
	var least := LAND.distance_to(at)
	for i in Scene.TOWERS.size():
		var p := spot(Scene.TOWERS[i]+Vector2(0,3.4))
		if lit&(1<<i) and p.distance_to(at)<least:
			best = p
			least = p.distance_to(at)
	return best

func track(g,what:=MAIN):
	tracked = -1 if tracked==what else what
	if tracked>=0:
		g.quest.quiet(g)
		tracked = what
	finish(g)

func finish(g):
	g.close()
	g.refresh()
	g.save()
	g.view()

func sail(g,out: bool):
	g.close()
	g.cancel_motion()
	clear(g)
	if out and step==CALL:
		step = MEET
		g.path.renown += 1
		tracked = MAIN
	g.ride.sail(g,out,self)
	g.save()

# The page at the boat, once there is more than one place to go.
func dock(g):
	var rows := []
	if step==CALL:
		rows.append(["Verso la luce rosa",sail.bind(g,true)])
	else:
		rows.append(["Terre dell’Alba",sail.bind(g,true)])
	rows.append(["Verso l’isola dei Sei" if step==CALL else "Isola dei Sei",g.isle.sail.bind(g,true)])
	var fen = g.land.palude
	rows.append([fen.T.BOARD_NEW if fen.step==fen.CALL else fen.T.TITLE,fen.sail.bind(g,true)])
	var isles = g.land.arcipelago
	rows.append([isles.T.BOARD_NEW if isles.step==isles.CALL else isles.T.TITLE,isles.sail.bind(g,true)])
	rows.append(["Resta a riva",g.close])
	g.land.road.sheet(g,"LA BARCA NERA",T.FIRST if step==CALL else (fen.T.BOARD_WORDS[0] if fen.step==fen.CALL else "La barca conosce quattro strade, e aspetta che tu ne dica una."),rows)

# What ride.gd asks of a land one travels to. The gate is where a sledge waits;
# the shore is reached over water.
var gate = null
var landing := LAND
var outward := []
var inward := LAKE

func quay(g) -> Vector3:
	return g.isle.BOAT

func vessel(g) -> Node3D:
	return g.isle.skiff

func moor(g):
	g.isle.moor()

func home_dock() -> Vector3:
	return LAND

func clear(g):
	for key in g.foes.keys():
		if key>=FIRST and key<=LAST:
			g.land.road.remove(g,key)
	for w in watches:
		w.node.queue_free()
		w.mark.queue_free()
	watches.clear()
	calm_down(g)

# Whatever was going on begins again: glass, bees, lap, walk.
func calm_down(g):
	if pour>=0.:
		pour = -1.
		waves = 0
	bees = 0.
	lap = -1.
	lantern = 0
	ambush = 0
	if walking:
		walking = false
		if people:
			people[MIDWIFE].position = home(MIDWIFE)
	if scene and built():
		dress(g)

func fallback(g):
	clear(g)

# ------------------------------------------------------------- fighting

func add(g,key: int,sort: int,at: Vector3,awake:=false,again:=0):
	var p: Vector3 = hold(at,at)
	var foe = Foe.new(g.land,key,sort,p,key)
	g.foes[key] = foe
	Ranks.fit(g,foe,"lago")
	if awake:
		foe.alert = true
		foe.rising = 1.
		g.impact.sparks(g.land,p+Vector3.UP*.4,Color("ffc27a"))
	foe.set_meta("again",again)
	return foe

# Those whose hour had come sleep, once somebody has decided about the hour.
func awake(sort: int) -> bool:
	return not ending or sort not in [Foe.LATE,Foe.WIDOW]

func settle_camps(g):
	var here := Vector2(g.hero.position.x-C.x,g.hero.position.z-C.z)
	var came := false
	for c in CAMPS.size():
		var gap := here.distance_to(CAMPS[c][0])
		if gap>FORGET+20.:
			continue
		for i in CAMPS[c][1].size():
			var key: int = FIRST+c*10+i
			if g.foes.has(key):
				if gap>FORGET and not g.foes[key].alert:
					g.land.road.remove(g,key)
			elif not came and gap<NEAR and rests.get(key,0.)<=0. and awake(CAMPS[c][1][i]) and not g.vite.called("alba").holds_camp(c) and (gap>SIGHT or gap>13. and g.viva.landing>0. or not rests.has(key)) and not watches.any(func(w): return w.key==key):
				rests.erase(key)
				came = true
				var turn: float = i*TAU/CAMPS[c][1].size()+c
				add(g,key,CAMPS[c][1][i],spot(CAMPS[c][0]+Vector2(sin(turn),cos(turn))*2.8))

func fell(g,key: int,foe) -> bool:
	if key<FIRST or key>LAST:
		return false
	var at: Vector3 = foe.actor.position
	if key==BOSS:
		yield_(g,at)
		return true
	if foe.family==Foe.LATE and not ending and key<WAVES and foe.get_meta("again")<AGAIN:
		drop_watch(g,key,foe,at)
		return true
	rest(g,key,foe,at)
	return true

func rest(g,key: int,foe,at: Vector3):
	rests[key] = Realm.LONG_REST if foe.chief() else randf_range(Realm.RESTS[0],Realm.RESTS[1])
	if foe.chief():
		g.path.renown += 1
		g.say(foe.title+" si ferma   •   Fama +1")
		g.loot.spoils(g,g.loot.CHOSEN,at,14+randi()%6,g.loot.SOME,[],[0,1,2])
		for k in 3:
			if key==FIRST+THIEVES[k]*10:
				gather(g,WATCHES,k,"Un orologio rubato smette di ticchettare")
	elif key<WAVES:
		g.loot.spoils(g,g.loot.COMMON,at,0 if randf()<.5 else 1+randi()%3,g.loot.SCANT)

# The watch falls, goes on ticking, and he is late again.
func drop_watch(g,key: int,foe,at: Vector3):
	var node := Node3D.new()
	g.land.add_child(node)
	node.position = terra.on(at.x,at.z)
	var face := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = .3
	disc.bottom_radius = .3
	disc.height = .09
	disc.radial_segments = 14
	face.mesh = disc
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color("ffcf74")
	gold.metallic = .6
	gold.roughness = .3
	gold.emission_enabled = true
	gold.emission = Color("ff9a30")
	gold.emission_energy_multiplier = 1.3
	face.material_override = gold
	face.position.y = .55
	node.add_child(face)
	var mark: MeshInstance3D = Omen.field(g.land,node.position+Vector3.UP*.1,1.25,Omen.FIRE)
	mark.show()
	watches.append({"key":key,"left":TICKING,"at":node.position,"node":node,"mark":mark,"face":face,"foe":foe,"again":foe.get_meta("again")+1})
	Foley.at(g.land,at,"click",0.,1.4)
	if g.message_time<=0. or not rests.has(-1):
		rests[-1] = 40.
		g.say("L’orologio ticchetta ancora • Passaci sopra, o si rialza")

func count_down(g,dt: float):
	for w in watches.duplicate():
		var before: float = w.left
		w.left -= dt
		w.face.rotation = Vector3(1.2,clock*4.,0)
		w.face.position.y = .5+.12*sin(clock*9.)
		Omen.ripen(w.mark,true,1.-w.left/TICKING)
		if ceili(before*2.)!=ceili(w.left*2.):
			Foley.at(g.land,w.at,"click",-5.,1.8)
		var crushed: bool = Vector2(g.hero.position.x-w.at.x,g.hero.position.z-w.at.z).length()<1.3 and g.jump<=0.
		if not crushed and w.left>0.:
			continue
		watches.erase(w)
		w.node.queue_free()
		w.mark.queue_free()
		if crushed:
			Foley.at(g.land,w.at,"sever",-2.,1.7)
			g.impact.sparks(g.land,w.at+Vector3.UP*.4,Color("ffcf74"))
			rest(g,w.key,w.foe,w.at)
		else:
			var foe = add(g,w.key,Foe.LATE,w.at,true,w.again)
			foe.vital = int(foe.vital*.6)
			g.remaining[w.key] = foe.vital
			g.say("Un Attardato si rialza • È in ritardo anche per questo")

# ------------------------------------------------------------- every frame

func tick(g,dt: float):
	if not built() and (g.ride.mode==g.ride.BOAT and g.ride.far or within(g.hero.position)):
		# One piece every other frame while the river goes by.
		every = not every
		prepare(100000 if within(g.hero.position) else int(every))
	var now: bool = within(g.hero.position) and not g.descent.level
	if now and not built():
		prepare()
	if now!=inside:
		inside = now
		show(g)
	if not inside:
		return
	clock += dt
	air(g)
	scene.birch.set_shader_parameter("player_chest",g.hero.global_position+Vector3.UP*1.12)
	hands(dt)
	attend(g,dt)
	g.isle.sway(scene_boat(g),-.42)
	swing += dt if not nails&(1<<PENDULUM) else 0.
	for i in 3:
		scene.blades[i].rotation.x = angle(i)
	for key in rests:
		rests[key] -= dt
	if g.spirit:
		return
	bruise = maxf(0.,bruise-dt)
	if g.ride.passive():
		return
	settle_camps(g)
	count_down(g,dt)
	pendulum(g)
	hourglass(g,dt)
	duel(g,dt)
	chase(g,dt)
	gallop(g,dt)
	escort(g,dt)

func scene_boat(g) -> Node3D:
	return g.isle.skiff

func bits(n: int) -> int:
	var sum := 0
	while n:
		sum += n&1
		n >>= 1
	return sum

# The four faces of the town clock: one minute to six, or later at last.
func hands(dt: float):
	var past := -1.+.12*bits(nails)*sin(clock*2.)
	if ending in [1,3]:
		past = clock*.5
	for pair in scene.hands:
		pair[0].rotation.z = -(TAU*.5+past/60.*TAU/12.)
		pair[1].rotation.z = -past/60.*TAU
	if ending==0 and step!=DUEL:
		hour = TAU*.5
		minute = -TAU/60.
	elif ending==1 or ending==3:
		minute = past/60.*TAU
		hour = TAU*.5+past/60.*TAU/12.
	scene.arrows[0].rotation.y = -hour
	scene.arrows[1].rotation.y = -minute
	if ending in [1,3]:
		scene.drops.rotation.y += dt*.6

# A wound that the place deals, never the last one.
func hurt(g,damage: int,from: Vector3,why: String):
	if g.guard>0. or bruise>0.:
		return
	bruise = 1.4
	g.health = maxi(1,g.health-g.arts.ward(damage))
	g.hero.recoil = .4
	g.ride.fall(g)
	g.heft.wound(g,from)
	g.skin.wound = 1.
	g.impact.play(g.land,1)
	g.say(why)

# ------------------------------------------------------------- three nails

func nail(g,i: int):
	nails |= 1<<i
	g.path.renown += 2
	g.heal(40)
	Foley.play(g.land,"bell",1.,[.9,.75,.6][i])
	g.impact.play(g.land,2)
	g.say(T.FREED[i]+"   •   Fama +2")
	if nails==7:
		step = DUEL
		g.say("Tre chiodi tolti • Al Quadrante, a levante, qualcuno ti aspetta   •   Fama +2")
	refresh(g)
	g.save.call_deferred()

# Light goes from mirror to mirror and stops at the first that looks away.
func rays():
	var top := Vector3.UP*2.2
	var points := [spot(Scene.SLIT)+top,spot(Scene.MIRRORS[0])+top,spot(Scene.MIRRORS[1])+top,spot(Scene.MIRRORS[2])+top,spot(Ground.DIAL)+Vector3(0,7.,2.4)]
	var far: Vector3 = points[0]+(points[0]-points[1]).normalized()*46.+Vector3.UP*2.
	scene.lay(scene.beams[0],far,points[1])
	var solved := nails&(1<<SUNDIAL)!=0
	var whole_ := true
	for i in 3:
		var aim: Vector3 = points[i+2]-points[i+1]
		var turn: float = 0. if solved else turns[i]*TAU/6.
		var way := aim.rotated(Vector3.UP,turn)
		var from: Vector3 = points[i]-points[i+1]
		var normal := (from.normalized()+way.normalized()).slide(Vector3.UP)
		if normal.length()>.05:
			scene.mirrors[i].rotation.y = atan2(normal.x,normal.z)
		if not whole_:
			scene.beams[i+1].hide()
			continue
		if turn==0.:
			scene.lay(scene.beams[i+1],points[i+1],points[i+2])
		else:
			whole_ = false
			scene.lay(scene.beams[i+1],points[i+1],points[i+1]+way.slide(Vector3.UP).normalized()*13.)
	if solved:
		scene.lay(scene.beams[4],points[4],points[4]+Vector3.UP*60.)
	else:
		scene.beams[4].hide()

func mirror(g) -> int:
	if step==NAILS and not nails&(1<<SUNDIAL):
		for i in 3:
			if g.near(spot(Scene.MIRRORS[i]),2.5):
				return i
	return -1

func turn(g,i: int):
	turns[i] = (turns[i]+1)%6
	Foley.play(g.land,"open",-6.,1.5)
	rays()
	if turns==[0,0,0]:
		nail(g,SUNDIAL)
	elif turns[i]==0 and range(i).all(func(k): return turns[k]==0):
		Foley.play(g.land,"bell",-10.,1.4)
		g.say("La luce passa allo specchio seguente")

func hourglass(g,dt: float):
	if pour<0.:
		return
	var gap: float = Vector2(g.hero.position.x-C.x,g.hero.position.z-C.z).distance_to(Ground.GLASS)
	if gap>RING+2.5:
		pour = -1.
		waves = 0
		for key in g.foes.keys():
			if key>=WAVES and key<AMBUSH:
				g.land.road.remove(g,key)
		Foley.play(g.land,"gush",-5.,.6)
		g.say("Sei uscito dal cerchio • La sabbia torna su da sola")
		sands()
		return
	pour += dt
	sands()
	if waves<3 and pour>[1.5,15.,29.][waves]:
		g.say(["La sabbia scende • Qualcuno non vuole","Metà della sabbia • Resta nel cerchio di pietre","Gli ultimi granelli • Resisti"][waves])
		for i in 3:
			var a := i*TAU/3.+waves*1.1
			add(g,WAVES+waves*3+i,[Foe.LATE,Foe.HASTY,Foe.WIDOW if waves==1 and i==2 else Foe.LATE][i],spot(Ground.GLASS+Vector2(sin(a),cos(a))*10.5),true)
		waves += 1
	if pour>=POUR:
		pour = -1.
		waves = 0
		for key in g.foes.keys():
			if key>=WAVES and key<AMBUSH:
				g.impact.sparks(g.land,g.foes[key].actor.position+Vector3.UP,Color("e9b46a"))
				g.land.road.remove(g,key)
		nail(g,GLASS)
		sands()

func sands():
	var part := 1. if nails&(1<<GLASS) else (clampf(pour/POUR,0.,1.) if pour>=0. else 0.)
	scene.sand[0].scale = Vector3.ONE*maxf(.02,pow(1.-part,.4))
	scene.sand[1].scale = Vector3.ONE*maxf(.05,pow(part,.4))
	scene.sand[2].visible = pour>=0.

func angle(i: int) -> float:
	if nails&(1<<PENDULUM):
		return .95*(1. if i%2 else -1.)
	return 1.02*sin(swing*1.55+i*1.9)

func pendulum(g):
	if nails&(1<<PENDULUM):
		return
	var here: Vector3 = g.hero.position-spot(Ground.NAVE)
	if absf(here.x)>20. or absf(here.z)>5.:
		return
	for i in 3:
		var a := angle(i)
		# "rotation.x" carries what hangs down toward -z.
		if absf(a)<.5 and absf(here.x-Scene.GATES[i])<.75 and absf(here.z+sin(a)*Scene.HANGING)<1.5 and g.guard<=0. and bruise<=0.:
			hurt(g,20,g.hero.position+Vector3.RIGHT,"La lama ti spinge indietro • Passa quando risale")
			g.hero.position = hold(g.hero.position,g.hero.position+Vector3.LEFT*2.2)
			Foley.play(g.land,"swing",0.,.6)

# ------------------------------------------------------------- the great dial

func duel(g,dt: float):
	if step!=DUEL:
		return
	var here := Vector2(g.hero.position.x-C.x,g.hero.position.z-C.z)
	var gap := here.distance_to(Ground.FACE)
	if not g.foes.has(BOSS):
		hour = TAU*.5
		minute = -TAU/60.
		pace = 1.
		if gap<13. and spoken:
			var foe = add(g,BOSS,Foe.COSTANZA,spot(Ground.FACE+Vector2(0,-5)),true)
			foe.wait = 1.8
			Foley.play(g.land,"bell",0.,.4)
			g.say("Costanza • «Un minuto. Solo uno.»   Attento alle lancette")
		elif gap<13. and not g.panel:
			spoken = true
			g.land.road.sheet(g,"COSTANZA, L’OROLOGIAIA",T.COSTANZA,[["Preparati",g.close]])
		return
	var foe = g.foes[BOSS]
	if not foe.alert:
		foe.called = false
		pace = 1.
		return
	if not foe.called and g.remaining[BOSS]<=foe.vital/2:
		foe.called = true
		pace = -1.35
		foe.slack = .98
		Foley.play(g.land,"bell",2.,.5)
		g.say("Costanza • «Indietro!»   Le lancette girano al contrario")
	minute += dt*.3*pace
	hour -= dt*.11*pace
	if gap>16. or gap<1.6 or g.jump>0.:
		return
	var way := (here-Ground.FACE)
	for i in 2:
		var a: float = [hour,minute][i]
		var out := Vector2(sin(a),-cos(a))
		var along := way.dot(out)
		if along>1. and along<[9.8,15.2][i] and absf(way.cross(out))<.75:
			hurt(g,14,g.hero.position+Vector3(out.y,0,-out.x),"La lancetta ti travolge • Saltala, o girale intorno")

func yield_(g,at: Vector3):
	step = CHOICE
	pace = 1.
	g.path.renown += 6
	g.heal(100)
	g.loot.spoils(g,g.loot.BOSS,at,60,1.,[39,35,38,32])
	Foley.play(g.land,"bell",3.,.6)
	g.impact.play(g.land,3)
	g.say("Costanza • «Basta. Sono stanca.»   Fama +6")
	refresh(g)
	g.save.call_deferred()

func decide(g,i: int):
	step = DONE
	ending = i+1
	if tracked==MAIN:
		tracked = -1
	g.path.renown += 5
	g.health = 100
	clear(g)
	Foley.play(g.land,"bell",4.,[1.,.5,.8][i])
	g.impact.play(g.land,3)
	finish(g)
	g.land.road.sheet(g,["LE SEI IN PUNTO","L’ORA CUSTODITA","LE SEI E UN MINUTO"][i],T.CHOICES[i][1]+"\n\nFama +5   •   "+T.RELICS[ending],[["Continua",g.close]])

# The gift of the morning one has chosen.
func bonus(key: String) -> int:
	return [{},{"cura":10},{"critico":10},{"difesa":3}][ending].get(key,0)

# ------------------------------------------------------------- the errands

func home(i: int) -> Vector3:
	var p: Vector2 = HOMES[i]
	if i==HIDE and tasks[HIDE]==1:
		p = Scene.NOOKS[mini(finds,3)]
	elif i==MIDWIFE and tasks[MIDWIFE]>1:
		p = Ground.FARM+Vector2(-2.6,.6)
	return spot(p)

func task_of(k: int) -> int:
	return [BREAD,CAPTAIN,WATCHES,LETTERS][k]

func slot(i: int) -> int:
	return [BREAD,CAPTAIN,WATCHES,LETTERS].find(i)

# One of the three things that an errand asks for.
func gather(g,i: int,k: int,text: String):
	var s := slot(i)
	if tasks[i]!=1 or marks[s]&(1<<k):
		return
	marks[s] |= 1<<k
	if marks[s]==7:
		complete(g,i)
	else:
		g.say("%s   •   %d di 3"%[text,bits(marks[s])])
		refresh(g)

func complete(g,i: int):
	if tasks[i]!=1:
		return
	tasks[i] = 2
	Foley.play(g.land,"bell",-7.,1.1)
	g.say(T.TASKS[i]+" • Fatto. Torna da "+T.PEOPLE[i])
	refresh(g)
	g.save.call_deferred()

func comb(g) -> int:
	if tasks[BREAD]==1:
		for i in 3:
			if not marks[0]&(1<<i) and g.near(spot(Scene.COMBS[i]),2.3):
				return i
	return -1

func proof(g) -> int:
	if tasks[CAPTAIN]==1:
		for i in 3:
			if not marks[1]&(1<<i) and g.near(spot(Scene.PROOFS[i]),2.4):
				return i
	return -1

# On the other shore: a door where a letter was meant to arrive.
func reader(g) -> int:
	if tasks[LETTERS]==1 and g.lands.scene and g.lands.calm(g):
		for i in 3:
			if not marks[3]&(1<<i) and g.near(g.lands.actors[READERS[i]].position,2.8):
				return i
	return -1

func chase(g,dt: float):
	if bees<=0.:
		if swarm:
			swarm.hide()
		return
	bees -= dt
	sting = maxf(0.,sting-dt)
	var way: Vector3 = g.hero.position-swarm.position
	way.y = 0.
	swarm.position += way.limit_length(5.3*dt)
	swarm.position.y = lerpf(swarm.position.y,g.hero.position.y+1.3,.1)
	for i in swarm.multimesh.instance_count:
		var a := clock*(5.+i%5)+i*2.4
		swarm.multimesh.set_instance_transform(i,Transform3D(Basis(Vector3.UP,a),Vector3(sin(a)*(.3+.02*i),.5*sin(a*1.7+i),cos(a*.9)*(.3+.02*i))))
	if g.hero.position.y< -.08:
		bees = 0.
		g.say("Le api non entrano nell’acqua • Ti lasciano perdere")
	elif way.length()<1.1 and sting<=0. and g.guard<=0.:
		sting = .8
		g.health = maxi(1,g.health-4)
		g.skin.wound = .6
		g.hero.recoil = .2

func rouse(g,at: Vector3):
	if not swarm:
		swarm = MultiMeshInstance3D.new()
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		var bee := BoxMesh.new()
		bee.size = Vector3(.05,.045,.08)
		many.mesh = bee
		many.instance_count = 42
		swarm.multimesh = many
		var coat := StandardMaterial3D.new()
		coat.albedo_color = Color("d79a22")
		coat.emission_enabled = true
		coat.emission = Color("5a3606")
		swarm.material_override = coat
		swarm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		swarm.custom_aabb = AABB(Vector3.ONE*-2.,Vector3.ONE*4.)
		scene.stage.add_child(swarm)
	swarm.position = at+Vector3.UP
	swarm.show()
	bees = 9.
	sting = 1.4

func gallop(g,dt: float):
	if tasks[RACE]!=1:
		return
	if lap>=0.:
		lap += dt
		if lap>LAP:
			lap = -1.
			lantern = 0
			Foley.play(g.land,"cloth",-2.,.6)
			g.say("Tempo scaduto • Riparti dalla prima lanterna")
			dress(g)
			return
	if g.ride.mode!=g.ride.HORSE or not g.near(spot(Scene.RACE[lantern]),5.5):
		return
	scene.lanterns[lantern].show()
	Foley.play(g.land,"gush",-8.,1.4)
	lantern += 1
	if lantern==1:
		lap = 0.
		g.say("Via • %d secondi, otto lanterne"%int(LAP))
	elif lantern==Scene.RACE.size():
		var took := lap
		lap = -1.
		lantern = 0
		complete(g,RACE)
		g.say("Otto lanterne in %d secondi • Torna da Ercole"%ceili(took))

func escort(g,dt: float):
	if not walking:
		return
	var ines: Node3D = people[MIDWIFE]
	var goal := spot(Ground.FARM+Vector2(-2.6,.6))
	var gap: float = ines.position.distance_to(g.hero.position)
	if gap>48.:
		walking = false
		ambush = 0
		ines.position = home(MIDWIFE)
		g.say("Hai perso Ines • È tornata alla sua casa")
		refresh(g)
		return
	var peril := false
	for key in g.foes:
		peril = peril or g.foes[key].alert and g.foes[key].actor.position.distance_to(ines.position)<15.
	var left := ines.position.distance_to(goal)
	if ambush<2 and left<[84.,36.][ambush]:
		for i in 2+ambush:
			var a := i*2.1+ambush
			add(g,AMBUSH+ambush*4+i,Foe.HASTY if i==1 else Foe.LATE,ines.position+Vector3(sin(a),0,cos(a))*6.,true)
		ambush += 1
		g.say(["Ines • «Eccoli. Io aspetto qui, tu fai con comodo.»","Ines • «Ancora? Ma non hanno una casa?»"][ambush-1])
		return
	if peril or gap>11.:
		return
	var next: Vector3 = terra.way(ines.position,goal)
	var step_ := (next-ines.position).slide(Vector3.UP)
	var before := ines.position
	ines.position = hold(before,before+step_.limit_length(3.3*dt))
	ines.rotation.y = lerp_angle(ines.rotation.y,atan2(-step_.x,-step_.z),1.-exp(-dt*6.))
	if ines.position.distance_to(goal)<3.2:
		walking = false
		ambush = 0
		complete(g,MIDWIFE)
		g.say("Ines è arrivata • Parlale")

# ------------------------------------------------------------- talking

func person(g) -> int:
	for i in people.size():
		if people[i].visible and g.near(people[i].position,2.8):
			return i
	return -1

func tower(g) -> int:
	for i in Scene.TOWERS.size():
		if not lit&(1<<i) and g.near(spot(Scene.TOWERS[i]),3.7):
			return i
	return -1

func chest(g) -> int:
	for i in scene.chests.size():
		if not opened&(1<<i) and g.near(scene.chests[i][2],2.2):
			return i
	return -1

func at_glass(g) -> bool:
	return step==NAILS and not nails&(1<<GLASS) and pour<0. and g.near(spot(Ground.GLASS),5.2)

func at_lever(g) -> bool:
	return step==NAILS and not nails&(1<<PENDULUM) and g.near(spot(Ground.NAVE+Vector2(16.4,0)),2.6)

func verb(g) -> String:
	if g.spirit or g.party or g.descent.level:
		return ""
	if reader(g)>=0:
		return "Consegna"
	if not within(g.hero.position) or not built() or g.ride.passive():
		return ""
	if g.near(LAND,2.6):
		return "Torna"
	if g.near(ginepro.position,2.8):
		return "Parla"
	if step==CHOICE and g.near(spot(MOTHER),3.6):
		return "Avvicinati"
	if comb(g)>=0:
		return "Prendi"
	if proof(g)>=0:
		return "Leggi"
	if person(g)>=0:
		return "Trovata" if person(g)==HIDE and tasks[HIDE]==1 else "Parla"
	if mirror(g)>=0:
		return "Gira"
	if at_glass(g):
		return "Capovolgi"
	if at_lever(g):
		return "Tira"
	if chest(g)>=0:
		return "Apri"
	if tower(g)>=0:
		return "Accendi"
	return ""

func interact(g,alt: bool) -> bool:
	if alt or verb(g)=="":
		return false
	var leave := [["Riprendi il cammino",g.close]]
	var i := reader(g)
	if i>=0:
		gather(g,LETTERS,i,"Lettera consegnata")
		Foley.play(g.land,"page",-3.)
		g.land.road.sheet(g,T.LETTERS[i][0],T.LETTERS[i][1],leave)
		return true
	if g.near(LAND,2.6):
		sail(g,false)
	elif g.near(ginepro.position,2.8):
		lamplighter(g)
	elif step==CHOICE and g.near(spot(MOTHER),3.6):
		g.land.road.sheet(g,"COSTANZA",T.KNEELING,range(3).map(func(k): return [T.CHOICES[k][0],decide.bind(g,k)]))
	elif comb(g)>=0:
		i = comb(g)
		Foley.play(g.land,"cloth",-3.,.8)
		rouse(g,spot(Scene.COMBS[i]))
		gather(g,BREAD,i,"Un favo di miele • Le api ti inseguono")
	elif proof(g)>=0:
		i = proof(g)
		Foley.play(g.land,"page",-3.)
		gather(g,CAPTAIN,i,"Una carta sul Capitano")
		g.land.road.sheet(g,T.PAPERS[i][0],T.PAPERS[i][1],leave)
	elif person(g)>=0:
		talk(g,person(g))
	elif mirror(g)>=0:
		turn(g,mirror(g))
	elif at_glass(g):
		pour = 0.
		waves = 0
		Foley.play(g.land,"open",0.,.5)
		g.say("La clessidra gira • Resta dentro il cerchio di pietre")
	elif at_lever(g):
		Foley.play(g.land,"latch",0.,.6)
		nail(g,PENDULUM)
	elif chest(g)>=0:
		unlock(g,chest(g))
	else:
		kindle(g,tower(g))
	return true

func lamplighter(g):
	var leave := [["Riprendi il cammino",g.close]]
	if step==MEET:
		g.land.road.sheet(g,"GINEPRO   •   LAMPIONAIO",T.LAMPLIGHTER[0],[["Che cosa è successo?",func():
			step = NAILS
			finish(g)
			g.land.road.sheet(g,"GINEPRO   •   LAMPIONAIO",T.LAMPLIGHTER[1],[["Tolgo i tre chiodi",g.close]])],leave[0]])
		return
	var words: String = T.LAMPS_AFTER[ending] if ending else T.LAMPS[5 if step==CHOICE else (4 if step==DUEL and spoken else step)]
	g.health = 100
	g.land.road.sheet(g,"GINEPRO   •   LAMPIONAIO",words,leave)

func talk(g,i: int):
	var head: String = T.PEOPLE[i].to_upper()+"   •   "+T.TRADES[i]
	var leave := ["Riprendi il cammino",g.close]
	match tasks[i]:
		0:
			g.land.road.sheet(g,head,T.ASKS[i],[[["Prendo il miele","Conto fino a cento","Leggo le tre carte","Ti accompagno","Li riporto io","Provo","Le consegno io"][i],take.bind(g,i)],leave])
		1:
			if i==HIDE:
				finds += 1
				Foley.play(g.land,"yelp",-14.,1.9)
				g.impact.sparks(g.land,people[i].position+Vector3.UP,Color("ffe2a8"))
				if finds>=4:
					complete(g,HIDE)
				else:
					finish(g)
					g.land.road.sheet(g,head,"«Trovata! Però non vale, avevi guardato.»\n\n"+T.CLUES[finds],[["Conto di nuovo",g.close]])
			elif i==MIDWIFE and not walking:
				walking = true
				ambush = 0
				g.say("Ines • «Andiamo. Io cammino, tu guardi in giro.»")
			else:
				g.land.road.sheet(g,head,T.WAITS[i],[["Vado",g.close],["Lascia l’incarico",drop.bind(g,i)]])
		2:
			if i==CAPTAIN:
				g.land.road.sheet(g,head,T.VERDICT,range(2).map(func(k): return [T.VERDICTS[k][0],judge.bind(g,k)]))
			else:
				close_(g,i,head,T.THANKS[i])
		3:
			g.health = 100
			g.say(T.PEOPLE[i]+" • "+(T.VALERIO[verdict] if i==CAPTAIN else (T.DAWN[i] if ending in [1,3] and T.DAWN.has(i) else T.LATER[i])))

func judge(g,k: int):
	verdict = k+1
	close_(g,CAPTAIN,T.PEOPLE[CAPTAIN].to_upper(),T.VERDICTS[k][1])

func close_(g,i: int,head: String,words: String):
	tasks[i] = 3
	if tracked==i:
		tracked = -1
	g.path.renown += 2
	g.satchel.coins = mini(9999,g.satchel.coins+55)
	g.satchel.tonics = mini(9,g.satchel.tonics+1)
	g.health = 100
	Foley.play(g.land,"coins",-6.)
	finish(g)
	g.land.road.sheet(g,head,words+"\n\nFama +2   •   55 corone   •   Un tonico",[["Riprendi il cammino",g.close]])

func take(g,i: int):
	tasks[i] = 1
	if slot(i)>=0:
		marks[slot(i)] = 0
	if i==HIDE:
		finds = 0
	elif i==WATCHES:
		for c in THIEVES:
			rests.erase(FIRST+c*10)
	elif i==RACE:
		lap = -1.
		lantern = 0
	if tracked!=i:
		track(g,i)
	else:
		finish(g)
	Foley.play(g.land,"page",-5.)
	g.say("Ercole ti presta un cavallo   •   X Chiama il cavallo" if i==RACE and g.ride.mine<0 else "Incarico • "+T.TASKS[i])
	if i==HIDE:
		g.land.road.sheet(g,"LISETTA",T.CLUES[0],[["Novantanove, cento",g.close]])
	elif i==MIDWIFE:
		walking = true
		ambush = 0

func drop(g,i: int):
	tasks[i] = 0
	if tracked==i:
		tracked = -1
	calm_down(g)
	finish(g)

func kindle(g,i: int):
	lit |= 1<<i
	g.path.renown += 1
	var p := spot(Scene.TOWERS[i])
	g.atlas.reveal(p,72.)
	Foley.play(g.land,"gush",-3.,.6)
	Foley.play(g.land,"bell",-6.,.8)
	for k in 4:
		g.impact.sparks(g.land,p+Vector3.UP*(4.4+k*.5),Color("ffb45a"))
	if lit==(1<<Scene.TOWERS.size())-1:
		g.path.renown += 3
		g.say("Quattro fuochi sulla riva dell’Alba • Fama +4")
	else:
		g.say(T.LOOKOUTS[i]+" • Mappa rivelata   •   Fama +1")
	refresh(g)

func unlock(g,i: int):
	opened |= 1<<i
	Foley.play(g.land,"open",-2.)
	var coins := 30+3*i
	g.satchel.coins = mini(9999,g.satchel.coins+coins)
	var more := ""
	if i%2:
		var id: int = g.loot.choose(g.loot.CHOSEN)
		more = "   •   %s"%g.loot.FINDS[id][0]
		g.loot.gain(g,id)
	elif g.satchel.tonics<9:
		g.satchel.tonics += 1
		more = "   •   Un tonico"
	g.say("Forziere • +%d corone%s"%[coins,more])
	refresh(g)

# ------------------------------------------------------------- guidance

func guiding(g) -> bool:
	if g.spirit or g.descent.level or g.raid.on() or not open(g):
		return false
	return within(g.hero.position) or tracked==MAIN or tracked>=0

func nearest(g,points: Array,done: int) -> Vector3:
	var best := INF
	var goal := LAND
	for k in points.size():
		var gap: float = points[k].distance_to(g.hero.position)
		if not done&(1<<k) and gap<best:
			best = gap
			goal = points[k]
	return goal

func target(g) -> Vector3:
	var here: Vector3 = g.hero.position
	if not within(here) or not built():
		if tracked==LETTERS and tasks[LETTERS]==1 and g.lands.scene:
			return nearest(g,READERS.map(func(i): return g.lands.actors[i].position),marks[3])
		var away = g.land.abroad(here)
		if away and away!=self:
			return away.home_dock()
		return g.isle.LAND if g.isle.within(here) else g.isle.BOAT
	# The letters are read in the valley: from here one goes to the boat.
	return LAND if tracked==LETTERS and tasks[LETTERS]==1 else aim(g,tracked)

func stands(i: int) -> Vector3:
	return people[i].position if i<people.size() else home(i)

# Where a task takes place, wherever the hero is: the map asks as well. Below
# zero, or MAIN, is the story of the shore.
func aim(g,i: int) -> Vector3:
	var here: Vector3 = g.hero.position
	if i==LETTERS and tasks[i]==1 and g.lands.scene:
		return nearest(g,READERS.map(func(k): return g.lands.actors[k].position),marks[3])
	if i>=0 and i<MAIN:
		if tasks[i]==2 or i==HIDE and finds>=4:
			return stands(i)
		match i:
			BREAD:
				return nearest(g,Scene.COMBS.map(spot),marks[0])
			HIDE:
				# The clue tells where: the diamond only points at the town.
				return spot(Ground.TOWN+Vector2(0,14))
			CAPTAIN:
				return nearest(g,Scene.PROOFS.map(spot),marks[1])
			MIDWIFE:
				return spot(Ground.FARM+Vector2(-2.6,.6)) if walking else stands(i)
			WATCHES:
				return nearest(g,THIEVES.map(func(c): return g.foes[FIRST+c*10].actor.position if g.foes.has(FIRST+c*10) else spot(CAMPS[c][0])),marks[2])
			RACE:
				return spot(Scene.RACE[lantern])
		return LAND
	match step:
		MEET:
			return ginepro.position if ginepro else spot(GINEPRO)
		NAILS:
			var goal := nearest(g,SITES.map(spot),nails)
			if goal.distance_to(here)<24.:
				if goal==spot(Ground.DIAL):
					for k in 3:
						if turns[k]:
							return spot(Scene.MIRRORS[k])
				elif goal==spot(Ground.NAVE):
					return spot(Ground.NAVE+Vector2(16.4,0)) if here.x>spot(Ground.NAVE).x-20. and absf(here.z-goal.z)<5. else spot(Ground.NAVE+Vector2(-19.5,0))
			return goal
		DUEL:
			return g.foes[BOSS].actor.position if g.foes.has(BOSS) else spot(Ground.FACE)
		CHOICE:
			return spot(MOTHER)
	return LAND

func guide(g,q):
	var goal := target(g)
	if not within(g.hero.position):
		if tracked==LETTERS and tasks[LETTERS]==1:
			return q.step(g,T.TASKS[LETTERS]+" • %d/3"%bits(marks[3]),goal,2.8,"Porta la lettera","F Consegna la lettera",[KEY_E],T.HINTS[LETTERS])
		if g.isle.within(g.hero.position) or g.land.abroad(g.hero.position):
			return q.step(g,T.TITLE,goal,2.2,"Raggiungi il molo","F Torna a valle",[KEY_E],"La barca passa sempre dalla riva di Mira.")
		return q.step(g,T.TITLE,goal,2.4,"Raggiungi la barca nera sulla riva, a est del ponte","F Salpa verso l’Alba",[KEY_E],"Oltre il lago c’è una riga di luce rosa che non diventa mai giorno.")
	if tracked>=0 and tracked<MAIN:
		return errand(g,q,goal)
	match step:
		MEET:
			return q.step(g,"L’ora ferma",goal,2.8,"Segui la strada fino al paese","F Parla al lampionaio",[KEY_E],"A Quasigiorno manca un minuto alle sei, da cent’anni. Qualcuno accende ancora le lampade.")
		NAILS:
			return trial(g,q,goal)
		DUEL:
			return Combat.describe(q,g,"Il Quadrante",goal,"Raggiungi il grande orologio, a levante","Le due lancette spazzano il quadrante: saltale o gira loro intorno. A metà della vita girano al contrario. Costanza chiude cerchi e anelli sempre nello stesso ordine.")
		CHOICE:
			return q.step(g,"L’ultimo minuto",goal,3.6,"Avvicinati a Costanza","F Decidi",[KEY_E],"La scelta è per sempre: cambia il cielo di questa riva e ti lascia un dono.")
	return q.step(g,T.TITLE,LAND,2.6,"Il molo riporta a valle • In paese c’è ancora da fare" if not tasks.all(func(t): return t==3) else "Il molo riporta a valle","F Torna a valle",[KEY_E],T.ENDINGS[ending]+". "+T.RELICS[ending]+".")

func trial(g,q,goal: Vector3):
	var head := "L’ora ferma • Chiodi %d/3"%bits(nails)
	if Combat.focus(g) and pour<0.:
		return Combat.describe(q,g,head,goal,"","Un Attardato che cade lascia un orologio che ticchetta. Passaci sopra prima che si rialzi.")
	if pour>=0.:
		return q.step(g,"La Clessidra • %d s"%ceili(POUR-pour),spot(Ground.GLASS),RING,"Resta dentro il cerchio di pietre","Resisti dentro il cerchio",[],"Se esci dal cerchio la sabbia torna su. Quando finisce, chi ti attacca finisce con lei.")
	var which := -1
	for i in 3:
		if not nails&(1<<i) and g.near(spot(SITES[i]),24.):
			which = i
	if which<0:
		return q.step(g,head,goal,3.,"Raggiungi il chiodo più vicino: "+T.PLACES[SITES.map(spot).find(goal)] if SITES.map(spot).has(goal) else "Raggiungi il chiodo più vicino","",[],"Tre posti tengono ferma l’ora: la Meridiana a nord, la Clessidra a sud, il Pendolo a nord-est. In qualunque ordine.")
	return q.step(g,"La "+T.PLACES[which] if which<2 else "Il Pendolo",goal,[2.5,5.2,2.6][which],["Raggiungi lo specchio che guarda altrove","Raggiungi la clessidra","Entra nella navata • Passa quando la lama risale"][which],TITLES[which],[KEY_E],["La luce entra dalla fessura e rimbalza da uno specchio all’altro. Girali finché tocca la punta dello gnomone.","Capovolgila e resta nel cerchio di pietre finché la sabbia è scesa.","Tre lame attraversano la navata. La leva è in fondo."][which])

func errand(g,q,goal: Vector3):
	var i := tracked
	var help: String = T.HINTS[i]+" Per abbandonarlo, apri il Diario."
	if tasks[i]==2:
		return q.step(g,T.TASKS[i],goal,2.8,"Torna da "+T.PEOPLE[i],"F Parla a "+T.PEOPLE[i],[KEY_E],"Hai fatto quello che serviva. Torna a raccontarlo.")
	if Combat.focus(g):
		return Combat.describe(q,g,T.TASKS[i],goal,"Prima difenditi",help)
	match i:
		BREAD:
			return q.step(g,T.TASKS[i]+" • %d/3"%bits(marks[0]),goal,2.3,"Le api ti inseguono • Corri, o entra nell’acqua" if bees>0. else "Raggiungi un alveare, a nord del paese","F Prendi il favo",[KEY_E],help)
		HIDE:
			return q.step(g,T.TASKS[i]+" • %d/4"%finds,goal,0.,T.NEAR[mini(finds,3)],"",[],T.CLUES[mini(finds,3)])
		CAPTAIN:
			return q.step(g,T.TASKS[i]+" • %d/3"%bits(marks[1]),goal,2.4,"Raggiungi la carta più vicina","F Leggi la carta",[KEY_E],help)
		MIDWIFE:
			if walking:
				var gap: float = people[i].position.distance_to(g.hero.position)
				return q.step(g,T.TASKS[i],goal,3.,"Ines ti aspetta • Torna vicino a lei" if gap>11. else "Accompagna Ines alla cascina • %d m"%roundi(people[i].position.distance_to(goal)),"",[],help)
			return q.step(g,T.TASKS[i],goal,2.8,"Raggiungi Ines","F Parti con Ines",[KEY_E],help)
		WATCHES:
			return q.step(g,T.TASKS[i]+" • %d/3"%bits(marks[2]),goal,5.,"Raggiungi chi porta l’orologio rubato","Abbattilo",[],help)
		RACE:
			return q.step(g,T.TASKS[i]+(" • %d s"%ceili(LAP-lap) if lap>=0. else ""),goal,0.,("Lanterna %d di 8"%(lantern+1) if lap>=0. else "Raggiungi la prima lanterna in sella") if g.ride.mode==g.ride.HORSE else "Monta in sella   •   X","",[],help)
	return q.step(g,T.TASKS[i]+" • %d/3"%bits(marks[3]),LAND,2.6,"Le porte sono sull’altra riva • Vai al molo","F Torna a valle",[KEY_E],help)

# Along the tracks, not across the woods.
func next(g,goal: Vector3) -> Vector3:
	return terra.way(g.hero.position,goal) if terra else goal

# ------------------------------------------------------------- the diary

func journal(_g) -> String:
	return ["Oltre il lago c’è una riga di luce che non diventa mai giorno. La barca nera sa la strada.",
		"A Quasigiorno manca un minuto alle sei. Cerca il lampionaio.",
		"Tre chiodi tengono ferma l’ora: Meridiana, Clessidra e Pendolo • %d/3"%bits(nails),
		"Costanza ti aspetta al Quadrante, a levante.",
		"Costanza è in ginocchio. L’ultimo minuto aspetta te.",
		T.ENDINGS[ending]+" • "+T.RELICS[ending]][step]

func entries(g) -> Array:
	var free: bool = not g.spirit and not g.archive.inside(g)
	var out := [{"id":"Alba","icon":"candelabra","tint":"c07a5a","title":T.TITLE,"line":journal(g),"more":"" if step<NAILS else "Vedette %d/4 • Forzieri %d/10 • Incarichi %d/7"%[bits(lit),bits(opened),tasks.count(3)],"on":step==DONE,"locked":not open(g),"pips":[bits(nails) if step==NAILS else 0,3 if step==NAILS else 0]}]
	if not open(g):
		return out
	if step<DONE and free:
		out[0].verb = "Non seguire" if tracked==MAIN else "Segui"
		out[0].act = track.bind(g,MAIN)
	return out

func tally(i: int) -> String:
	if tasks[i]!=1:
		return ""
	if slot(i)>=0:
		return "%d/3"%bits(marks[slot(i)])
	return "%d/4"%mini(finds,4) if i==HIDE else ""

# The errands in hand, for the list of the diary.
func errands(g) -> Array:
	var out := []
	for i in 7:
		if tasks[i] in [1,2]:
			var entry := {"id":"Alba%d"%i,"icon":T.ICONS[i],"tint":T.TINTS[i],"title":T.TASKS[i],"line":"Torna da "+T.PEOPLE[i] if tasks[i]==2 else T.HINTS[i].get_slice(". ",0).trim_suffix(".")+".","on":false,"badge":"!" if tasks[i]==2 else "","tally":tally(i)}
			if tasks[i]==1:
				entry.quit = drop.bind(g,i)
			out.append(entry)
	return out

# ------------------------------------------------------------- how it looks

# One at a time while the boat is on its way: a face takes a moment to make.
# The midwife has the body of those who can walk.
const LOOKS := [["mira",Color(1.15,.95,.75),Color("8a5a3a")],["mira",Color(1.1,.7,.6),Color("c08a4a")],["smith",Color(.42,.5,.72),Color(.7,.68,.66)],["rune",Color(1.05,1.3,1.1),Color("9a948c")],["smith",Color(.75,.62,.42),Color(.3,.24,.2)],["ferry",Color(.8,.55,.4),Color(1.2,1.15,1.1)],["mira",Color(.45,.6,.9),Color("4a3428")],["ferry",Color(.62,.58,.72),Color(1.7,1.7,1.7)],["rune",Color(.95,.72,.5),Color("a5583a")]]

func populate(land,i: int):
	var actor: Node3D = land.figure(home(i) if i<7 else spot([GINEPRO,MOTHER][i-7]),"3a4450","ffb060")
	actor.look = Look.attach(actor,LOOKS[i][0],LOOKS[i][1],"",LOOKS[i][2])
	actor.rotation.y = i*1.3 if i<7 else [PI*.5,PI][i-7]
	if i==HIDE:
		actor.scale = Vector3.ONE*.68
	plates.append(plate(actor))
	actor.hide()
	if i<7:
		people.append(actor)
	elif i==7:
		ginepro = actor
	else:
		mother = actor

func plate(actor: Node3D) -> Label3D:
	var p := Label3D.new()
	actor.add_child(p)
	p.position.y = 2.45
	p.font_size = 36
	p.outline_size = 9
	p.pixel_size = .0009
	p.fixed_size = true
	p.modulate = Color("ffe2a8")
	p.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	return p

func attend(g,dt: float):
	for i in people.size()+2:
		var actor: Node3D = people[i] if i<people.size() else [ginepro,mother][i-people.size()]
		if not shown(g,i):
			actor.hide()
			continue
		var way: Vector3 = g.hero.position-actor.position
		var gap := way.length()
		actor.visible = gap<90.
		if gap>30.:
			continue
		var going: bool = i==MIDWIFE and walking and actor.has_meta("last") and actor.position.distance_to(actor.get_meta("last"))>dt*.8
		actor.set_meta("last",actor.position)
		if i==people.size()+1 and step==CHOICE:
			actor.look.play("Death",.2,0.)
			actor.look.player.seek(minf(actor.look.player.current_animation_position,.62),true)
			continue
		if not going and gap<6. and gap>.3:
			actor.rotation.y = lerp_angle(actor.rotation.y,atan2(-way.x,-way.z),1.-exp(-dt*2.4))
		var clip := "Walk" if going else ("Talk" if gap<3.2 else "Wait")
		if not actor.look.player.has_animation(clip):
			clip = "Idle"
		actor.look.play(clip,.35)
		actor.look.player.advance(dt)

# Who is there depends on the story.
func shown(g,i: int) -> bool:
	if g.spirit:
		return false
	if i==8:
		return step==CHOICE or step==DONE and ending!=1
	return i!=CAPTAIN or ending!=1 or tasks[CAPTAIN]!=3

func dress(g):
	if not scene or not built():
		return
	rays()
	sands()
	scene.lever.rotation.z = -.6 if nails&(1<<PENDULUM) else .6
	for i in 3:
		scene.combs[i].visible = tasks[BREAD]==1 and not marks[0]&(1<<i)
		scene.proofs[i].visible = tasks[CAPTAIN]<2 and not marks[1]&(1<<i)
	for i in scene.lanterns.size():
		scene.lanterns[i].visible = tasks[RACE]>1 or tasks[RACE]==1 and (i<lantern or i==0 and lap<0.)
	for i in scene.fires.size():
		scene.fires[i].visible = lit&(1<<i)!=0
	for i in scene.chests.size():
		scene.chests[i][1].rotation.x = -1.9 if opened&(1<<i) else 0.
	scene.cradle.visible = step>=CHOICE and ending!=1
	scene.cradle.position = spot(MOTHER+Vector2(1.5,-1.))
	scene.water.set_shader_parameter("flow",1. if ending in [1,3] else 0.)
	scene.water.set_shader_parameter("low",[Color(.93,.60,.42),Color(1.,.74,.46),Color(.62,.38,.52),Color(.78,.76,.70)][ending])
	scene.water.set_shader_parameter("high",[Color(.42,.40,.56),Color(.40,.50,.66),Color(.16,.15,.34),Color(.36,.52,.68)][ending])
	for i in people.size():
		people[i].visible = shown(g,i)
		var news: String = ["!","","?",""][tasks[i]]
		plates[i].text = (news+"\n" if news else "")+T.PEOPLE[i]
		if i==HIDE and tasks[i]==1:
			plates[i].text = ""
		plates[i].visibility_range_end = 30. if news else 14.
		if i!=MIDWIFE or not walking:
			people[i].position = home(i)
	scene.grown[0].set_shader_parameter("breath",[Vector3(.62,.36,.31),Vector3(.86,.62,.44),Vector3(.28,.18,.31),Vector3(.62,.64,.62)][ending])
	scene.grown[0].set_shader_parameter("loft",[Vector3(.36,.24,.28),Vector3(.50,.45,.47),Vector3(.14,.11,.23),Vector3(.38,.46,.54)][ending])
	if people:
		plates[7].text = ("!\n" if step==MEET else "")+"Ginepro"
		plates[7].visibility_range_end = 40. if step==MEET else 14.
		plates[8].text = ("!\n" if step==CHOICE else "")+"Costanza"
		plates[8].visibility_range_end = 40. if step==CHOICE else 14.

func show(g):
	if scene:
		scene.stage.visible = inside
	for id in ["Keep","KeepLights","AshGround","AshRoad"]:
		g.land.get_node(id).visible = not inside
	for peak in g.land.peaks:
		peak.visible = not inside
	if inside:
		dress(g)
		air(g)
	else:
		clear(g)
		for actor in people+([ginepro,mother] if ginepro else []):
			actor.hide()
		g.land.atmosphere.fog_density = g.land.HAZE
		g.land.atmosphere.sky.sky_material.set_shader_parameter("hour",0)
		g.land.moon.rotation_degrees = Vector3(-32,142,0)
		g.land.road.tower.refresh(g)

# Light comes from the east here, low, and says what hour it is.
func air(g):
	var a: Environment = g.land.atmosphere
	a.fog_density = [.0052,.0036,.006,.0034][ending]
	a.fog_light_color = Color("2a7480") if g.spirit else Color(["8a5f58","b98a68","3a2c4c","9aa2a6"][ending])
	a.ambient_light_color = Color(["b7a3b4","d6c0ae","8f86c0","c2cbd6"][ending])
	a.sky.sky_material.set_shader_parameter("hour",ending+1)
	var sun: DirectionalLight3D = g.land.moon
	sun.rotation_degrees = [Vector3(-24,83,0),Vector3(-20,83,0),Vector3(-38,112,0),Vector3(-40,72,0)][ending]
	sun.light_color = Color(["ffc096","ffcf94","b9b2f0","fff0da"][ending])
	sun.light_energy = [.78,1.35,.62,1.3][ending]
	hours(g,a,sun)

# Until somebody decides it is always one minute to six, and it stays so for
# whoever keeps the hour. If morning comes, evening comes too.
const DAYS := {1:[Color(1.,.66,.34),Color(.62,.56,.56),Color(.24,.36,.55)],3:[Color(.80,.74,.66),Color(.50,.61,.72),Color(.20,.37,.60)]}

func hours(g,a: Environment,sun: DirectionalLight3D):
	var life = g.vite.called("alba")
	if g.party or g.spirit:
		return
	veil = move_toward(veil,life.mist() if life.ready else 0.,.004)
	a.fog_density *= 1.+5.*veil
	if not DAYS.has(ending):
		return
	var dark: float = life.clock.night()
	var red: float = maxf(smoothstep(2.2,.4,absf(life.clock.hour-6.8)),smoothstep(2.6,.5,absf(life.clock.hour-18.6)))
	var cast := Color.WHITE.lerp(Color(.12,.15,.30),dark)
	var sky: ShaderMaterial = a.sky.sky_material
	sky.set_shader_parameter("hour",5)
	for i in 3:
		var c: Color = (DAYS[ending][i]*cast).lerp(Color("c06a4a"),red*[.45,.2,0.][i])
		sky.set_shader_parameter("far_"+["low","mid","top"][i],Vector3(c.r,c.g,c.b))
	sky.set_shader_parameter("far_signs",Vector4(dark,0.,1.-dark,.45))
	sky.set_shader_parameter("far_way",Vector3(1.,.24,-.12))
	for id in ["breath","loft"]:
		var from: Vector3 = {"breath":[Vector3(.86,.62,.44),Vector3(.62,.64,.62)],"loft":[Vector3(.50,.45,.47),Vector3(.38,.46,.54)]}[id][int(ending==3)]
		scene.grown[0].set_shader_parameter(id,from*Vector3(cast.r,cast.g,cast.b))
	a.fog_light_color *= cast
	a.ambient_light_color *= Color.WHITE.lerp(Color(.5,.56,.78),dark)
	sun.light_color = sun.light_color.lerp(Color("ff9a5a"),red*.4).lerp(Color("8fa6e0"),dark)
	sun.light_energy *= lerpf(1.,.42,dark)

func refresh(g):
	if inside and scene:
		show(g)

# ?prova=alba waits by the black boat, ?prova=quadrante before the great dial.
func rehearse(g,part:="alba"):
	g.path.renown += 10
	g.satchel.tonics = 8
	tracked = MAIN
	if part=="alba":
		g.hero.position = Vector3(8.6,0,21.4)
		g.yaw = PI*.75
	else:
		step = DUEL
		nails = 7
		prepare()
		g.hero.position = spot(Ground.FACE+Vector2(-23,-4))
		g.yaw = -PI*.5
	g.hero.rotation.y = g.yaw
	g.facing = Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
