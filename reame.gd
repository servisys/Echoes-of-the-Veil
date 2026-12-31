extends RefCounted

# A land far from the road, with its story in five steps, three trials in any
# order, a last fight, three endings that change the sky, errands, camps,
# towers and chests. nevi.gd and palude.gd extend it with the rules of their
# own; words and lists are in nevi_testi.gd and palude_testi.gd. It answers to
# the same questions as alba.gd, so the rest of the game treats them alike.
const Ground = preload("res://reame_terra.gd")
const Scene = preload("res://reame_scena.gd")
const Look = preload("res://champion.gd")
const Omen = preload("res://omen.gd")
const Ranks = preload("res://ranks.gd")
const Foley = preload("res://foley.gd")
const Combat = preload("res://combat_guide.gd")
const NEAR := 64.
const FORGET := 84.
# Seconds before a camp is taken again, the least and the most, and for who
# leads one. Nobody comes back in sight.
const RESTS := [900.,1800.]
const LONG_REST := 2700.
const SIGHT := 48.
enum {CALL,MEET,TRIALS,DUEL,CHOICE,DONE}
# What "tracked" says for the story; an errand is its own number.
const MAIN := 90
# Keys of the enemies, from "first": camps, those of a trial, the last one.
const WAVES := 100
const BOSS := 140
const LAST := 149
# Said by each land.
var index := 0
var id := ""
# The name of its lines in the diary.
var tag := ""
var zone := ""
var first := 0
var T
var C := Vector3.ZERO
var landing := Vector3.ZERO
# Where one boards on this side, the way out and the way in.
var gate := Vector3.ZERO
var outward := []
var inward := []
var sites := []
var arena := Vector2.ZERO
var camps := []
var chiefs := []
# The save.
var step := CALL
var nails := 0
var ending := 0
# 0 unknown, 1 taken, 2 done and not yet told, 3 closed.
var tasks := []
# Bits of what was found, or how far a row has come. And how it was closed.
var marks := []
var answers := []
var lit := 0
var opened := 0
var tracked := -1
var spoken := false
# The rest is of the moment.
var scene
var terra
var todo := []
var plan := []
var every := false
var inside := false
var clock := 0.
var rests := {}
var people := []
var plates := []
var bruise := 0.
# How thick the mist of the moment is.
var veil := 0.
# An errand against time, or a watch to keep: seconds gone, -1 for none.
var lap := -1.
var waves := 0

# ------------------------------------------------ what each land adds

func make_scene():
	return null

func make_foe(_land,_key: int,_sort: int,_at: Vector3):
	return null

func trial_verb(_g) -> String:
	return ""

func trial_act(_g):
	pass

func trial_tick(_g,_dt: float):
	pass

func trial_target(_g,goal: Vector3) -> Vector3:
	return goal

func trial_guide(_g,_q,_which: int,_goal: Vector3) -> String:
	return ""

func trial_dress():
	pass

# Put back what was half done when one leaves or falls.
func trial_reset(_g):
	pass

func boss_sort() -> int:
	return 0

func fight(_g,_dt: float,_foe,_here: Vector2):
	pass

func fell_common(_g,_key: int,_foe,_at: Vector3) -> bool:
	return false

func weather(_g,_dt: float):
	pass

func moments(_g,_dt: float):
	pass

# ------------------------------------------------------------- the save

const KEPT := ["step","nails","ending","tasks","marks","answers","lit","opened","tracked","spoken"]

func empty_lists():
	tag = id.capitalize()
	tasks.resize(T.ERRANDS.size())
	marks.resize(tasks.size())
	answers.resize(tasks.size())
	for l in [tasks,marks,answers]:
		l.fill(0)

func store(data):
	for key in KEPT:
		data.set_value(id,key,get(key))
	data.set_value(id,"rests",written(rests))

# Who has fallen and for how long, as a character on a file may hold it.
static func written(from: Dictionary) -> Dictionary:
	var out := {}
	for key in from:
		if from[key]>0.:
			out[str(key)] = snappedf(from[key],.01)
	return out

static func reread(from,low: int,high: int) -> Dictionary:
	var out := {}
	if from is Dictionary:
		for key in from:
			var n := str(key).to_int()
			if n>=low and n<=high and from[key] is float and is_finite(from[key]):
				out[n] = clampf(from[key],0.,LONG_REST)
	return out

func whole(data,key: String,most: int) -> int:
	var n = data.get_value(id,key,0)
	return clampi(n,0,most) if n is int else 0

func listed(data,key: String,most: int) -> Array:
	var out := []
	var from = data.get_value(id,key,[])
	for i in T.ERRANDS.size():
		out.append(clampi(from[i],0,most) if from is Array and i<from.size() and from[i] is int else 0)
	return out

func restore(data):
	step = whole(data,"step",DONE)
	rests = reread(data.get_value(id,"rests",{}),first,first+LAST)
	nails = whole(data,"nails",7) if step>=TRIALS else 0
	if step>TRIALS:
		nails = 7
	elif nails==7:
		step = DUEL
	ending = whole(data,"ending",3) if step==DONE else 0
	if step==DONE and not ending:
		step = CHOICE
	tasks = listed(data,"tasks",3)
	marks = listed(data,"marks",63)
	answers = listed(data,"answers",2)
	for i in tasks.size():
		var need := full(i)
		if tasks[i]==0:
			marks[i] = 0
		elif tasks[i]>1:
			marks[i] = need
		elif T.ERRANDS[i].kind in ["gather","hunt"]:
			marks[i] &= need
			if marks[i]==need:
				tasks[i] = 2
		else:
			marks[i] = mini(marks[i],need-1) if T.ERRANDS[i].kind=="seek" else 0
		answers[i] = clampi(answers[i],1,2) if tasks[i]==3 and T.ERRANDS[i].has("ends") else 0
	lit = whole(data,"lit",(1<<T.TOWERS.size())-1)
	opened = whole(data,"opened",(1<<T.HOARDS.size())-1)
	var said = data.get_value(id,"spoken",false)
	spoken = said is bool and said
	var t = data.get_value(id,"tracked",-1)
	tracked = t if t is int and (t==MAIN and step<DONE or t>=0 and t<tasks.size() and tasks[t] in [1,2]) else -1

# What "marks" holds when an errand is done.
func full(i: int) -> int:
	var e: Dictionary = T.ERRANDS[i]
	match e.kind:
		"gather":
			return (1<<e.points.size())-1
		"hunt":
			return (1<<e.camps.size())-1
		"seek":
			return e.points.size()
	return 1

# ------------------------------------------------------------- the place

func within(at: Vector3) -> bool:
	return Ground.which(at)==index

func built() -> bool:
	return terra!=null and todo.is_empty()

func open(g) -> bool:
	return g.stage>=3 and not g.party and g.land.road.tower.ending!=0 and g.isle.open(g)

func plant(land,wilds,grain):
	plan = [land,wilds,grain]

func prepare(pieces:=100000):
	if not scene:
		scene = make_scene()
		todo = scene.steps(plan[0],plan[1],plan[2])
		terra = scene.terra
		plan[0].terra.beyond[int((plan[0].terra.DAWN-C.z)/600.)] = terra
		scene.stage.hide()
		var away: Dictionary = plan[0].open.AWAY
		if away.has(id):
			var stand = away[id][1].new()
			plan[0].open.vite[id] = stand
			todo += stand.pieces(scene,away[id][0].new())
		for kind in T.BODIES:
			todo.append(func():
				Look.read(kind)
				Look.surface(kind))
		for i in T.FOLK.size():
			todo.append(populate.bind(plan[0],i))
	while todo and pieces>0:
		todo.pop_front().call()
		pieces -= 1

func hold(before: Vector3,target: Vector3) -> Vector3:
	return terra.hold(before,target) if terra else target

func spot(p: Vector2) -> Vector3:
	# Before the land is built its ground is taken as level.
	return terra.spot(p) if terra else C+Vector3(p.x,0,p.y)

# The hero from the middle of the land.
func from_middle(g) -> Vector2:
	return Vector2(g.hero.position.x-C.x,g.hero.position.z-C.z)

func refuge(at: Vector3) -> Vector3:
	var best := landing
	var least := landing.distance_to(at)
	for i in T.TOWERS.size():
		var p := spot(T.TOWERS[i][0]+Vector2(0,3.4))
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

# ------------------------------------------------------------ the journey

func quay(g) -> Vector3:
	return gate if gate else g.isle.BOAT

func vessel(g) -> Node3D:
	return g.isle.skiff

func moor(g):
	g.isle.moor()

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

func clear(g):
	for key in g.foes.keys():
		if key>=first and key<=first+LAST:
			g.land.road.remove(g,key)
	lap = -1.
	waves = 0
	trial_reset(g)
	if scene and built():
		dress(g)

func fallback(g):
	clear(g)

# ------------------------------------------------------------- fighting

func add(g,key: int,sort: int,at: Vector3,awake:=false):
	var p: Vector3 = hold(at,at)
	var foe = make_foe(g.land,key,sort,p)
	g.foes[key] = foe
	Ranks.fit(g,foe,zone)
	if awake:
		foe.alert = true
		foe.rising = 1.
		g.impact.sparks(g.land,p+Vector3.UP*.4,Color(T.SPARK))
	return foe

func ring_of(g,many: int,base: int,sorts: Array,middle: Vector2,radius: float,turn:=0.):
	for i in many:
		var a := i*TAU/many+turn
		add(g,first+base+i,sorts[i%sorts.size()],spot(middle+Vector2(sin(a),cos(a))*radius),true)

func drop(g,from: int,to: int):
	for key in g.foes.keys():
		if key>=first+from and key<first+to:
			g.impact.sparks(g.land,g.foes[key].actor.position+Vector3.UP,Color(T.SPARK))
			g.land.road.remove(g,key)

func settle_camps(g):
	var here := from_middle(g)
	var came := false
	for c in camps.size():
		var gap := here.distance_to(camps[c][0])
		if gap>FORGET+20.:
			continue
		for i in camps[c][1].size():
			var key: int = first+c*10+i
			if g.foes.has(key):
				if gap>FORGET and not g.foes[key].alert:
					g.land.road.remove(g,key)
			elif not came and gap<NEAR and rests.get(key,0.)<=0. and wakes(c,i) and not taken(g,c) and (gap>SIGHT or gap>13. and g.viva.landing>0. or not rests.has(key)):
				rests.erase(key)
				came = true
				var turn: float = i*TAU/camps[c][1].size()+c
				add(g,key,camps[c][1][i],spot(camps[c][0]+Vector2(sin(turn),cos(turn))*2.8))

# A living land may have put somebody else there.
func taken(g,c: int) -> bool:
	var life = g.vite.called(id)
	return life!=null and life.holds_camp(c)

# Whether one of a camp is still about: an ending may have changed that.
func wakes(_c: int,_i: int) -> bool:
	return true

func fell(g,key: int,foe) -> bool:
	if key<first or key>first+LAST:
		return false
	var at: Vector3 = foe.actor.position
	if key==first+BOSS:
		yield_(g,at)
	elif not fell_common(g,key,foe,at):
		rest(g,key,foe,at)
	return true

func rest(g,key: int,foe,at: Vector3):
	rests[key] = LONG_REST if foe.chief() else randf_range(RESTS[0],RESTS[1])
	if foe.chief():
		g.path.renown += 1
		g.say(foe.title+" non si rialza   •   Fama +1")
		g.loot.spoils(g,g.loot.CHOSEN,at,14+randi()%6,g.loot.SOME,[],[0,1,2])
		for i in tasks.size():
			if T.ERRANDS[i].kind=="hunt":
				var k: int = T.ERRANDS[i].camps.find((key-first)/10)
				if k>=0:
					gather(g,i,k,foe.title+" è caduto")
	elif key<first+WAVES:
		g.loot.spoils(g,g.loot.COMMON,at,0 if randf()<.5 else 1+randi()%3,g.loot.SCANT)

# A wound that the place deals, never the last one.
func hurt(g,damage: int,from: Vector3,why: String) -> bool:
	if g.guard>0. or bruise>0.:
		return false
	bruise = 1.4
	g.health = maxi(1,g.health-g.arts.ward(damage))
	g.hero.recoil = .4
	g.ride.fall(g)
	g.heft.wound(g,from)
	g.skin.wound = 1.
	g.impact.play(g.land,1)
	g.say(why)
	return true

# ------------------------------------------------------------- every frame

func tick(g,dt: float):
	if not built() and (g.ride.mode==g.ride.BOAT and g.ride.realm==self or within(g.hero.position)):
		# One piece every other frame while the journey lasts.
		every = not every
		prepare(100000 if within(g.hero.position) else int(every))
	var now: bool = within(g.hero.position) and not g.descent.level
	if now and not built():
		prepare()
	if now!=inside:
		inside = now
		show(g)
	for key in rests:
		rests[key] -= dt
	if not inside:
		return
	clock += dt
	air(g)
	weather(g,dt)
	attend(g,dt)
	moments(g,dt)
	if g.spirit:
		return
	bruise = maxf(0.,bruise-dt)
	if g.ride.passive():
		return
	settle_camps(g)
	trial_tick(g,dt)
	duel(g,dt)
	errand_tick(g,dt)

func bits(n: int) -> int:
	var sum := 0
	while n:
		sum += n&1
		n >>= 1
	return sum

func nail(g,i: int):
	if nails&(1<<i):
		return
	nails |= 1<<i
	g.path.renown += 2
	g.heal(40)
	Foley.play(g.land,"bell",1.,[.9,.75,.6][i])
	g.impact.play(g.land,2)
	g.say(T.FREED[i]+"   •   Fama +2")
	if nails==7:
		step = DUEL
		g.say(T.ALL_FREED+"   •   Fama +2")
	refresh(g)
	g.save.call_deferred()

func duel(g,dt: float):
	if step!=DUEL:
		return
	var here := from_middle(g)
	var gap := here.distance_to(arena)
	if not g.foes.has(first+BOSS):
		if gap<13. and spoken:
			var foe = add(g,first+BOSS,boss_sort(),spot(arena+Vector2(0,-5)),true)
			foe.wait = 1.8
			Foley.play(g.land,"bell",0.,.4)
			g.say(T.DARE)
			started(g)
		elif gap<13. and not g.panel:
			spoken = true
			g.land.road.sheet(g,T.BOSS_HEAD,T.BOSS_WORDS,[["Preparati",g.close]])
		return
	var foe = g.foes[first+BOSS]
	if not foe.alert:
		foe.called = false
		started(g)
		return
	fight(g,dt,foe,here)

# The last fight begins, or begins again.
func started(_g):
	pass

func yield_(g,at: Vector3):
	step = CHOICE
	started(g)
	g.path.renown += 6
	g.heal(100)
	g.loot.spoils(g,g.loot.BOSS,at,60,1.,T.SPOILS)
	Foley.play(g.land,"bell",3.,.6)
	g.impact.play(g.land,3)
	drop(g,WAVES,BOSS)
	g.say(T.BEATEN+"   •   Fama +6")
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
	g.land.road.sheet(g,T.CHOICES[i][1],T.CHOICES[i][2]+"\n\nFama +5   •   "+T.RELICS[ending],[["Continua",g.close]])

func bonus(key: String) -> int:
	return T.GIFTS[ending].get(key,0)

# ------------------------------------------------------------- the errands

func home(i: int) -> Vector3:
	if i<tasks.size() and T.ERRANDS[i].get("moves",false) and tasks[i]==1:
		return spot(T.ERRANDS[i].points[mini(marks[i],full(i)-1)])
	return spot(T.FOLK[i][2])

# One of the things that an errand asks for.
func gather(g,i: int,k: int,text: String):
	if tasks[i]!=1 or marks[i]&(1<<k):
		return
	marks[i] |= 1<<k
	if marks[i]==full(i):
		complete(g,i)
	else:
		g.say("%s   •   %d di %d"%[text,bits(marks[i]),bits(full(i))])
		refresh(g)

func complete(g,i: int):
	if tasks[i]!=1:
		return
	tasks[i] = 2
	marks[i] = full(i)
	Foley.play(g.land,"bell",-7.,1.1)
	g.say(T.ERRANDS[i].task+" • Fatto. Torna da "+T.FOLK[i][0])
	refresh(g)
	g.save.call_deferred()

# The thing within reach: errand and number, or nothing.
func thing(g) -> Array:
	for i in tasks.size():
		var e: Dictionary = T.ERRANDS[i]
		if tasks[i]!=1 or e.get("moves",false):
			continue
		if e.kind=="gather":
			for k in e.points.size():
				if not marks[i]&(1<<k) and g.near(spot(e.points[k]),2.4):
					return [i,k]
		elif e.kind=="seek":
			if g.near(spot(e.points[mini(marks[i],e.points.size()-1)]),2.4):
				return [i,marks[i]]
		elif e.kind=="watch" and lap<0. and g.near(spot(e.points[0]),2.8):
			return [i,0]
	return []

func use(g,i: int,k: int):
	var e: Dictionary = T.ERRANDS[i]
	Foley.play(g.land,e.get("sound","cloth"),-3.)
	g.impact.sparks(g.land,g.hero.position+Vector3.UP,Color(T.SPARK))
	match e.kind:
		"gather":
			gather(g,i,k,e.words)
			if e.has("trap") and tasks[i]==1:
				ring_of(g,2,WAVES+20,e.trap,e.points[k],6.,k)
		"seek":
			advance(g,i)
			if tasks[i]==1:
				g.save()
		"watch":
			lap = 0.
			waves = 0
			g.say(e.begin)
	if e.has("sheets"):
		var page: Array = e.sheets[k]
		g.land.road.sheet(g,page[0],page[1],[["Riprendi il cammino",g.close]])

func advance(g,i: int):
	marks[i] += 1
	if marks[i]>=full(i):
		complete(g,i)
	else:
		refresh(g)
		if not T.ERRANDS[i].has("sheets"):
			g.say(T.ERRANDS[i].clues[marks[i]])

func errand_tick(g,dt: float):
	for i in tasks.size():
		var e: Dictionary = T.ERRANDS[i]
		if tasks[i]!=1 or e.kind not in ["timed","watch"]:
			continue
		if e.kind=="timed":
			race(g,dt,i,e)
		elif lap>=0. and (tracked==i or lap>0.) and from_middle(g).distance_to(e.points[0])<60.:
			vigil(g,dt,i,e)

func race(g,dt: float,i: int,e: Dictionary):
	if lap>=0. and marks[i]>0:
		lap += dt
		if lap>e.lap:
			lap = -1.
			marks[i] = 0
			Foley.play(g.land,"cloth",-2.,.6)
			g.say(e.late)
			dress(g)
			return
	if e.get("horse",false) and g.ride.mode!=g.ride.HORSE or not g.near(spot(e.points[marks[i]]),5.):
		return
	marks[i] += 1
	Foley.play(g.land,"gush",-8.,1.4)
	if marks[i]==1:
		lap = 0.
		g.say(e.begin)
	elif marks[i]==e.points.size():
		lap = -1.
		complete(g,i)
	dress(g)

func vigil(g,dt: float,i: int,e: Dictionary):
	lap += dt
	if from_middle(g).distance_to(e.points[0])>e.ring+2.5:
		lap = -1.
		waves = 0
		drop(g,WAVES+20,BOSS)
		g.say(e.late)
		return
	if waves<e.waves.size() and lap>1.5+waves*(e.lap-6.)/e.waves.size():
		ring_of(g,e.waves[waves].size(),WAVES+20+waves*5,e.waves[waves],e.points[0],e.ring-1.,waves*1.1)
		waves += 1
	if lap>=e.lap:
		lap = -1.
		waves = 0
		drop(g,WAVES+20,BOSS)
		complete(g,i)

# ------------------------------------------------------------- talking

func person(g) -> int:
	for i in people.size():
		if people[i].visible and g.near(people[i].position,2.8):
			return i
	return -1

func elder() -> int:
	return tasks.size()

func fallen() -> int:
	return tasks.size()+1

func tower(g) -> int:
	for i in T.TOWERS.size():
		if not lit&(1<<i) and g.near(spot(T.TOWERS[i][0]),3.7):
			return i
	return -1

func chest(g) -> int:
	for i in scene.chests.size():
		if not opened&(1<<i) and g.near(scene.chests[i][2],2.2):
			return i
	return -1

func verb(g) -> String:
	if g.spirit or g.party or g.descent.level:
		return ""
	if gate and not within(g.hero.position):
		return T.BOARD if open(g) and not g.ride.passive() and g.near(gate,2.6) else ""
	if not within(g.hero.position) or not built() or g.ride.passive():
		return ""
	if g.near(landing,2.6):
		return "Torna"
	var who := person(g)
	if who==elder():
		return "Parla"
	if who==fallen():
		return "Avvicinati" if step==CHOICE else "Parla"
	var what := thing(g)
	if what:
		return T.ERRANDS[what[0]].verb
	if who>=0:
		return "Trovata" if T.ERRANDS[who].get("moves",false) and tasks[who]==1 else "Parla"
	if step==TRIALS and trial_verb(g):
		return trial_verb(g)
	if step==DUEL and trial_verb(g):
		return trial_verb(g)
	if chest(g)>=0:
		return "Apri"
	if tower(g)>=0:
		return "Accendi"
	return ""

func interact(g,alt: bool) -> bool:
	if alt or verb(g)=="":
		return false
	if not within(g.hero.position):
		board(g)
		return true
	var who := person(g)
	var what := thing(g)
	if g.near(landing,2.6):
		sail(g,false)
	elif who==elder():
		wise(g)
	elif who==fallen():
		if step==CHOICE:
			g.land.road.sheet(g,T.BOSS_HEAD,T.KNEELING,range(3).map(func(k): return [T.CHOICES[k][0],decide.bind(g,k)]))
		else:
			g.say(T.FALLEN_LATER[ending])
	elif what:
		use(g,what[0],what[1])
	elif who>=0:
		talk(g,who)
	elif step in [TRIALS,DUEL] and trial_verb(g):
		trial_act(g)
	elif chest(g)>=0:
		unlock(g,chest(g))
	else:
		kindle(g,tower(g))
	return true

func board(g):
	g.land.road.sheet(g,T.BOARD_HEAD,T.BOARD_WORDS[int(step>CALL)],[[T.BOARD_YES,sail.bind(g,true)],["Non ora",g.close]])

func wise(g):
	var head: String = T.FOLK[elder()][0].to_upper()+"   •   "+T.FOLK[elder()][1]
	var leave := ["Riprendi il cammino",g.close]
	if step==MEET:
		g.land.road.sheet(g,head,T.WISE[0],[[T.WISE_ASK,func():
			step = TRIALS
			finish(g)
			g.land.road.sheet(g,head,T.WISE[1],[[T.WISE_YES,g.close]])],leave])
		return
	g.health = 100
	g.land.road.sheet(g,head,T.WISE_AFTER[ending] if ending else T.WISE_STEPS[step-TRIALS],[leave])

func talk(g,i: int):
	var e: Dictionary = T.ERRANDS[i]
	var head: String = T.FOLK[i][0].to_upper()+"   •   "+T.FOLK[i][1]
	var leave := ["Riprendi il cammino",g.close]
	match tasks[i]:
		0:
			g.land.road.sheet(g,head,e.ask,[[e.yes,take.bind(g,i)],leave])
		1:
			if e.get("moves",false):
				Foley.play(g.land,"yelp",-14.,1.9)
				g.impact.sparks(g.land,people[i].position+Vector3.UP,Color(T.SPARK))
				advance(g,i)
				if tasks[i]==1:
					finish(g)
			else:
				g.land.road.sheet(g,head,e.wait,[["Vado",g.close],["Lascia l’incarico",abandon.bind(g,i)]])
		2:
			if e.has("ends"):
				g.land.road.sheet(g,head,e.thanks,range(2).map(func(k): return [e.ends[k][0],answer.bind(g,i,k)]))
			else:
				close_(g,i,head,e.thanks)
		3:
			g.health = 100
			g.say(T.FOLK[i][0]+" • "+(e.later[answers[i]-1] if e.later is Array else e.later))

func answer(g,i: int,k: int):
	answers[i] = k+1
	close_(g,i,T.FOLK[i][0].to_upper(),T.ERRANDS[i].ends[k][1])

func close_(g,i: int,head: String,words: String):
	tasks[i] = 3
	if tracked==i:
		tracked = -1
	g.path.renown += 2
	g.satchel.coins = mini(9999,g.satchel.coins+60)
	g.satchel.tonics = mini(9,g.satchel.tonics+1)
	g.health = 100
	Foley.play(g.land,"coins",-6.)
	finish(g)
	g.land.road.sheet(g,head,words+"\n\nFama +2   •   60 corone   •   Un tonico",[["Riprendi il cammino",g.close]])

func take(g,i: int):
	var e: Dictionary = T.ERRANDS[i]
	tasks[i] = 1
	marks[i] = 0
	lap = -1.
	waves = 0
	if e.kind=="hunt":
		for c in e.camps:
			rests.erase(first+c*10)
	if tracked!=i:
		track(g,i)
	else:
		finish(g)
	Foley.play(g.land,"page",-5.)
	g.say("Incarico • "+e.task)
	if e.kind=="seek":
		g.land.road.sheet(g,T.FOLK[i][0].to_upper(),e.clues[0],[["Vado",g.close]])

func abandon(g,i: int):
	tasks[i] = 0
	marks[i] = 0
	if tracked==i:
		tracked = -1
	lap = -1.
	waves = 0
	drop(g,WAVES+20,BOSS)
	finish(g)

func kindle(g,i: int):
	lit |= 1<<i
	g.path.renown += 1
	var p := spot(T.TOWERS[i][0])
	g.atlas.reveal(p,72.)
	Foley.play(g.land,"gush",-3.,.6)
	Foley.play(g.land,"bell",-6.,.8)
	for k in 4:
		g.impact.sparks(g.land,p+Vector3.UP*(4.4+k*.5),Color("ffb45a"))
	if lit==(1<<T.TOWERS.size())-1:
		g.path.renown += 3
		g.say("Tutte le vedette sono accese   •   Fama +4")
	else:
		g.say(T.TOWERS[i][1]+" • Mappa rivelata   •   Fama +1")
	refresh(g)

func unlock(g,i: int):
	opened |= 1<<i
	Foley.play(g.land,"open",-2.)
	var coins := 32+3*i
	g.satchel.coins = mini(9999,g.satchel.coins+coins)
	var more := ""
	if i%2:
		var what: int = g.loot.choose(g.loot.CHOSEN)
		more = "   •   %s"%g.loot.FINDS[what][0]
		g.loot.gain(g,what)
	elif g.satchel.tonics<9:
		g.satchel.tonics += 1
		more = "   •   Un tonico"
	g.say("Forziere • +%d corone%s"%[coins,more])
	refresh(g)

# ------------------------------------------------------------- guidance

func guiding(g) -> bool:
	if g.spirit or g.descent.level or g.raid.on() or not open(g):
		return false
	return within(g.hero.position) or tracked>=0

func nearest(g,points: Array,done: int) -> Vector3:
	var best := INF
	var goal := landing
	for k in points.size():
		var gap: float = points[k].distance_to(g.hero.position)
		if not done&(1<<k) and gap<best:
			best = gap
			goal = points[k]
	return goal

func target(g) -> Vector3:
	var here: Vector3 = g.hero.position
	if not within(here) or not built():
		var away = g.land.abroad(here)
		if away:
			return away.home_dock()
		return g.isle.LAND if g.isle.within(here) else quay(g)
	return aim(g,tracked)

# Where an errand takes place, wherever the hero is: the map asks as well. Below
# zero, or MAIN, is the story of the land.
func aim(g,i: int) -> Vector3:
	if i>=0 and i<tasks.size():
		var e: Dictionary = T.ERRANDS[i]
		if tasks[i]==2:
			return people[i].position if i<people.size() else spot(T.FOLK[i][2])
		match e.kind:
			"gather":
				return nearest(g,e.points.map(spot),marks[i])
			"hunt":
				return nearest(g,e.camps.map(func(c): return g.foes[first+c*10].actor.position if g.foes.has(first+c*10) else spot(camps[c][0])),marks[i])
			"seek":
				return spot(e.area[mini(marks[i],e.area.size()-1)])
			"timed":
				return spot(e.points[mini(marks[i],e.points.size()-1)])
		return spot(e.points[0])
	match step:
		MEET:
			return spot(T.FOLK[elder()][2])
		TRIALS:
			return trial_target(g,nearest(g,sites.map(spot),nails))
		DUEL:
			return trial_target(g,g.foes[first+BOSS].actor.position if g.foes.has(first+BOSS) else spot(arena))
		CHOICE:
			return spot(T.FOLK[fallen()][2])
	return landing

# Where one leaves from.
func home_dock() -> Vector3:
	return landing

func guide(g,q):
	var goal := target(g)
	if not within(g.hero.position):
		if g.isle.within(g.hero.position) or g.land.abroad(g.hero.position):
			return q.step(g,T.TITLE,goal,2.2,"Raggiungi il molo","F Torna a valle",[KEY_E],"Prima si torna sulla riva di Mira.")
		return q.step(g,T.TITLE,goal,2.4,T.WAY[0],T.WAY[1],[KEY_E],T.WAY[2])
	if tracked>=0 and tracked<tasks.size():
		return errand(g,q,goal)
	match step:
		MEET:
			return q.step(g,T.CHAPTER,goal,2.8,"Segui la strada fino al paese","F Parla a "+T.FOLK[elder()][0],[KEY_E],T.MEET_HELP)
		TRIALS:
			return trial(g,q,goal)
		DUEL:
			return Combat.describe(q,g,T.ARENA,goal,T.ARENA_WAY,T.ARENA_HELP)
		CHOICE:
			return q.step(g,T.CHAPTER,goal,3.,T.CHOICE_WAY,"F Decidi",[KEY_E],"La scelta è per sempre: cambia il cielo di questa terra e ti lascia un dono.")
	return q.step(g,T.TITLE,landing,2.6,T.BACK_WAY if tasks.all(func(t): return t==3) else T.BACK_WAY+" • In paese c’è ancora da fare","F Torna a valle",[KEY_E],T.CHOICES[ending-1][3]+". "+T.RELICS[ending]+".")

func trial(g,q,goal: Vector3) -> String:
	var which := -1
	for i in 3:
		if not nails&(1<<i) and from_middle(g).distance_to(sites[i])<T.SITE_REACH[i]:
			which = i
	if which>=0:
		return trial_guide(g,q,which,goal)
	var head: String = T.CHAPTER+" • %d/3"%bits(nails)
	if Combat.focus(g):
		return Combat.describe(q,g,head,goal,"",T.FOE_HELP)
	var at: int = sites.map(spot).find(goal)
	return q.step(g,head,goal,3.,"Raggiungi: "+T.PLACES[at] if at>=0 else "Raggiungi il posto più vicino","",[],T.TRIALS_HELP)

func errand(g,q,goal: Vector3) -> String:
	var i := tracked
	var e: Dictionary = T.ERRANDS[i]
	var who: String = T.FOLK[i][0]
	var help: String = e.hint+" Per abbandonarlo, apri il Diario."
	if tasks[i]==2:
		return q.step(g,e.task,goal,2.8,"Torna da "+who,"F Parla a "+who,[KEY_E],"Hai fatto quello che serviva. Torna a raccontarlo.")
	if e.kind!="watch" and Combat.focus(g):
		return Combat.describe(q,g,e.task,goal,"Prima difenditi",help)
	match e.kind:
		"gather":
			return q.step(g,"%s • %d/%d"%[e.task,bits(marks[i]),e.points.size()],goal,2.4,e.go,"F "+e.verb,[KEY_E],help)
		"hunt":
			return q.step(g,"%s • %d/%d"%[e.task,bits(marks[i]),e.camps.size()],goal,5.,e.go,"Abbattilo",[],help)
		"seek":
			return q.step(g,"%s • %d/%d"%[e.task,marks[i],e.points.size()],goal,0.,e.near[mini(marks[i],e.near.size()-1)],"",[],e.clues[mini(marks[i],e.clues.size()-1)])
		"timed":
			return q.step(g,e.task+(" • %d s"%ceili(e.lap-lap) if lap>=0. else ""),goal,0.,e.go+" • %d di %d"%[marks[i]+1,e.points.size()],"",[],help)
	if lap>=0.:
		return q.step(g,"%s • %d s"%[e.task,ceili(e.lap-lap)],goal,e.ring,"Torna nel cerchio","Resisti vicino al fuoco",[],help)
	return q.step(g,e.task,goal,2.8,e.go,"F "+e.verb,[KEY_E],help)

func next(g,goal: Vector3) -> Vector3:
	return terra.way(g.hero.position,goal) if terra else goal

# ------------------------------------------------------------- the diary

func journal(_g) -> String:
	if step==DONE:
		return T.CHOICES[ending-1][3]+" • "+T.RELICS[ending]
	return T.JOURNAL[step]+(" • %d/3"%bits(nails) if step==TRIALS else "")

func entries(g) -> Array:
	var free: bool = not g.spirit and not g.archive.inside(g)
	var out := [{"id":tag,"icon":T.ICON,"tint":T.TINT,"title":T.TITLE,"line":journal(g),"more":"" if step<TRIALS else "Vedette %d/%d • Forzieri %d/%d • Incarichi %d/%d"%[bits(lit),T.TOWERS.size(),bits(opened),T.HOARDS.size(),tasks.count(3),tasks.size()],"on":step==DONE,"locked":not open(g),"pips":[bits(nails) if step==TRIALS else 0,3 if step==TRIALS else 0]}]
	if not open(g):
		return out
	if step<DONE and free:
		out[0].verb = "Non seguire" if tracked==MAIN else "Segui"
		out[0].act = track.bind(g,MAIN)
	return out

func tally(i: int) -> String:
	var e: Dictionary = T.ERRANDS[i]
	if tasks[i]!=1:
		return ""
	match e.kind:
		"gather":
			return "%d/%d"%[bits(marks[i]),e.points.size()]
		"hunt":
			return "%d/%d"%[bits(marks[i]),e.camps.size()]
		"seek":
			return "%d/%d"%[marks[i],e.points.size()]
	return ""

# The errands in hand, for the list of the diary.
func errands(g) -> Array:
	var out := []
	for i in tasks.size():
		if tasks[i] in [1,2]:
			var e: Dictionary = T.ERRANDS[i]
			var entry := {"id":tag+str(i),"icon":e.icon,"tint":e.tint,"title":e.task,"line":"Torna da "+T.FOLK[i][0] if tasks[i]==2 else e.hint.get_slice(". ",0).trim_suffix(".")+".","on":false,"badge":"!" if tasks[i]==2 else "","tally":tally(i)}
			if tasks[i]==1:
				entry.quit = abandon.bind(g,i)
			out.append(entry)
	return out

# ------------------------------------------------------------- how it looks

func populate(land,i: int):
	var who: Array = T.FOLK[i]
	var actor: Node3D = land.figure(spot(who[2]),"3a4450","ffb060")
	actor.look = Look.attach(actor,who[3],who[4],"",who[5])
	actor.rotation.y = i*1.3
	if who.size()>6:
		actor.scale = Vector3.ONE*who[6]
	plates.append(plate(actor))
	actor.hide()
	people.append(actor)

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
	for i in people.size():
		var actor: Node3D = people[i]
		if not shown(g,i):
			actor.hide()
			continue
		var way: Vector3 = g.hero.position-actor.position
		var gap := way.length()
		actor.visible = gap<90.
		if gap>30.:
			continue
		if i==fallen() and step==CHOICE and actor.look.player.has_animation("Death"):
			actor.look.play("Death",.2,0.)
			actor.look.player.seek(minf(actor.look.player.current_animation_position,.62),true)
			continue
		if gap<6. and gap>.3:
			actor.rotation.y = lerp_angle(actor.rotation.y,atan2(-way.x,-way.z),1.-exp(-dt*2.4))
		var clip := "Talk" if gap<3.2 else "Wait"
		if not actor.look.player.has_animation(clip):
			clip = "Idle"
		actor.look.play(clip,.35)
		actor.look.player.advance(dt)

# Whoever lost the last fight stays, unless the ending takes them away.
func shown(g,i: int) -> bool:
	if g.spirit:
		return false
	return i!=fallen() or step==CHOICE or step==DONE and T.FALLEN_LATER[ending]!=""

func dress(g):
	if not scene or not built():
		return
	trial_dress()
	for i in tasks.size():
		var e: Dictionary = T.ERRANDS[i]
		var list: Array = scene.things.get(i,[])
		for k in list.size():
			var there: bool = tasks[i]==1
			match e.kind:
				"gather":
					there = there and not marks[i]&(1<<k)
				"seek":
					there = there and marks[i]==k
				"timed":
					there = tasks[i]>1 or there and (k<marks[i] or marks[i]==0 and k==0)
				"watch":
					there = tasks[i]>=1
			list[k].visible = there
	for i in scene.fires.size():
		scene.fires[i].visible = lit&(1<<i)!=0
	for i in scene.chests.size():
		scene.chests[i][1].rotation.x = -1.9 if opened&(1<<i) else 0.
	for i in people.size():
		people[i].visible = shown(g,i)
		var news := ""
		if i<tasks.size():
			news = ["!","","?",""][tasks[i]]
			people[i].position = home(i)
		elif i==elder() and step==MEET or i==fallen() and step==CHOICE:
			news = "!"
		var hidden: bool = i<tasks.size() and T.ERRANDS[i].get("moves",false) and tasks[i]==1
		plates[i].text = "" if hidden else (news+"\n" if news else "")+T.FOLK[i][0]
		plates[i].visibility_range_end = (40. if i>=tasks.size() else 30.) if news else 14.
	for veil in scene.grown:
		veil.set_shader_parameter("breath",vec(T.AIR[ending].hill))
		veil.set_shader_parameter("loft",vec(T.AIR[ending].mid))

func show(g):
	if scene:
		scene.stage.visible = inside
	for part in ["Keep","KeepLights","AshGround","AshRoad"]:
		g.land.get_node(part).visible = not inside
	for peak in g.land.peaks:
		peak.visible = not inside
	if inside:
		dress(g)
		air(g)
	else:
		clear(g)
		for actor in people:
			actor.hide()
		weather(g,0.)
		g.land.atmosphere.fog_density = g.land.HAZE
		g.land.atmosphere.ambient_light_energy = g.land.FILL_FORCE
		g.land.atmosphere.sky.sky_material.set_shader_parameter("hour",0)
		g.land.moon.rotation_degrees = Vector3(-32,142,0)
		g.land.road.tower.refresh(g)

# A colour as the shaders write it.
static func vec(hex: String) -> Vector3:
	var c := Color(hex)
	return Vector3(c.r,c.g,c.b)

# Fog, light and sky of each ending: T.AIR holds one row for each.
func air(g):
	var row: Dictionary = T.AIR[ending]
	var a: Environment = g.land.atmosphere
	a.fog_density = row.fog
	a.fog_light_color = Color("2a7480") if g.spirit else Color(row.mist)
	a.ambient_light_color = Color(row.shade)
	a.ambient_light_energy = g.land.FILL_FORCE
	var sky: ShaderMaterial = a.sky.sky_material
	sky.set_shader_parameter("hour",5)
	for part in ["low","mid","top"]:
		sky.set_shader_parameter("far_"+part,vec(row[part]))
	sky.set_shader_parameter("far_signs",Vector4(row.get("stars",0.),row.get("silk",0.),row.get("sun",0.),row.get("cloud",.6)))
	sky.set_shader_parameter("far_silk",vec(row.get("veil","1a9e6b")))
	sky.set_shader_parameter("far_way",Basis.from_euler(row.from*PI/180.)*Vector3.BACK)
	var sun: DirectionalLight3D = g.land.moon
	sun.rotation_degrees = row.from
	sun.light_color = Color(row.light)
	sun.light_energy = row.force
	hours(g,sky,sun,row)

# The hours of the day over the sky that the story has left there.
func hours(g,sky: ShaderMaterial,sun: DirectionalLight3D,row: Dictionary):
	var life = g.vite.called(id)
	if not life or g.party or g.spirit:
		return
	var a: Environment = g.land.atmosphere
	var dark: float = life.clock.night()*row.get("dusk",1.)
	var red: float = maxf(smoothstep(2.2,.4,absf(life.clock.hour-6.8)),smoothstep(2.6,.5,absf(life.clock.hour-18.6)))*row.get("dusk",1.)
	var cast := Color.WHITE.lerp(Color(.34,.4,.6),dark)
	for part in ["low","mid","top"]:
		var c: Color = (Color(row[part])*cast).lightened(row.get("noon",0.)*(1.-life.clock.night())*.2)
		sky.set_shader_parameter("far_"+part,vec(c.lerp(Color("c06a4a"),red*{"low":.45,"mid":.2,"top":0.}[part]).to_html(false)))
	sky.set_shader_parameter("far_signs",Vector4(maxf(row.get("stars",0.),dark*(1.-.7*row.get("cloud",.6))),row.get("silk",0.),row.get("sun",0.)*(1.-dark),row.get("cloud",.6)))
	for hill in scene.grown:
		hill.set_shader_parameter("breath",vec((Color(row.hill)*cast).to_html(false)))
	var noon: float = row.get("noon",0.)*(1.-life.clock.night())
	a.fog_light_color = (Color(row.mist)*cast).lightened(clampf(veil*row.get("thick",0.)*.07+noon*.18,0.,.6))
	a.fog_density = row.fog*(1.+maxf(1.4,row.get("thick",0.))*veil)
	a.ambient_light_color = Color(row.shade)*Color.WHITE.lerp(Color(.62,.68,.86),dark)
	# By day the sky fills the shadows: under a low cloud more than anywhere.
	a.ambient_light_energy = g.land.FILL_FORCE*(1.+1.9*(1.-life.clock.night())*row.get("dusk",1.))
	sun.light_color = Color(row.light).lerp(Color("ffb27a"),red*.5).lerp(Color("8fa6e0"),dark*.7)
	sun.light_energy = row.force*lerpf(1.+noon,.5,dark)
	veil = move_toward(veil,life.mist() if life.ready else 0.,.004)

func refresh(g):
	if inside and scene:
		show(g)

# For the trial chapters: by the boarding place, or before the last fight.
func rehearse(g,last:=false):
	g.path.renown += 12
	g.satchel.tonics = 8
	tracked = MAIN
	if last:
		step = DUEL
		nails = 7
		prepare()
		g.hero.position = spot(arena+T.REHEARSE)
		g.yaw = atan2(T.REHEARSE.x,T.REHEARSE.y)
	else:
		var from := quay(g)
		g.hero.position = Vector3(from.x-9.,g.land.terra.at(from.x-9.,from.z+1.6),from.z+1.6) if gate else Vector3(8.6,0,21.4)
		g.yaw = -PI*.5 if gate else PI*.75
	g.hero.rotation.y = g.yaw
	g.facing = Vector3.FORWARD.rotated(Vector3.UP,g.yaw)
