extends "res://tests/anti_spam.gd"

# The same encounter in four hands, for the three pilot classes: who does
# nothing, who presses at random, who plays with calm and makes mistakes, who
# answers each danger. It says how long, how much life, how many blows, and how
# long servants last. Nobody here drinks a tonic. A machine cannot say whether a
# fight is clear: only a person who plays it can (docs/COMBATTIMENTO.md).
#   -- --only=mago --hands=base,tattico --seeds=6 [--group=strada3] [--level=10] [--measure]
const HANDS := {
	# seconds to read a bar, seconds between presses, how often it interrupts,
	# defends, and presses something wrong
	"passivo":[0.,9.,0.,0.,0.],"casuale":[0.,.6,0.,0.,1.],"base":[1.1,1.4,.55,.45,.15],"tattico":[.5,.3,.95,.9,0.]}
const SAVES := {"guerriero":["parata","guardia"],"mago":["specchio"],"negromante":["cerchia","tributo"]}
var hand := ""
var coins := {}
var tell := {}
var before := {}
var born := {}
var last_blow := -1.

func note(id: String,x:=1.): tell[id] = tell.get(id,0.)+x

# One toss for each spell of theirs: whoever misses it does not try again.
func luck(f,what: int) -> bool:
	var id := "%d.%d.%d"%[f.key,f.blows,what]
	if not coins.has(id): coins[id] = rng.randf()<HANDS[hand][what]
	return coins[id]

func watch(clock: float):
	if not d.fighting: return
	note("sec",STEP)
	var all: Array = alive().filter(func(f): return d.engaged(g,f))
	if all.any(func(f): return f.wind>0. or f.swing>0.): note("pressed_for",STEP)
	note("melee",STEP*all.filter(func(f): return d.director.has(f) and not d.director.afar(f)).size())
	note("holders",STEP*d.director.holders.size())
	tell.most = maxi(tell.get("most",0),all.filter(func(f): return f.wind>0.).size())
	for f in all:
		var was: Array = before.get(f.key,[0.,0.])
		if f.beat>was[1]+.5 or f.wind>was[0]+.3:
			note("light_blows" if f.beat>was[1]+.5 else "great_blows")
			if last_blow>=0.: note("gaps"); note("gap",clock-last_blow)
			last_blow = clock
		before[f.key] = [f.wind,f.beat]
	var now := {}
	for m in g.craft.c.minions:
		now[m.n] = true
		if not born.has(m.n): born[m.n] = [clock,m.id]
	for n in born.keys():
		if not now.has(n):
			if born[n][1]=="s_guardiano": note("guard_falls"); note("guard_life",clock-born[n][0])
			born.erase(n)

func rotation_() -> int:
	var h = d.heart
	if g.path.vocation=="negromante":
		if not d.casting.is_empty(): return 0
		var id: String = h.missing()
		if id and h.can(id): return d.art_key(id,g)
		# The screen says it: keep what the Guardiano costs.
		if id=="guardiano" and d.energy<25.: return 0
		return KEY_J if h.can("assalto") else 0
	return super.rotation_()

func play(clock: float):
	var plan: Array = HANDS[hand]
	# Whom to strike: first who mends, then who casts. At random: the nearest.
	var best = null
	var most := -INF
	for f in alive():
		if f.get("alert")==false: continue
		var v: float = -gap(f)*.1
		if hand in ["base","tattico"]: v = {1:6.,2:4.}.get(f.duty,0.)-d.Rules.share(g,f)+(1.2 if f.actor.get_instance_id()==g.battle_bar.selected else 0.)-(7. if hand=="tattico" and d.Rules.held(f,"difeso")>0. else 0.)
		if v>most:
			most = v
			best = f
	for o in alive():
		if o.wind>0. and not seen_.has(o.key): seen_[o.key] = clock
		elif o.wind<=0.: seen_.erase(o.key)
	var song = null
	if g.parry_wait<=0. and plan[2]>0.:
		for o in alive():
			if o.singing() and not o.firm and o.weave in d.WORTH and gap(o)<=d.voice(g) and clock-seen_.get(o.key,clock)>plan[0] and luck(o,2): song = o
	if best==null: best = nearest()
	choose(song if song else best)
	var f = g.battle_bar.current()
	if not f:
		walk(goal_()-g.hero.position)
		return
	var to: Vector3 = f.actor.position-g.hero.position
	walk(to if (hand!="passivo" or not d.fighting) and d.casting.is_empty() and (to.length()>d.reach(g,f)-.4 or not d.sight(g,g.hero.position,f.actor.position)) else Vector3.ZERO)
	if hand=="passivo": return
	# A defence is pressed when it is time, not at the next turn of the hand.
	var id: String = "" if not d.advised else (d.row(g,d.advised)[0] if d.rowed(g,d.advised) else "")
	if id in SAVES[g.path.vocation]:
		var from = d.heart.coming(3.)
		if (from==null or luck(from,3)) and clock-last>.25 and d.check(g,d.advised)=="":
			last = clock
			press(d.advised)
			return
	if clock-last<=plan[1]: return
	if song:
		last = clock
		press(KEY_V)
		return
	if rng.randf()<plan[4]:
		last = clock
		var key: int = any_key()
		if key!=KEY_H: press(key)
		return
	var key: int = d.advised if hand=="tattico" and not id in SAVES[g.path.vocation] else 0
	if key in [KEY_V,KEY_H] or not key or d.check(g,key)!="": key = rotation_()
	if key and d.check(g,key)=="":
		last = clock
		press(key)

func spam(clock: float,how: String):
	hand = how
	watch(clock)
	play(clock)

func fight(id: String,level: int,how: String,seed_: int) -> Dictionary:
	hand = how
	coins = {}
	before = {}
	born = {}
	last_blow = -1.
	return super.fight(id,level,how,seed_)

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://four-hands-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	group = option("group")
	d = g.duel
	d.sparse = 0
	if group:
		d.begin(g,null)
		g.land.road.rehearse(g,"campioni")
		d.welcomed = true
		d.briefed = true
		for c in g.lands.CAMPS.size()+g.lands.LAIRS.size():
			for i in 10: g.lands.rests[g.lands.base(c)+i] = 9999.
		for v in g.vite.lands:
			for one in v.ROLL: v.clock.rests[v.first+one[0]] = 9999.
	else:
		g.land.road.rehearse(g,"banco")
	g.file = ""
	if not group: g.welcome()
	d.grown_to = 99
	var bad := []
	var all := []
	for id in option("only","guerriero,mago,negromante").split(","):
		var table := {}
		for how in option("hands","passivo,casuale,base,tattico").split(","):
			tell = {}
			var rows := []
			for i in int(option("seeds","4")): rows.append(fight(id,int(option("level","10")),how,i+1+int(option("from","0"))))
			var n := float(rows.size())
			var t := {"won":rows.filter(func(r): return r.won).size()/n,"time":mean(rows,"time"),"hurt":mean(rows,"hurt"),"net":mean(rows,"hurt")-mean(rows,"healed"),"light":60.*mean(rows,"light")/maxf(1.,mean(rows,"time")),"prepared":mean(rows,"prepared"),"steady":mean(rows,"steady"),"healed":mean(rows,"healed"),"avoided":mean(rows,"avoided"),"cuts":mean(rows,"cuts"),"through":mean(rows,"through"),"invalid":mean(rows,"invalid"),"pressed":mean(rows,"pressed"),"wasted":mean(rows,"wasted"),"lost":mean(rows,"lost"),"raised":mean(rows,"raised")}
			for k in tell: t["_"+k] = tell[k]
			table[how] = t
			all.append({"class":id,"hand":how,"group":group,"level":option("level","10"),"n":n,"t":t})
			print("%-10s %-8s vinte %3.0f%%  %5.1f s  feriti %4.0f netti %4.0f  leggeri/min %4.1f preparati %4.0f evitati %4.0f cure %3.0f  interrotti %.1f passati %.1f  a vuoto %4.1f/%4.1f sprecate %4.0f | colpi nemici ogni %.1f s (leggeri %.1f, preparati %.1f) sotto pressione %2.0f%% insieme %d in mischia %.2f | persi %.1f evocati %.1f Guardiano %.0f s"%[id,how,100*t.won,t.time,t.hurt,t.net,t.light,t.prepared,t.avoided,t.healed,t.cuts,t.through,t.invalid,t.pressed,t.wasted,
				tell.get("gap",0.)/maxf(1.,tell.get("gaps",0.)),tell.get("light_blows",0.)/n,tell.get("great_blows",0.)/n,100.*tell.get("pressed_for",0.)/maxf(1.,tell.get("sec",1.)),tell.get("most",0),tell.get("melee",0.)/maxf(1.,tell.get("sec",1.)),t.lost,t.raised,tell.guard_life/tell.guard_falls if tell.has("guard_falls") else 0.])
		bad.append_array(judge(id,table))
	if option("json"):
		var out := FileAccess.open(option("json"),FileAccess.WRITE)
		out.store_string(JSON.stringify(all))
	if flag("measure"): bad = []
	for b in bad: print("FAIL ",b)
	if bad: push_error("%d wrong"%bad.size())
	g.free()
	if bad.is_empty(): print("PASS four_hands")
	quit()

# What must stay true whatever number is changed.
func judge(id: String,t: Dictionary) -> Array:
	var bad := []
	for how in t:
		if t[how].get("_most",0)>1: bad.append("%s %s: due colpi preparati insieme"%[id,how])
		if t[how].get("_melee",0.)>t[how].get("_sec",1.)*1.001: bad.append("%s %s: due premono in mischia"%[id,how])
	if t.has("passivo") and t.passivo.won>0.: bad.append(id+": chi non fa nulla vince")
	if t.has("base") and t.base.won<.75: bad.append(id+": chi gioca con calma perde troppo")
	if t.has("tattico") and t.tattico.won<1.: bad.append(id+": chi risponde a tutto non vince sempre")
	if t.has("base") and t.has("tattico") and t.tattico.net>t.base.net+4.: bad.append(id+": pensare non rende")
	if t.has("casuale") and t.has("base") and t.casuale.won>=t.base.won and t.casuale.net<t.base.net: bad.append(id+": premere a caso rende di più")
	return bad
