extends SceneTree

# Does thinking pay? The same three enemies of ?prova=banco, the same seeds,
# and three ways of playing that only press keys and move the stick, as a
# person does. No enemy knows which of them is at work.
#   corre   A  always on the move around the target, any key at random
#   vaga    A2 changes direction at random, any key at random
#   fermo   A3 stands within reach, any key at random
#   ruota   B  a sensible rotation on whoever is nearest: never interrupts,
#              never defends, chooses nobody
#   impara  C' as pensa, but slow (0.8 s between keys, 1 s to read a bar), and
#              one key in five is the wrong one. Only measured, no verdict.
#   pensa   C  chooses whom to strike, interrupts, defends, spares, stands to cast
# With --group=NAME the enemies are those really met on the road and in the
# lands (GROUPS), not the bench.
# "-- --only=mago --how=corre,ruota,pensa --seeds=6 --level=10 --json=FILE
#  --trace --measure" (measure: no verdict)
const Guide = preload("res://combat_guide.gd")
const Vocations = preload("res://vocations.gd")
const Foe = preload("res://branco.gd")
const GROUPS := {
	"solo":["road",0],"strada2":["road",0,0],"strada_prefica":["road",0,1],"strada3":["road",1,0,0],"soldati":["road",11,11,11,10],
	"lupi":[Foe.WOLF,Foe.WOLF,Foe.WOLF],"caduti":[Foe.FALLEN,Foe.FALLEN,Foe.FALLEN],"gabellieri":[Foe.TOLL,Foe.TOLL,Foe.CHIEF],"filari":[Foe.WEEPER,Foe.FALLEN,Foe.FALLEN]}
const STEP := 1./30.
const LIMIT := 180.
const PAUSE_ := .3
var g
var d
var rng := RandomNumberGenerator.new()

func _initialize():
	run.call_deferred()

func option(name: String,usual:="") -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"+name+"="):
			return a.get_slice("=",1)
	return usual

func flag(name: String) -> bool:
	return "--"+name in OS.get_cmdline_user_args()

func press(key: int):
	if not key:
		return
	d.ledger.add("pressed")
	if key in [KEY_5,KEY_6,KEY_7]:
		g.battle_bar.activate(4+key-KEY_5)
	elif key in [KEY_8,KEY_9,58,59]:
		g.battle_bar.activate(key)
	else:
		g.action(key)

func walk(way: Vector3):
	g.stick = Vector2(way.x,way.z).normalized().rotated(g.yaw) if way.length()>.15 else Vector2.ZERO

func gap(f) -> float: return f.actor.position.distance_to(g.hero.position)

func alive() -> Array:
	return g.foes.values().filter(func(f): return g.battle_bar.valid(f))

func nearest():
	var list := alive()
	list.sort_custom(func(a,b): return gap(a)<gap(b))
	return list[0] if list else null

func choose(f):
	if f: g.battle_bar.selected = f.actor.get_instance_id()

# ------------------------------------------------------------- the players

var last := 0.
var heading := 0.
var turn_at := 0.
var side := 1.

func any_key():
	var keys: Array = [KEY_J,KEY_K,KEY_V,KEY_L,KEY_H,KEY_5,KEY_6,KEY_7]+d.BAR
	if d.few(g):
		# On the phone there is nothing else to press.
		keys = [KEY_J,KEY_K,KEY_V,KEY_L,KEY_H,d.few_key(g,0),d.few_key(g,1)].filter(func(k): return k!=0)
	return keys[rng.randi()%keys.size()]

func spam(clock: float,how: String):
	var f = g.battle_bar.current()
	if not f:
		choose(nearest())
		f = g.battle_bar.current()
	if not f:
		walk(goal_()-g.hero.position)
		return
	var to: Vector3 = (f.actor.position-g.hero.position).slide(Vector3.UP)
	var arm: float = d.reach(g,f)
	match how:
		"corre":
			# A ring around the target as wide as the class allows.
			var ring := 2.7 if arm<5. else 9.
			var out := clampf((to.length()-ring)/1.5,-1.,1.)
			walk(to.normalized().rotated(Vector3.UP,side*PI*.5)*(1.-absf(out)*.6)+to.normalized()*out)
			if clock>turn_at:
				turn_at = clock+rng.randf_range(4.,9.)
				side = -side
		"vaga":
			if clock>turn_at:
				turn_at = clock+rng.randf_range(.6,1.8)
				heading = rng.randf_range(-1.6,1.6)
			walk(to.rotated(Vector3.UP,heading) if to.length()>2. else to.rotated(Vector3.UP,PI))
		_:
			walk(to if to.length()>arm-.3 else Vector3.ZERO)
	if clock-last>PAUSE_:
		last = clock
		press(any_key())

# What one would do on a straw man, one key after the other.
func rotation_() -> int:
	var h = d.heart
	match g.path.vocation:
		"guerriero":
			for id in ["contrattacco","affondo","spazzata","scudata"]:
				if h.can(id): return d.art_key(id,g)
		"mago":
			if not d.casting.is_empty(): return 0
			if h.page_.length()<3: return KEY_J if h.can("g_fuoco") else 0
			return d.art_key("lancia",g) if h.can("lancia") else 0
		"negromante":
			if not d.casting.is_empty(): return 0
			if h.servants().size()<h.top():
				for id in ["guardiano","spettro","lama"]:
					if h.can(id) and (h.servants(id).is_empty() or id=="lama"): return d.art_key(id,g)
			return KEY_J if h.can("assalto") else 0
	return KEY_J

func rotate_(clock: float):
	var f = g.battle_bar.current()
	if not f:
		choose(nearest())
		f = g.battle_bar.current()
	if not f:
		walk(goal_()-g.hero.position)
		return
	var to: Vector3 = f.actor.position-g.hero.position
	walk(to if to.length()>d.reach(g,f)-.4 else Vector3.ZERO)
	if clock-last>PAUSE_:
		last = clock
		if g.health<45 and not d.drunk and g.satchel.tonics>0 and g.satchel.wait<=0.:
			press(KEY_H)
		else:
			press(rotation_())

# A person needs a moment to read a bar: nothing is answered before.
const READ := .5
var clumsy := false
var seen_ := {}
var chased = null
var near_ := 0.
var stuck := 0.
var aside := 0.

func think(clock: float):
	var best = null
	var most := -INF
	for f in alive():
		var v: float = {1:6.,2:4.}.get(f.duty,0.)-d.Rules.share(g,f)
		if f.actor.get_instance_id()==g.battle_bar.selected: v += 1.2
		if d.Rules.held(f,"trasformato")>0.: v -= 20.
		# Nobody who thinks wakes the others while one is still standing.
		if f.get("alert")==false: v -= 15.
		if v>most:
			most = v
			best = f
	for k in seen_.keys():
		if not g.foes.has(k) or not g.foes[k].singing(): seen_.erase(k)
	for o in alive():
		if o.singing() and not seen_.has(o.key): seen_[o.key] = clock
	var danger = null
	if g.parry_wait<=0. and d.known(g,KEY_V):
		for o in alive():
			if o.singing() and not o.firm and o.weave in ["cura","lancia_o","richiamo","ordine"] and gap(o)<=d.voice(g) and clock-seen_[o.key]>(1. if clumsy else READ) and (not danger or o.weave=="lancia_o"):
				danger = o
	# Nobody pushes for ever against those who stand in between.
	if best and gap(best)>d.reach(g,best) and gap(best)>near_-.1 and best==chased:
		stuck += STEP
		if stuck>2.: aside = clock+6.
	else: stuck = 0.
	chased = best
	near_ = gap(best) if best else 0.
	if clock<aside: best = nearest()
	# A Mage keeps away: frost on whoever is upon him, then he writes walking off.
	var frost = null
	var off := Vector3.ZERO
	if g.path.vocation=="mago" and not danger and d.casting.is_empty():
		for o in alive():
			if gap(o)<3.4 and o.duty!=2 and d.Rules.held(o,"trasformato")<=0.:
				if d.Rules.held(o,"radicato")>.6 or d.Rules.held(o,"rallentato")>.6: off += (g.hero.position-o.actor.position).slide(Vector3.UP).normalized()
				elif not frost and d.heart.page_.count("G")==d.heart.page_.length(): frost = o
		if frost: off = Vector3.ZERO
	if frost: best = frost
	choose(danger if danger else best)
	var f = g.battle_bar.current()
	if not f:
		walk(goal_()-g.hero.position)
		return
	var here: Vector3 = g.hero.position
	var to: Vector3 = f.actor.position-here
	var way := Vector3.ZERO
	if Guide.exposed(g,here):
		way = Guide.exit_vector(g)
	elif d.casting.is_empty() and (to.length()>d.reach(g,f)-.4 or not d.sight(g,here,f.actor.position)):
		way = to
	elif off and (d.heart.page_.length()<3 or d.gcd>.1): way = off
	walk(way)
	if clock-last<=(.8 if clumsy else PAUSE_):
		return
	if clumsy and d.casting.is_empty() and rng.randf()<.2:
		last = clock
		press(any_key())
		return
	if danger:
		last = clock
		press(KEY_V)
		return
	var key: int = d.advised
	if frost and key not in [KEY_H,KEY_5,KEY_L]:
		key = d.art_key("lancia",g) if d.heart.page_.length()>1 else KEY_K
	if key==KEY_V:
		# The interruption is kept for the two spells that matter.
		key = 0
	if key and d.check(g,key)=="" or key in [KEY_L,KEY_H,KEY_5,KEY_6,KEY_7]:
		last = clock
		press(key)

# --------------------------------------------------------------- one fight

var group := ""
var own := 0

func goal_() -> Vector3:
	return d.yard.target(g) if d.yard else (g.foes.values()[0].actor.position if g.foes else g.hero.position)

# The groups of the open world, as tests/war_wild.gd puts them.
func meet(id: String,level: int):
	g.satchel.wait = 0.
	g.cancel_motion()
	g.passage.interact(g,true)
	g.cancel_motion()
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	g.battle_bar.clear()
	for c in g.land.road.CAMPS.size():
		for i in 10:
			g.land.road.rests[1000+c*10+i] = 9999.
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
	g.arts.wounds.clear()
	g.health = 100
	for key in ["echo","parry_wait","dash","riposte"]:
		g.set(key,0.)
	d.energy = d.rested_amount(g)
	d.gcd = 0.
	d.shell = 0.
	d.drunk = false
	d.lessons = 4
	for key in [KEY_J,KEY_K,KEY_V,KEY_L,KEY_H,KEY_5,KEY_6,KEY_7]:
		d.seen[d.Lore.shown(g,key)] = true
	g.hero.position = g.land.terra.on(60,-118)
	var list: Array = GROUPS[group]
	own = 7990
	var road: bool = list[0] is String
	if road:
		own = 1500+10*{"strada3":1,"soldati":2,"strada2":0,"strada_prefica":1,"solo":0}[group]
		list = list.slice(1)
	for i in list.size():
		var at: Vector3 = g.hero.position+Vector3(i*2.4-2.4,0,-9)
		var foe = g.land.road.add(g,own+i,list[i],at) if road else g.lands.add(g,own+i,list[i],at)
		foe.alert = true

func fight(id: String,level: int,how: String,seed_: int) -> Dictionary:
	g.close()
	if group:
		meet(id,level)
	else:
		d.yard.pick(g,id,level,false)
	d.company = []
	seed(hash(id)+seed_*977)
	rng.seed = seed_*7919+13
	g.craft.c.rng.seed = seed_
	for i in 10:
		g._physics_process(STEP)
	d.falls = 0
	d.beaten = []
	if d.yard:
		d.yard.beaten = d.beaten
		d.yard.quiet = true
	d.lessons = 4
	d.ledger.clear()
	g.satchel.tonics = 3
	clumsy = how=="impara"
	last = 0.
	turn_at = 0.
	seen_ = {}
	stuck = 0.
	aside = 0.
	side = 1. if rng.randf()<.5 else -1.
	var clock := 0.
	while clock<LIMIT and d.falls==0 and d.beaten.is_empty():
		match how:
			"ruota": rotate_(clock)
			"pensa","impara": think(clock)
			_: spam(clock,how)
		var here: Vector3 = g.hero.position
		g._physics_process(STEP)
		if g.panel: g.close()
		clock += STEP
		if group:
			# Whoever is born nearby would join: this is about one group.
			for key in g.foes.keys():
				if not (key>=own and key<own+10) and key<d.CALLED:
					g.land.road.remove(g,key)
			if g.passage.walking or g.hero.position.distance_to(here)>30.: d.falls += 1
			elif g.foes.is_empty(): d.beaten = [0]
		if flag("trace") and int(clock*30)%30==0:
			print("%3.0f hp%3d %s%3.0f c%s adv[%s:%s] | %s"%[clock,g.health,d.res(g)[0].left(3),d.amount(g),d.casting.get("key",""),d.label(g,d.advised) if d.advised else "-",d.reason," | ".join(alive().map(func(o): return "%s %d%% %s %.1f q%.1fm"%[o.title.left(5),100*d.Rules.share(g,o),("%s sw%.1f be%.1f wa%.1f rt%.1f al%s %s"%[o.verse() if o.wind>0. else "",o.swing,o.beat,o.wait,o.root,o.alert,o.held.keys()]),o.wind,gap(o)]))])
	walk(Vector3.ZERO)
	var r: Dictionary = d.ledger.n.duplicate()
	r.merge({"class":id,"how":how,"seed":seed_,"won":not d.beaten.is_empty(),"lost":d.falls>0,"time":d.ledger.n.kept,"left":maxi(0,g.health),"tonics":3-g.satchel.tonics,"wasted":d.ledger.wasted(),"by":d.ledger.by.duplicate(),"why":d.ledger.why.duplicate(),"foes":alive().map(func(f): return snappedf(d.Rules.share(g,f),.01))})
	return r

func mean(rows: Array,key: String) -> float:
	return rows.reduce(func(a,r): return a+r[key],0.)/maxi(1,rows.size())

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://anti-spam-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	group = option("group")
	d = g.duel
	# The keys of the phone, or with --pc those of the computer.
	d.sparse = 0 if flag("pc") else 1
	if group:
		d.begin(g,null)
		g.land.road.rehearse(g,"campioni")
		d.welcomed = true
		d.briefed = true
		for c in g.lands.CAMPS.size()+g.lands.LAIRS.size():
			for i in 10:
				g.lands.rests[g.lands.base(c)+i] = 9999.
		for v in g.vite.lands:
			for one in v.ROLL:
				v.clock.rests[v.first+one[0]] = 9999.
	else:
		g.land.road.rehearse(g,"banco")
	g.file = ""
	if not group: g.welcome()
	d.grown_to = 99
	var all := []
	var table := {}
	for id in option("only","guerriero,mago,negromante").split(","):
		for how in option("how","corre,vaga,fermo,ruota,pensa").split(","):
			var rows := []
			for i in int(option("seeds","4")):
				rows.append(fight(id,int(option("level","10")),how,i+1+int(option("from","0"))))
			all.append_array(rows)
			table[id+how] = rows
			print("%-11s %-6s vinti %2d/%d persi %2d  tempo %5.1f  danni %4.0f  cure %4.0f  toniche %.1f  interrotti %4.1f  passati %4.1f  sprecate %4.0f  non valide %5.1f/%5.1f  lanci persi %4.1f  in moto %3.0f%%  resta %s"%[id,how,rows.filter(func(r): return r.won).size(),rows.size(),rows.filter(func(r): return r.lost).size(),mean(rows,"time"),mean(rows,"hurt"),mean(rows,"healed"),mean(rows,"tonics"),mean(rows,"cuts"),mean(rows,"through"),mean(rows,"wasted"),mean(rows,"invalid"),mean(rows,"pressed"),mean(rows,"broken"),100.*mean(rows,"moved")/maxf(1.,mean(rows,"time")),str(rows[0].left)+" "+str(rows[0].foes)])
			if flag("by"):
				var sum := {}
				for r in rows:
					for k in r.by: sum[k] = roundi(sum.get(k,0)+r.by[k]/rows.size())
				print("        ferite: ",sum,"  rifiuti: ",rows[0].why)
	if option("json"):
		var out := FileAccess.open(option("json"),FileAccess.WRITE)
		out.store_string(JSON.stringify(all))
	var bad := verdict(table) if not flag("measure") else []
	for b in bad: print("FAIL ",b)
	if bad: push_error("%d wrong"%bad.size())
	g.free()
	if bad.is_empty(): print("PASS anti_spam")
	quit()

# Who presses at random wins at most by accident (a few fights a row: one or two
# lucky ones are noise), who thinks nearly always, who is learning more often
# than not.
func verdict(table: Dictionary) -> Array:
	var bad := []
	for id in table:
		var rows: Array = table[id]
		var part: float = rows.filter(func(r): return r.won).size()/float(maxi(1,rows.size()))
		if id.ends_with("pensa"):
			if part<.8: bad.append("%s wins only %d%%"%[id,roundi(part*100)])
		elif id.ends_with("impara"):
			if part<.5: bad.append("%s is out of reach of who learns: %d%%"%[id,roundi(part*100)])
		# With seven keys a sensible rotation is half the game: only measured.
		elif not id.ends_with("ruota") and part>.34: bad.append("%s wins %d%%"%[id,roundi(part*100)])
	return bad
