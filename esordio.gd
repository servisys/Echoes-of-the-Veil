extends RefCounted

# The first chapter, one for each people: it begins in a place of their own
# and ends in front of Mira, where the story of everybody starts. It leads the
# screen as the story does (quest_guide.gd, tale), because it is the story.
# The words and the steps are in esordio_testi.gd, what stands there in
# esordio_scena.gd. Kept in the section "esordio": a journey made before does
# not have it and nothing changes for it.
const T = preload("res://esordio_testi.gd")
const Scena = preload("res://esordio_scena.gd")
const Foe = preload("res://branco.gd")
const Foley = preload("res://foley.gd")
const Ranks = preload("res://ranks.gd")
const Valley = preload("res://valley.gd")
const R = preload("res://esordio_ritorni.gd")
const DONE := 100
# The way back home, after Ivo, has the steps from 101 and ends here.
const HOMED := 200
# Two chapters later one is stronger, and so is who waits on the road.
const HARDER := 1.3
const FIRST := 11000
const LAST := 11499
# Enemies are made ready just beyond the distance at which a figure is drawn.
const WAKE := 47.
# While the chapter lasts the camps along its road keep quiet: they are meant
# for whoever comes later, with better clothes.
const HUSH := 32.
const HOME := 48.
# A stroke on the anvil every so many seconds, and how long it may be given.
const BEAT := 1.7
const OPEN := .62
# How near the hero must come before the stag moves on.
# These steps count what has been found.
const COUNTED := ["three","trail","order","sneak"]
const SHY := 6.5
# A lantern sees this far; a fish bites for this long.
const SEEN := 3.4
const BITE := 1.
# The notes of a tune, and how long before it is played again.
const NOTE := .85
const AGAIN := 9.
# After a watch the last enemies have this long to show themselves.
const STRAY := 14.
const AWAY := 16.
var race := -1
# 0 none, then the steps from 1, DONE at the end.
var step := 0
# One bit for each of three things, or how far the stag has come.
var marks := 0
var down := 0
var pick := 0
# What was done with the name: 1 given back, 2 kept.
var home_ := 0
# One bit for each of the later moments already told.
var heard := 0
var pause := 0.
var told := false
var burning := -1.
var wait := .7
# Wrong tries of a step that wants an order.
var misses := 0
var pulse := 0.
# How long the next fish makes one wait.
var gap := 2.
# Blows given to what has to be broken, and where the banner is.
var blows := 0
var walker := Vector2.ZERO
# Which bell of the tune is sounding, -1 for none.
var note := -1
var land
var scene

static func has(origin: int) -> bool:
	return T.RACES.has(origin)

static func ground_of(terra,p: Vector2) -> Vector3:
	return Vector3(p.x,0,p.y) if p.y< -4500. else terra.on(p.x,p.y)

# Under the mountain the floor is flat, elsewhere it is that of the lands.
func ground(x: float,z: float) -> Vector3:
	return ground_of(land.terra,Vector2(x,z))

static func home(origin: int) -> Vector3:
	var p: Vector2 = T.RACES[origin].home
	return Vector3(p.x,0,p.y)

# What a character just made carries, see heroes.gd.
static func prepare(data: ConfigFile,origin: int):
	if has(origin):
		data.set_value("esordio","race",origin)
		data.set_value("esordio","step",1)
		data.set_value("hero","position",home(origin))

# ------------------------------------------------------------- the save

func store(data):
	for key in ["race","step","marks","down","pick","told","home_","heard"]:
		data.set_value("esordio",key,get(key))

func restore(g,data):
	for spec in [["race",-1,99],["step",0,HOMED],["marks",0,127],["down",0,1023],["pick",0,2],["home_",0,2],["heard",0,15]]:
		var v = data.get_value("esordio",spec[0],spec[1])
		set(spec[0],clampi(v,spec[1],spec[2]) if v is int else spec[1])
	told = data.get_value("esordio","told",false)==true
	if not has(race):
		step = 0
	elif step<DONE and step and (step>steps().size() or g.stage>0) or step>DONE and step<HOMED and step-DONE>steps().size():
		step = DONE
	begin(g)

# For the trials, and for whoever is just made.
func begin(g):
	land = g.land
	if not has(race) or not step:
		return
	if not scene:
		scene = Scena.new()
		scene.build(g,race)
	if step==1 and not told:
		g.hero.position = ground(T.RACES[race].home.x,T.RACES[race].home.y)
		var way: Vector2 = T.RACES[race].look-T.RACES[race].home
		g.yaw = atan2(-way.x,-way.y)
		g.travel_yaw = g.yaw
		g.hero.rotation.y = g.yaw
		g.facing = Vector3(way.x,0,way.y).normalized()
	ready_step()
	scene.dress(self)

func rehearse(g,origin: int):
	race = origin
	step = 1
	g.path.origin = origin
	begin(g)

# ------------------------------------------------------------ what is on

func on(g) -> bool:
	return going() and not g.party

# The very first steps, before anything else of the world counts.
func fresh() -> bool:
	return step>0 and step<DONE

# Is one of the two chapters being walked?
func going() -> bool:
	return step>0 and step<DONE or step>DONE and step<HOMED

func back() -> bool:
	return step>DONE

func calm(g) -> bool:
	return on(g) and g.lands.calm(g) and not g.duel.trial

func steps() -> Array:
	return (R.RACES if back() else T.RACES)[race].steps

# Which step something of the scenery belongs to, by its name.
func turn(id: String) -> int:
	for i in T.RACES[race].steps.size():
		if T.RACES[race].steps[i].get("id","")==id:
			return i+1
	for i in (R.RACES[race].steps.size() if R.RACES.has(race) else 0):
		if R.RACES[race].steps[i].get("id","")==id:
			return DONE+i+1
	return 0

func plan() -> Dictionary:
	return steps()[(step-1)%DONE]

# Does a camp at this place keep quiet for now?
func hushed(g,p: Vector2) -> bool:
	if not on(g):
		return false
	var here: Dictionary = T.RACES[race]
	return p.distance_to(here.home)<HOME or here.road.any(func(q): return p.distance_to(q)<HUSH)

func seen(i: int) -> bool:
	return marks&(1<<i)!=0

func refuge(g) -> Vector3:
	# Where one wakes again: the last stretch of the road already walked.
	var here := Vector2(g.hero.position.x,g.hero.position.z)
	var best: Vector2 = T.RACES[race].home
	for q in T.RACES[race].road:
		if q.distance_to(here)<best.distance_to(here) and q.distance_to(here)>14.:
			best = q
	return ground(best.x,best.y)

func go(g,to: int):
	step = to
	marks = 0
	down = 0
	burning = -1.
	misses = 0
	ready_step()
	scene.dress(self)
	g.lands.refresh(g)
	refresh(g)
	Foley.play(g.land,"page",-8.)
	g.save.call_deferred()

func ready_step():
	pulse = 0.
	blows = 0
	note = -1
	if going() and plan().kind=="march":
		walker = plan().marks[clampi(marks-1,0,plan().marks.size()-1)]

func onward(g):
	var way = plan().get("to")
	go(g,step+1)
	if way:
		# Through a door: the other side.
		g.hero.position = ground(way.x,way.y)
		g.cancel_motion()

func give(g) -> String:
	var id: int = g.loot.choose(g.loot.COMMON)
	g.loot.gain(g,id)
	g.refresh()
	return g.loot.FINDS[id][0]

func refresh(g):
	if not on(g) or not g.lands.actors:
		return
	var p := plan()
	if p.kind=="talk":
		g.lands.plates[p.who].text = "?\n"+g.lands.PEOPLE[p.who]
		g.lands.plates[p.who].visibility_range_end = 40.

# ----------------------------------------------------------------- pages

func page(g,id: String):
	var one: Array = R.PAGES[id] if back() else T.page(id)
	var rows := []
	for row in one[2]:
		rows.append([row[0],answer.bind(g,row[1])])
	g.land.road.sheet(g,one[0],one[1].replace("{pick}",R.RECALL[race][pick] if R.RECALL.has(race) else ""),rows)

func answer(g,what):
	g.close()
	if what is int and back():
		homed(g,what)
		return
	if what is int:
		pick = what
		g.satchel.tonics = mini(9,g.satchel.tonics+1)
		var got := give(g)
		onward(g)
		g.say(T.CHOSEN[race][pick]+"   •   "+got+" • Un tonico")
		return
	match what:
		"wrong":
			Foley.play(g.land,"bell",-4.,.45)
			g.say(plan().get("wrong",T.WRONG))
		"gift":
			g.satchel.tonics = mini(9,g.satchel.tonics+1)
			var got := give(g)
			onward(g)
			g.say("Ricevuto • "+got+"   •   Un tonico")
		_:
			onward(g)

func opening(g):
	told = true
	var one: Array = T.OPENING[race]
	Foley.play(g.land,"bell",0.,.5)
	var rows := [["Alzati",wake.bind(g)]]
	if known(g):
		rows.append(["Salta l’inizio e vai al borgo",skip.bind(g)])
	g.land.road.sheet(g,one[0],one[1],rows)

func wake(g):
	g.close()
	scene.shed()
	g.save()

# Somebody of the same people has already walked this road.
func known(g) -> bool:
	if not g.rostered:
		return false
	for seat in g.Heroes.SEATS:
		if seat!=g.Heroes.current and g.Heroes.exists(seat):
			var data: ConfigFile = g.Heroes.read(g.Heroes.path(seat))
			if data and data.get_value("esordio","race",-1)==race and data.get_value("esordio","step",0)==DONE:
				return true
	return false

func skip(g):
	g.close()
	clear(g)
	go(g,DONE)
	if not g.near(Valley.MIRA,12.):
		g.hero.position = Valley.START
		g.cancel_motion()
	g.refresh()
	g.say("Il borgo di Mira • Qui le strade si incontrano")

# --------------------------------------------------------- the way home

# When the ford is safe, whoever has a chapter of their own is called back.
func call_home(g):
	var rows := [["«Torno a casa.»",depart.bind(g)]]
	if not pick or known(g):
		rows.append(["Prosegui per Valbruma\nSalti il ritorno a casa",stay_away.bind(g)])
	Foley.play(g.land,"bell",-6.,.5)
	g.land.road.sheet(g,"MIRA   •   IL BORGO",R.CALL[race],rows)

func depart(g):
	g.close()
	go(g,DONE+1)
	g.refresh()

func stay_away(g):
	g.close()
	go(g,HOMED)
	g.refresh()

func homed(g,what: int):
	home_ = what
	clear(g)
	g.path.renown += 3
	g.satchel.coins = mini(9999,g.satchel.coins+60)
	g.satchel.tonics = mini(9,g.satchel.tonics+1)
	var got := give(g)
	go(g,HOMED)
	Foley.play(g.land,"echo",-2.,.8)
	g.refresh()
	g.say(R.CHOSEN[race][what]+"   •   "+got+" • 60 corone • Fama +3")

# The call, and later the moments that each people tells in its own words.
func later(g,dt: float):
	if g.party or g.panel or not g.lands.calm(g) or g.deep.within(g.hero.position) or g.foes.values().any(func(f): return f.get("alert")==true):
		pause = 3.
		return
	var due := -1
	if step==DONE:
		if R.RACES.has(race) and g.phase==4 and not g.village.started:
			due = 4
	elif home_:
		var past := [g.village.started,g.village.choice>0,g.salt.complete,g.archive.choice>0]
		for i in 4:
			if past[i] and not heard&(1<<i):
				due = i
				break
	if due<0:
		pause = 3.
		return
	pause -= dt
	if pause>0.:
		return
	pause = 3.
	if due==4:
		call_home(g)
		return
	heard |= 1<<due
	var words = R.MOMENTS[race][due]
	g.land.road.sheet(g,R.TITLES[due],words[home_-1] if words is Array else words,[[R.NEXT[due],g.close]])
	g.save.call_deferred()

func finish(g):
	g.close()
	clear(g)
	g.path.renown += 6
	# Some chapters have more fights than others: everybody sets out alike.
	g.path.grow_to(4)
	g.satchel.coins = mini(9999,g.satchel.coins+30)
	go(g,DONE)
	# From here on it is the story of everybody: Mira speaks as she always did.
	if g.near(Valley.MIRA):
		g.interact()

# ------------------------------------------------------------ the button

func places() -> Array:
	var p := plan()
	match p.kind:
		"touch","watch","beat","fish":
			return [p.at] if p.kind!="watch" or burning<0. else []
		"carry":
			if burning<0.:
				return [p.marks[0]]
			return p.marks.slice(1).filter(func(q): return not seen(p.marks.find(q))).slice(0,1)
		"tune":
			return [p.marks[p.tune[marks]]] if misses>1 and marks<p.tune.size() else p.marks
		"three","order","trail","sneak":
			var left := range(p.marks.size()).filter(func(i): return not seen(i))
			return left.slice(0,1 if p.kind=="trail" else 9).map(func(i): return p.marks[i])
	return []

func at_hand(g) -> int:
	if not calm(g):
		return -1
	var p := plan()
	if p.kind=="talk":
		return 0 if g.near(g.lands.actors[p.who].position,2.8) else -1
	var list := places()
	for i in list.size():
		if g.near(ground(list[i].x,list[i].y),p.get("reach",2.8)):
			return p.marks.find(list[i]) if p.has("marks") else i
	return -1

func verb(g) -> String:
	if at_hand(g)<0 or g.duel.fighting and g.battle_bar.current():
		return ""
	var p := plan()
	return "" if p.get("echo",false) else ("Parla" if p.kind=="talk" else (p.give if p.kind=="carry" and burning>=0. else p.verb))

func interact(g,alt: bool) -> bool:
	if alt or not calm(g):
		return false
	if g.near(Valley.MIRA) and g.stage==0:
		if plan().kind=="mira":
			g.land.road.sheet(g,"MIRA   •   IL BORGO",T.WELCOME[race]+T.TOLL,[["«Allora comincio da loro.»",finish.bind(g)]])
		else:
			g.land.road.sheet(g,"MIRA   •   IL BORGO",T.EARLY[race],[["Torna a finire",g.close],["Resta al borgo\nLasci qui il tuo primo capitolo",skip.bind(g)]])
		return true
	if verb(g)=="":
		return false
	var p := plan()
	match p.kind:
		"talk","touch":
			page(g,p.page)
		"watch":
			burning = 0.
			down = 0
			scene.dress(self)
			Foley.play(g.land,"gush",-4.,1.2)
			g.say("Resta nel cerchio")
		"beat","fish":
			strike(g)
		"carry":
			load_up(g)
		"tune":
			ring(g,at_hand(g))
		"three","trail","sneak":
			blows += 1
			if blows<p.get("hits",1):
				var at: Vector2 = p.marks[at_hand(g)]
				Foley.play(g.land,"fall",-8.,.9+.15*blows)
				g.impact.sparks(g.land,ground(at.x,at.y)+Vector3.UP*.9,Color("d8c8a8"))
				g.say(p.crack+"   •   %d di %d"%[blows,p.hits])
			else:
				blows = 0
				mark(g,at_hand(g))
		"order":
			var i := at_hand(g)
			if i==g.lands.bits(marks):
				mark(g,i)
			else:
				misses += 1
				marks = 0
				Foley.play(g.land,"bell",-6.,.5)
				scene.dress(self)
				g.say(p.wrong)
	return true

func mark(g,i: int):
	marks |= 1<<i
	var p := plan()
	if p.has("lap") and p.kind in COUNTED and burning<0.:
		burning = 0.
	var at: Vector3 = ground(p.marks[i].x,p.marks[i].y)
	Foley.play(g.land,"echo" if race==T.DEAD or p.get("echo",false) else ("cloth" if p.kind=="trail" else "gush"),-4.,.9)
	g.impact.sparks(g.land,at+Vector3.UP*.8,Color({T.ELF:"b8f0a0",T.DEAD:"cfe0ff"}.get(race,"ffe0a8")))
	var n: int = g.lands.bits(marks)
	# The lines tell a story: they come in their order, whatever the place.
	g.say(p.lines[n-1]+"   •   %d di %d"%[n,p.marks.size()-int(p.kind=="carry")])
	for k in p.get("foes",[]).size():
		if p.foes[k][0]==n-1:
			call_up(g,k,p.marks[i])
	scene.dress(self)
	g.save.call_deferred()

func in_time() -> bool:
	return pulse>gap if going() and plan().kind=="fish" else pulse<OPEN

# What is hot goes cold: taken at the first mark, wanted at the others.
func load_up(g):
	var p := plan()
	if burning<0.:
		burning = 0.
		Foley.play(g.land,"cloth",-4.)
		g.say(p.pick)
		scene.dress(self)
		return
	var i := at_hand(g)
	burning = -1.
	mark(g,i)
	if marks==(1<<p.marks.size())-2:
		onward(g)

# One bell of a tune that has just been heard.
func ring(g,i: int):
	var p := plan()
	chime(g,i)
	if i!=p.tune[marks]:
		misses += 1
		marks = 0
		pulse = -.8
		g.say(p.wrong)
		return
	marks += 1
	pulse = -100.
	if marks==p.tune.size():
		g.say(p.done)
		onward(g)
	else:
		g.say(p.lines[marks-1]+"   •   %d di %d"%[marks,p.tune.size()])

func chime(g,i: int):
	var at: Vector2 = plan().marks[i]
	Foley.play(g.land,"bell",-6.,[.8,1.2,1.7][i%3])
	g.impact.sparks(g.land,ground(at.x,at.y)+Vector3.UP*1.4,Color("ffe0a8"))
	scene.swing(i)

# One blow on the anvil. Off the beat the last good one is lost.
func strike(g):
	var p := plan()
	if not in_time():
		marks >>= 1
		Foley.play(g.land,"cloth",-6.,.7)
		if p.kind=="fish":
			pulse = 0.
		g.say(p.get("late","Fuori tempo • Aspetta che l’incudine si accenda"))
		return
	marks = marks<<1|1
	if p.kind=="fish":
		pulse = 0.
		gap = randf_range(1.4,3.6)
		Foley.play(g.land,"gush",-4.,1.3)
		if p.has("lines") and g.lands.bits(marks)<p.count:
			g.say(p.lines[g.lands.bits(marks)-1]+"   •   %d di %d"%[g.lands.bits(marks),p.count])
	else:
		pulse = OPEN
		Foley.play(g.land,"bell",-6.,1.5+.12*g.lands.bits(marks))
	g.impact.sparks(g.land,ground(p.at.x,p.at.y)+Vector3.UP*1.2,Color("ffb060"))
	if marks==(1<<p.count)-1:
		g.say(p.done)
		onward(g)

# Does the great fire burn? It goes out with the bell and the beat brings it back.
func relit() -> bool:
	return race!=T.DWARF or not step or step>turn("beat")

# Eco answers beside whoever sleeps.
func listen(g):
	if calm(g) and plan().get("echo",false) and at_hand(g)>=0:
		mark(g,at_hand(g))

# ----------------------------------------------------------- the enemies

func call_up(g,k: int,at: Vector2,quiet:=false):
	var spec: Array = plan().foes[k]
	var key := FIRST+k
	if g.foes.has(key) or down&(1<<k):
		return
	var p: Vector2 = at+spec[2]
	var spot: Vector3 = land.walkable(ground(p.x,p.y),ground(p.x,p.y))
	var foe = Foe.new(g.land,key,spec[1],spot,key,spec[4]*(HARDER if back() else 1.))
	foe.title = spec[3]
	if at.y< -4500.:
		foe.terra = g.deep
	g.foes[key] = foe
	Ranks.fit(g,foe,"valle")
	foe.face(g.hero.position,1.)
	if not quiet:
		foe.alert = true
		if spec[1]==Foe.FALLEN:
			foe.rising = 1.

func clear(g):
	for key in g.foes.keys():
		if key>=FIRST and key<=LAST:
			g.foes[key].warning.hide()
			g.land.road.remove(g,key)

func standing(g) -> bool:
	return g.foes.keys().any(func(k): return k>=FIRST and k<=LAST)

func fell(g,key: int,foe) -> bool:
	if key<FIRST or key>LAST:
		return false
	down |= 1<<(key-FIRST)
	var at: Vector3 = foe.actor.position
	if foe.purse:
		g.satchel.coins = mini(9999,g.satchel.coins+foe.purse)
		g.say("Ripreso il maltolto • +%d corone"%foe.purse)
		Foley.play(g.land,"coins",-5.)
	if foe.family==Foe.BURNER:
		g.lands.ember(g,at)
	var chief: bool = foe.family in [Foe.WEEPER,Foe.CHIEF,Foe.ALPHA,Foe.FOUNDER]
	if chief:
		g.say(foe.title+" cade")
	g.loot.spoils(g,g.loot.COMMON,at,10 if chief else randi()%3,1. if chief else g.loot.SCANT)
	return true

# ------------------------------------------------------------------ time

func tick(g,dt: float):
	if not scene:
		return
	scene.tick(self,g,dt)
	if not going():
		later(g,dt)
		return
	if not calm(g):
		return
	if not told:
		wait -= dt
		if wait<=0.:
			opening(g)
		return
	for key in g.foes.keys():
		# Who ran away with the purse is not coming back.
		if key>=FIRST and key<=LAST and g.foes[key].gone:
			down |= 1<<(key-FIRST)
			g.land.road.remove(g,key)
	var p := plan()
	var here := Vector2(g.hero.position.x,g.hero.position.z)
	match p.kind:
		"fight":
			var all: int = (1<<p.foes.size())-1
			if down&all==all:
				onward(g)
				return
			if here.distance_to(p.at)<WAKE:
				for k in p.foes.size():
					call_up(g,k,p.at,true)
			elif here.distance_to(p.at)>WAKE+14.:
				clear(g)
		"three","trail","order","sneak":
			if p.has("lap") and marks and burning>=0.:
				hurry(g,p,dt)
			if p.kind=="sneak":
				lurk(g,p,here,dt)
			if marks==(1<<p.marks.size())-1 and not standing(g):
				onward(g)
		"beat":
			pulse = fmod(pulse+dt,BEAT)
		"fish":
			if here.distance_to(p.at)<p.reach:
				var was := pulse
				pulse += dt
				if was<=gap and pulse>gap:
					Foley.play(g.land,"cloth",-4.,1.6)
				if pulse>gap+BITE:
					pulse = 0.
					gap = randf_range(1.4,3.6)
		"carry":
			if burning>=0.:
				burning += dt
				if burning>p.lap:
					burning = -1.
					scene.dress(self)
					Foley.play(g.land,"cloth",-4.,.6)
					g.say(p.wrong)
		"tune":
			play_tune(g,p,here,dt)
		"march":
			march(g,p,here,dt)
		"watch":
			if burning>=0.:
				vigil(g,p,here,dt)
		"lead":
			if here.distance_to(p.marks[marks])<SHY and scene.still:
				if marks==p.marks.size()-1:
					onward(g)
				else:
					marks += 1
					Foley.play(g.land,"cloth",-6.,1.3)

# All of them within the time that begins with the first.
func hurry(g,p: Dictionary,dt: float):
	burning += dt
	if burning>p.lap and marks!=(1<<p.marks.size())-1:
		burning = -1.
		marks = 0
		scene.dress(self)
		Foley.play(g.land,"bell",-8.,.5)
		g.say(p.wrong)

# Where a lantern is now: from one end of its round to the other and back.
func lantern(one: Array) -> Vector2:
	return one[0].lerp(one[1],.5-.5*cos(pulse*one[2]*PI/maxf(1.,one[0].distance_to(one[1]))))

func lurk(g,p: Dictionary,here: Vector2,dt: float):
	pulse += dt
	for one in p.lamps:
		if here.distance_to(lantern(one))<SEEN:
			Foley.play(g.land,"bell",-8.,.7)
			g.hero.position = ground(p.from.x,p.from.y)
			g.cancel_motion()
			misses += 1
			g.say(p.wrong)
			return

func play_tune(g,p: Dictionary,here: Vector2,dt: float):
	if here.distance_to(p.marks[0])>22. or marks:
		note = -1
		return
	var was := pulse
	pulse += dt
	for i in p.tune.size():
		if was<1.+i*NOTE and pulse>=1.+i*NOTE:
			chime(g,p.tune[i])
	note = int((pulse-1.)/NOTE) if pulse>=1. and pulse<1.+p.tune.size()*NOTE else -1
	if pulse>1.+p.tune.size()*NOTE+AGAIN:
		pulse = 0.

# The banner goes on only with somebody beside it and nobody against it.
func march(g,p: Dictionary,here: Vector2,dt: float):
	if marks==0:
		marks = 1
		walker = p.marks[0]
	if marks>=p.marks.size():
		if not standing(g):
			onward(g)
		return
	if standing(g) or here.distance_to(walker)>p.ring:
		return
	var goal: Vector2 = p.marks[marks]
	walker = walker.move_toward(goal,p.pace*dt)
	if walker.distance_to(goal)<.05:
		if p.lines[marks-1]:
			g.say(p.lines[marks-1])
		for k in p.foes.size():
			if p.foes[k][0]==marks:
				call_up(g,k,goal)
		marks += 1
		g.save.call_deferred()

func vigil(g,p: Dictionary,here: Vector2,dt: float):
	# A step too far only stops the time; walking away puts an end to it.
	var gap := here.distance_to(p.at)
	if gap>p.ring and gap<p.ring+AWAY:
		return
	if gap>p.ring:
		burning = -1.
		down = 0
		clear(g)
		scene.dress(self)
		g.say("Troppo lontano dal cerchio • La veglia ricomincia da capo")
		return
	burning += dt
	for k in p.foes.size():
		if burning>=p.foes[k][0]:
			call_up(g,k,p.at)
	for key in g.foes:
		if key>=FIRST and key<=LAST:
			g.foes[key].alert = true
	# Whoever does not dare to come in is not waited for.
	if burning>=p.lap and not standing(g) or burning>=p.lap+p.get("stray",STRAY):
		clear(g)
		g.say(p.get("kept",T.KEPT.get(race,"")))
		onward(g)

# Down and back on one's feet where the road began: whoever won goes away.
func fallback(g):
	if on(g):
		clear(g)
		if burning>=0.:
			burning = -1.
			down = 0
			scene.dress(self)

# -------------------------------------------------------------- guidance

func target(g) -> Vector3:
	var to := aim(g)
	if g.deep.within(to) and not g.deep.within(g.hero.position):
		return ground(g.deep.DOOR.x,g.deep.DOOR.y)
	return to

func aim(g) -> Vector3:
	var p := plan()
	var here: Vector3 = g.hero.position
	if p.kind=="mira":
		return Valley.MIRA
	if p.kind=="talk":
		return g.lands.actors[p.who].position
	if p.kind=="lead":
		return scene.friend.position
	if p.kind=="march":
		return ground(walker.x,walker.y)
	var best: Vector3 = ground(p.at.x,p.at.y) if p.has("at") else here
	var least := INF
	# Who has tried twice is shown the right one.
	for q in [p.marks[g.lands.bits(marks)]] if p.kind=="order" and misses>1 and marks+1<1<<p.marks.size() else places():
		var spot: Vector3 = ground(q.x,q.y)
		if spot.distance_to(here)<least:
			least = spot.distance_to(here)
			best = spot
	if p.kind=="fight" or least==INF:
		for key in g.foes:
			if key>=FIRST and key<=LAST and g.foes[key].actor.position.distance_to(here)<least:
				least = g.foes[key].actor.position.distance_to(here)
				best = g.foes[key].actor.position
	return best

func guide(g,q):
	var p := plan()
	var title: String = (R.RACES if back() else T.RACES)[race].title
	var to := target(g)
	if p.kind in COUNTED:
		title += " • %d/%d"%[g.lands.bits(marks),p.marks.size()]
		if p.has("lap") and burning>=0.:
			title += " • %d s"%maxi(0,ceili(p.lap-burning))
	elif p.kind=="tune":
		title += " • %d/%d"%[marks,p.tune.size()]
	elif p.kind=="carry":
		title += " • %d/%d"%[g.lands.bits(marks),p.marks.size()-1]
		if burning>=0.:
			title += " • %d s"%maxi(0,ceili(p.lap-burning))
	elif p.kind=="watch" and burning>=0.:
		title += " • %d s"%maxi(0,ceili(p.lap-burning))
	var Combat = preload("res://combat_guide.gd")
	var close = Combat.focus(g)
	if p.kind=="fight" or close and close.alert or p.kind in COUNTED and places().is_empty() or p.kind=="march" and standing(g):
		return Combat.describe(q,g,title,to,p.get("travel","Difenditi"),p.help)
	match p.kind:
		"mira":
			return q.step(g,title,to,4.,p.travel,"F Parla a Mira",[KEY_E],p.help)
		"talk":
			var who: String = g.lands.PEOPLE[p.who]
			return q.step(g,title,to,2.8,"Raggiungi "+who,"F Parla con "+who,[KEY_E],p.help)
		"march":
			return q.step(g,title,to,p.ring*.7,p.travel,p.stay,[],p.help)
		"lead":
			return q.step(g,title,to,0.,p.travel,p.travel,[],p.help)
		"watch":
			if burning>=0.:
				return q.step(g,title,ground(p.at.x,p.at.y),p.ring,"Torna nel cerchio • Fuori il tempo si ferma","Resta nel cerchio",[],p.help)
	if p.kind in ["beat","fish"]:
		title += " • %d/%d"%[g.lands.bits(marks),p.count]
		return q.step(g,title,to,p.reach,p.travel,p.get("now","F Batti adesso") if in_time() else p.get("wait","Aspetta che si accenda"),[KEY_E] if in_time() else [],p.help)
	if p.get("echo",false):
		return q.step(g,title,to,2.8,p.travel,"2 Usa Eco accanto al germoglio",[KEY_K],p.help)
	return q.step(g,title,to,p.get("reach",2.8),p.travel,"F "+(p.give if p.kind=="carry" and burning>=0. else p.verb),[KEY_E],p.help)
