extends SceneTree

# The tactical combat played by bots in its own yard (?prova=tattica).
# "attento" follows the advice, steps out of marked ground, breaks spells;
# "svelto" stands still and presses whatever is ready, in turn.
#   -- --only=guerriero,mago  --all  --level=10  --rows=0,4,5  --style=svelto
#   -- --mates=oreste,ilde  --table  --trace  --seeds=2
const Guide = preload("res://combat_guide.gd")
const Vocations = preload("res://vocations.gd")
const STEP := 1./30.
var g
var yard

func _initialize():
	run.call_deferred()

# What a measure asks instead of the command line.
var forced := {}

func option(name: String,usual:="") -> String:
	if forced.has(name):
		return forced[name]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"+name+"="):
			return a.get_slice("=",1)
	return usual

func flag(name: String) -> bool:
	return "--"+name in OS.get_cmdline_user_args()

func press(key: int):
	if key in [KEY_5,KEY_6,KEY_7]:
		g.battle_bar.activate(4+key-KEY_5)
	elif key in [KEY_8,KEY_9,58,59]:
		g.battle_bar.activate(key)
	elif key:
		g.action(key)

func ready_(id: String,level: int,row: int,mates: Array):
	var d = g.duel
	g.close()
	yard.pick(g,id,level,false)
	if option("spec"):
		g.path.spec = Vocations.page(id).specs.keys()[int(option("spec"))] if level>2 else ""
		g.path.forget()
		g.CharacterSheet.Trade.Talents.plant(g.path)
		g.craft.sync(g)
	d.company = mates
	yard.restart(g,row)
	for i in 10:
		g._physics_process(STEP)
	d.falls = 0
	d.clock = 0.
	d.lessons = 4
	d.seen.clear()
	d.tally = {}

func fight(id: String,level: int,row: int,style: String,mates:=[]) -> Dictionary:
	var d = g.duel
	seed(hash(id+str(row)+option("seed")))
	ready_(id,level,row,mates)
	var clock := 0.
	var began := -1.
	var low := 100
	var used := {}
	var turn := 0
	var auto := 0
	var limit := 420. if row==5 else 200.
	var hurt := 0
	var was: int = g.health
	var last := 0.
	var still := 0.
	var from := Vector3.ZERO
	while clock<limit and d.falls==0 and row not in d.beaten:
		if began<0. and clock>12.:
			print("non comincia: ",g.hero.position," ",g.panel)
			break
		var f = g.battle_bar.current()
		var here: Vector3 = g.hero.position
		var way := Vector3.ZERO
		if d.fighting and began<0.:
			began = clock
		if not d.fighting:
			way = yard.ROWS[row][0]-here
			if f==null and here.distance_to(yard.ROWS[row][0])<13.:
				d.nearest(g)
		elif style=="attento" and Guide.exposed(g,here):
			way = Guide.exit_vector(g)
		elif d.woes.has("frattura_n") and style=="attento":
			for foe in g.foes.values():
				if foe.get("lights") and foe.lights:
					var near_: Array = foe.lights.duplicate()
					near_.sort_custom(func(a,b): return a.at.distance_to(here)<b.at.distance_to(here))
					way = near_[0].at-here
		elif f and (f.actor.position.distance_to(here)>d.reach(g,f)-.3 or not d.sight(g,here,f.actor.position)):
			way = f.actor.position-here
		if style=="attento" and d.fighting and f and d.heart and not Guide.exposed(g,here) and not d.woes.has("frattura_n"):
			# Each class has a place of its own where to stand.
			var post: Vector3 = d.heart.stand(f)
			if post!=Vector3.INF:
				way = post-here
		# Somebody stands in between: round them, as anybody would.
		still = still+STEP if way.length()>.2 and here.distance_to(from)<.02 else maxf(0.,still-STEP*.5)
		from = here
		if still>.5:
			way = way.rotated(Vector3.UP,1.3)
		if style=="attento" and d.fighting:
			choose()
		g.stick = Vector2(way.x,way.z).normalized().rotated(g.yaw) if way.length()>.2 else Vector2.ZERO
		if d.fighting:
			var key := 0
			if style=="attento":
				# People need a moment to read.
				if clock-last>.25:
					key = d.advised
			elif clock-last>.3:
				var keys: Array = [KEY_J,KEY_K]+d.BAR+[KEY_5,KEY_6,KEY_7,KEY_V]
				key = keys[turn%keys.size()]
				turn += 1
			if key:
				press(key)
				pressed(key)
				last = clock
		used = d.tally.duplicate()
		g._physics_process(STEP)
		watch(f,way)
		clock += STEP
		hurt += maxi(0,was-g.health)
		was = g.health
		low = mini(low,g.health)
		if flag("trace") and int(clock*30)%30==0 and f and is_instance_valid(f.actor):
			print(d.heart.panel().map(func(w): return w.get("words","")+str(snappedf(w.get("part",w.get("n",0.)),.01)) if w.kind!="slots" else w.list.map(func(x): return x[0]+str(snappedf(x[3],.1)))) if d.heart else "")
			print("%3.0f hp%3d %s%3.0f c%s gcd%.1f %s adv[%s: %s] foe%3d%% %s w%.1f q%d gap%.1f %s woes%s procs%s m%s %s"%[clock,g.health,d.res(g)[0].left(3),d.amount(g),snappedf(g.craft.c.pool,.1),d.gcd,d.casting.get("key",""),d.label(g,d.advised) if d.advised else "-",d.reason,100*d.Rules.share(g,f),f.chant if f.wind>0. else "",f.wind,d.Rules.quarry(g,f),f.actor.position.distance_to(here),f.held.keys(),d.woes.keys(),d.procs.keys(),d.squad.map(func(m): return int(m.life)),"|".join(g.foes.values().filter(func(o): return d.engaged(g,o)).map(func(o): return "%s%s %d"%[o.title.left(9),o.get("phase"),100*d.Rules.share(g,o)]))])
	g.stick = Vector2.ZERO
	return {"won":row in d.beaten,"time":clock-maxf(0.,began),"left":g.health,"low":low,"hurt":hurt,"used":used,"tonics":3-g.satchel.tonics,"cut":d.broken}

# For who measures more than victory (identity.gd).
func watch(_f,_way): pass
func pressed(_key): pass

# Whoever heals first, then the ones who sing, then the weakest.
func choose():
	var d = g.duel
	var best = null
	var most := -INF
	for f in g.foes.values():
		if not g.battle_bar.valid(f) or not d.engaged(g,f) or d.Rules.held(f,"trasformato")>0. or f.actor.position.distance_to(g.hero.position)>18.:
			continue
		var v: float = {1:6.}.get(f.duty,0.)
		match f.duty:
			d.Tactics.HEAL: v = 6.
			d.Tactics.CALLER,d.Tactics.CAST: v = 4.
			d.Tactics.LEAD: v = 2.
			d.Tactics.BRUTE: v = -1.
		if d.Rules.tier(g,f)==d.Rules.BOSS:
			v = 0.
		v -= d.Rules.share(g,f)
		if d.Rules.held(f,"difeso")>0.:
			v -= 8.
		if f.actor.get_instance_id()==g.battle_bar.selected:
			v += .8
		if v>most:
			most = v
			best = f
	if best:
		g.battle_bar.selected = best.actor.get_instance_id()

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://war-fights-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.land.road.rehearse(g,"tattica")
	g.file = ""
	g.welcome()
	yard = g.duel.yard
	var ids: Array = Array(option("only","guerriero,mago,negromante").split(",")) if not flag("all") else Vocations.ALL.keys()
	var part := option("part")
	if part:
		ids = ids.filter(func(id): return ids.find(id)%int(part.get_slice("/",1))==int(part.get_slice("/",0))-1)
	var level := int(option("level","10"))
	var style := option("style","attento")
	var mates: Array = Array(option("mates").split(",",false))
	var bad := []
	for id in ids:
		for word in option("rows","0,2,4").split(","):
			var row := int(word)
			var r := fight(id,level,row,style,mates)
			if flag("table") or flag("trace"):
				print("%-13s %-7s r%d %s %5.1f s vita %3d min %3d persa %3d toniche %d  %s"%[id,style,row,"vinto" if r.won else "PERSO",r.time,r.left,r.low,r.hurt,r.tonics," ".join(r.used.keys().map(func(k): return "%s %d/%d"%[k,r.used[k][0],r.used[k][1]]))])
			var span: Array = [[12.,45.],[18.,80.],[20.,110.],[20.,100.],[45.,190.],[100.,420.]][row]
			if style=="attento" and (not r.won or r.time<span[0] or r.time>span[1]):
				bad.append([id,row,r])
	for b in bad:
		print("FAIL ",b)
	if bad:
		push_error("%d fights out of measure"%bad.size())
	g.free()
	if bad.is_empty():
		print("PASS war_fights")
	quit()
