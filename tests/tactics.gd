extends SceneTree

# Does thinking pay? The same enemies met by three players: "svelto" stands
# still and presses whatever is ready, "attento" follows the advice on the
# screen, steps out of the marked ground and chooses whom to strike first.
# "-- --table" prints the measures, "--only=class", "--group=name", "--level=n".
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
	elif key in [KEY_8,KEY_9]:
		g.battle_bar.activate(key)
	elif key:
		g.action(key)

func fight(id: String,group: String,level: int) -> Dictionary:
	var d = g.duel
	var l = g.lands
	seed(hash(id+group))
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
	d.energy = d.FULL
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
				press([KEY_J,KEY_K,KEY_5,KEY_6,KEY_7,KEY_H if g.health<50 else KEY_J][turn_%6])
			step_on()
			clock += STEP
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

func clear():
	g.close()
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	g.battle_bar.clear()

# One rule at a time.
func rules(bad: Array):
	var d = g.duel
	var T = d.Tactics
	var say := func(ok: bool,text: String):
		if not ok:
			bad.append(text)
	clear()
	g.health = 100
	var here: Vector3 = g.hero.position
	var list := []
	for i in 3:
		var foe = g.land.road.add(g,1510+i,[1,0,0][i],here+Vector3(i*2-2,0,-4))
		foe.alert = true
		T.enlist(foe)
		list.append(foe)
	say.call(list[0].duty==T.HEAL and list[1].duty==T.CAST and list[2].duty==T.SHIELD,"ruoli del gruppo %s"%[list.map(func(f): return f.duty)])
	# The shield, and what opens it.
	say.call(T.strike(g,list[2],"heavy",100,0)<50,"lo scudo non ferma niente")
	say.call(T.strike(g,list[2],"echo",100,2)==100 and list[2].split>0. and T.strike(g,list[2],"heavy",100,0)==100,"due crepe non spezzano lo scudo")
	# The chant that mends, broken and not.
	g.remaining[1511] = 20
	T.compose(g,list[0])
	say.call(list[0].singing() and list[0].spell==T.HEAL and not list[0].bites(),"il guaritore non canta")
	T.finish(g,list[0])
	say.call(g.remaining[1511]>20,"il canto finito non cura")
	T.compose(g,list[0])
	d.lessons = 4
	g.parry_wait = 0.
	d.interrupt(g)
	say.call(not list[0].singing() and list[0].wait>=T.HOARSE and list[1].apart==0. and list[0].apart==0.,"Interrompi non spezza il canto")
	# Isola: not a moment after a chant, never whom one is striking.
	d.silence = 0.
	d.apart_wait = 0.
	d.interrupt(g)
	say.call(list.all(func(f): return f.apart==0.),"un tasto in ritardo isola")
	d.silence = 9.
	g.battle_bar.selected = list[0].actor.get_instance_id()
	d.fighting = true
	d.interrupt(g)
	say.call(list[1].apart>9. and list[0].apart==0. and d.apart_wait>20.,"Isola non sceglie l'evocatore")
	g.remaining[1511] = 130
	d.struck(g,list[1],"auto",50)
	say.call(list[1].apart>9.,"il colpo automatico libera chi e' isolato")
	d.struck(g,list[1],"heavy",50)
	say.call(list[1].apart==0. and list[1].root==0.,"un colpo voluto non libera chi e' isolato")
	clear()
	# Who leads and who has a name stays in the fight.
	var boss = g.land.road.add(g,1900,2,here+Vector3(0,0,-4))
	say.call(not T.movable(g,boss) and not boss.duty,"il becchino si puo' isolare")
	clear()

func run():
	# The fight of before the tactical one, still there by choice: see war.gd.
	load("res://duel.gd").style = "classico"
	g = preload("res://world.tscn").instantiate()
	g.file = "user://tactics-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.duel.begin(g,null)
	g.land.road.rehearse(g,"campioni")
	g.duel.welcomed = true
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
			for how in ["svelto","attento"]:
				style = how
				var r := fight(id,group,level)
				rows.append(r)
				cost[how] += r.lost if r.won else maxi(r.lost,150)
				if how=="attento" and not r.won:
					bad.append([group,id,"chi ragiona deve vincere",r])
				if table:
					print("%-14s %-10s liv %2d %-8s %s %5.1f s persa %3d tonici %d pesanti %d canti %d"%[group,id,level,how,"vinto" if r.won else "PERSO",r.time,r.lost,3-g.satchel.tonics,heavy,sung])
	print("vita persa premendo a caso %d, ragionando %d"%[cost.svelto,cost.attento])
	if cost.svelto<cost.attento*1.8:
		bad.append("ragionare non conviene abbastanza")
	rules(bad)
	for b in bad:
		print("FAIL ",b)
	assert(bad.is_empty())
	g.free()
	if bad.is_empty():
		print("PASS tactics")
	quit()
