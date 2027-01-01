extends SceneTree

# The tactical combat in the open world: the groups that are really met on the
# road and in the lands, by a careful player and by one who presses in turn.
# "-- --table" prints the measures, "--only=class", "--group=name", "--level=n",
# "--mates=oreste,ilde".
const Guide = preload("res://combat_guide.gd")
const Vocations = preload("res://vocations.gd")
const Foe = preload("res://branco.gd")
const Ranks = preload("res://ranks.gd")
const STEP := 1./30.
const Husk = preload("res://husk.gd")
const GROUPS := {
	"solo":["road",0],"strada2":["road",0,0],"strada_prefica":["road",0,1],"strada3":["road",1,0,0],"soldati":["road",11,11,11,10],
	"lupi":[Foe.WOLF,Foe.WOLF,Foe.WOLF],"caduti":[Foe.FALLEN,Foe.FALLEN,Foe.FALLEN],"gabellieri":[Foe.TOLL,Foe.TOLL,Foe.CHIEF],"filari":[Foe.WEEPER,Foe.FALLEN,Foe.FALLEN]}
var style := "attento"
var g
var turn_ := 0
var sung := 0
var heavy := 0

var own := 0

func _initialize():
	run.call_deferred()

func option(name: String,usual:="") -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"+name+"="):
			return a.get_slice("=",1)
	return usual

func press(key: int):
	if key in [KEY_5,KEY_6,KEY_7]:
		g.battle_bar.activate(4+key-KEY_5)
	elif key in [KEY_8,KEY_9,58,59]:
		g.battle_bar.activate(key)
	elif key:
		g.action(key)

func fight(id: String,group: String,level: int) -> Dictionary:
	var d = g.duel
	var l = g.lands
	seed(hash(id+group)+int(option("seed","0")))
	turn_ = 0
	sung = 0
	heavy = 0
	g.close()
	g.satchel.tonics = 3
	g.satchel.wait = 0.
	g.cancel_motion()
	# After a defeat the spirit chooses to begin again.
	g.passage.interact(g,true)
	g.cancel_motion()
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	g.battle_bar.clear()
	# Nobody else comes: the road forgets its pauses after a defeat.
	for c in g.land.road.CAMPS.size():
		for i in 10:
			g.land.road.rests[1000+c*10+i] = 9999.
	d.company = Array(option("mates").split(",",false))
	d.woes.clear()
	d.rests.clear()
	g.path.renown = 0
	g.path.feats = 0
	g.path.grow_to(level)
	g.path.choose(id)
	g.path.spec = Vocations.page(id).specs.keys()[0] if level>2 else ""
	g.path.forget()
	g.CharacterSheet.Trade.Talents.plant(g.path)
	g.refresh()
	g.craft.c.clear(true)
	g.craft.c.rng.seed = 7
	g.arts.wounds.clear()
	g.health = 100
	g.echo = 0.
	g.parry_wait = 0.
	d.energy = d.rested_amount(g)
	d.gcd = 0.
	d.shell = 0.
	d.lessons = 4
	for key in [KEY_J,KEY_K,KEY_V,KEY_L,KEY_H,KEY_5,KEY_6,KEY_7]:
		d.seen[d.Lore.shown(g,key)] = true
	g.hero.position = g.land.terra.on(60,-118)
	var list = GROUPS[group]
	var first := 7990
	var road: bool = list[0] is String
	if road:
		first = 1500+10*({"strada3":1,"soldati":2,"strada2":0,"strada_prefica":1,"solo":0}[group])
		list = list.slice(1)
	own = first
	for i in list.size():
		var spot: Vector3 = g.hero.position+Vector3(i*2.4-2.4,0,-9)
		var foe = g.land.road.add(g,first+i,list[i],spot) if road else l.add(g,first+i,list[i],spot)
		foe.alert = true
	var clock := 0.
	var lost := 0
	var falls := 0
	var had: int = g.health
	while clock<150. and falls==0:
		if g.foes.is_empty():
			break
		var here: Vector3 = g.hero.position
		var f = g.battle_bar.current()
		if style=="attento":
			var first_ = d.Tactics.first(g)
			if first_ and (not f or f!=first_ and not (f.get("duty") in [1,2])):
				f = first_
				g.battle_bar.selected = f.actor.get_instance_id()
			elif not f or d.Tactics.apart(f):
				var best := INF
				for foe in g.foes.values():
					var gap_: float = foe.actor.position.distance_to(here)+(99. if d.Tactics.apart(foe) else 0.)
					if gap_<best:
						best = gap_
						f = foe
				g.battle_bar.selected = f.actor.get_instance_id()
		if style=="attento" and d.strict(g) and g.parry_wait<=0.:
			# The advice says who is casting and asks to choose them.
			var one = d.caster(g)
			if one:
				f = one
				g.battle_bar.selected = f.actor.get_instance_id()
		if not f:
			for foe in g.foes.values():
				if not f or foe.actor.position.distance_to(here)<f.actor.position.distance_to(here):
					f = foe
			g.battle_bar.selected = f.actor.get_instance_id()
		var way := Vector3.ZERO
		# A person needs a moment to see the mark on the ground.
		if style=="svelto":
			f = g.battle_bar.current()
			var close: bool = f and f.actor.position.distance_to(here)<=d.reach(g,f)-.3
			way = Vector3.ZERO if close or not f else f.actor.position-here
			g.stick = Vector2(way.x,way.z).normalized().rotated(g.yaw) if way else Vector2.ZERO
			if d.casting.is_empty() and d.gcd<=0.:
				turn_ += 1
				press(([KEY_J,KEY_K,KEY_5,KEY_6,KEY_7,KEY_H if g.health<50 else KEY_J]+d.BAR)[turn_%12])
			step_on()
			clock += STEP
			if '--trace' in OS.get_cmdline_user_args() and int(clock*30.)%60==0:
				print('%.0f hp%d adv%d %s sel=%s '%[clock,g.health,d.advised,d.reason,f.title],g.foes.values().map(func(x): return [x.title,x.key,x.duty,g.remaining[x.key],snappedf(x.actor.position.distance_to(here),.1),snappedf(x.apart,.1),x.get('fled'),x.alert]))
			lost += maxi(0,had-g.health)
			had = g.health
			if g.passage.walking or g.hero.position.distance_to(here)>30.:
				falls += 1
			continue
		var late: bool = Guide.exposed(g,here) and g.foes.values().any(func(x): return x.wind>0. and x.contains(here) and x.wind<x.duration*.72)
		if late:
			way = Guide.exit_vector(g)
		elif f and f.actor.position.distance_to(here)>d.reach(g,f)-.3:
			way = f.actor.position-here
			if Guide.exposed(g,here+way.normalized()*.5):
				way = Vector3.ZERO
		g.stick = Vector2(way.x,way.z).normalized().rotated(g.yaw) if way else Vector2.ZERO
		if d.casting.is_empty() and not d.Tactics.apart(f) and d.advised and d.gcd<=0.:
			press(d.advised)
		elif not way and not d.fighting and d.casting.is_empty() and d.gcd<=0.:
			# All of them lost interest: no advice comes before somebody begins.
			press(KEY_J)
		step_on()
		clock += STEP
		if '--trace' in OS.get_cmdline_user_args() and int(clock*30.)%60==0:
			print('%.0f hp%d adv%d %s sel=%s '%[clock,g.health,d.advised,d.reason,f.title],g.foes.values().map(func(x): return [x.title,x.key,x.duty,g.remaining[x.key],snappedf(x.actor.position.distance_to(here),.1),snappedf(x.apart,.1),x.get('fled'),x.alert]))
		if g.health<had:
			lost += had-g.health
		had = g.health
		if g.passage.walking or g.hero.position.distance_to(here)>30.:
			falls += 1
	g.stick = Vector2.ZERO
	return {"time":clock,"won":g.foes.is_empty() and falls==0,"left":g.health,"lost":lost,"foes":g.foes.values().map(func(f): return [f.key,f.title])}

func step_on():
	for foe in g.foes.values():
		if foe.wind>0. and foe.wind==foe.duration:
			sung += int(foe.singing())
			heavy += int(not foe.singing())
	g._physics_process(STEP)
	if g.panel:
		g.close()
	# The lands wake up while the test goes on, and whoever is born nearby would
	# join: this is about one group, and about whom it calls.
	for key in g.foes.keys():
		if not (key>=own and key<own+10) and key<g.duel.CALLED:
			g.land.road.remove(g,key)

func clear():
	g.close()
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	g.battle_bar.clear()

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://war-wild-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.duel.begin(g,null)
	g.land.road.rehearse(g,"campioni")
	g.duel.welcomed = true
	g.duel.briefed = true
	g.duel.grown_to = 99
	g.file = ""
	for c in g.lands.CAMPS.size()+g.lands.LAIRS.size():
		for i in 10:
			g.lands.rests[g.lands.base(c)+i] = 9999.
	# Nor do those who live in the region around: this is about one group.
	for v in g.vite.lands:
		for one in v.ROLL:
			v.clock.rests[v.first+one[0]] = 9999.
	var cost := {"svelto":0,"attento":0}
	var table := "--table" in OS.get_cmdline_user_args()
	var bad := []
	var who := option("only","guerriero,mago,ranger,paladino").split(",")
	for group in option("group","strada3,gabellieri").split(","):
		for id in who:
			var level := int(option("level","5"))
			var rows := []
			for how in option("how","svelto,attento").split(","):
				style = how
				var r := fight(id,group,level)
				rows.append(r)
				cost[how] += r.lost if r.won else maxi(r.lost,150)
				if how=="attento" and not r.won:
					bad.append([group,id,"chi ragiona deve vincere",r])
				if table:
					print("%-14s %-10s liv %2d %-8s %s %5.1f s persa %3d tonici %d pesanti %d canti %d"%[group,id,level,how,"vinto" if r.won else "PERSO",r.time,r.lost,3-g.satchel.tonics,heavy,sung])
	print("vita persa premendo a caso %d, ragionando %d"%[cost.svelto,cost.attento])
	# Between 1.7 and 1.9 with three seeds; below this it is not chance.
	if cost.svelto<cost.attento*1.4:
		bad.append("ragionare non conviene abbastanza")
	for b in bad:
		print("FAIL ",b)
	if bad:
		push_error("%d wrong"%bad.size())
	g.free()
	if bad.is_empty():
		print("PASS war_wild")
	quit()
