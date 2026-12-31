extends RefCounted

# A living land made of data. Who extends this fills the tables below (see
# cenere_vita.gd) and has: who holds the stronghold and what follows, enemies
# with a place and a wait of their own, things that happen by chance, herbs,
# hidden places, people (contrada_gente.gd), stories (contrada_storie.gd) and
# its section "vita_<id>" of the save. The clock is one for the whole world:
# contrade.gd moves it.
#
# Conditions are short strings, everywhere the same (holds): "held" "full"
# "weak" "free" "again" for the stronghold, "night" "day" "mist" for the hour,
# "@id" while that happens, "+word" "-word" for what is remembered,
# "story:3" from that stage on, "story=3" only then, "story<3" before it.
# "?class" for who the hero is, "#13" for an errand of the open lands that is
# closed, "^30" from that level of the hero on, "land.word" for what is true in
# another living land, "!" in front
# for the contrary. Several, parted by spaces, must all be true.
const Living = preload("res://living.gd")
const Foe = preload("res://valbruma_foe.gd")
const Beast = preload("res://branco.gd")
const Folk = preload("res://contrada_gente.gd")
const Tales = preload("res://contrada_storie.gd")
const Omen = preload("res://omen.gd")
const Foley = preload("res://foley.gd")
const Ranks = preload("res://ranks.gd")
const VERSION := 1
enum {HELD,WEAK,FREED,REBUILT,THREATENED}
const STATES := ["occupato","indebolito","libero","in ricostruzione","di nuovo minacciato"]
const FAR := 78.
const WAKE := 64.
# Keys, from "first": what the table ROLL says, then these.
const HELPERS := 50
const EVENT := 300
const STORY := 400
const BACK := 600
const HERB := 900

# ------------------------------------------------- the tables of a land
var id := ""
var title := ""
var icon := "castle"
var tint := "8a3a3e"
var first := 0
var C := Vector2.ZERO
# For ranks.gd.
var zone := ""
# [offset, habit, place, wait of living.gd, condition, round, name, body, more
# levels, gifts]. From the seventh on they may be left out.
var ROLL := []
# The stronghold: name, place, its three stores with the word on the button
# and what is said, seconds before it is rebuilt and before they come back,
# how far one must be for it to change ("away", 62 metres if left out).
var FORT := {}
# The three heavy blows of its officer, and what he does when half is gone.
var BLOWS := []
var STUCK_WORD := ""
var SECOND := {}
# What happens: place or places, seconds, condition, kind, and its words.
var EVENTS := {}
# [name, place, word on the button, effects, words]
var HIDDEN := []
var HERBS := []
var herb_name := "erba di luna"
# Camps of lande.gd whose place this land takes, and those of the same people
# as the stronghold: they stay away while it is in friendly hands.
var TAKEN := []
var KIN := []
# Where one wakes up once the village is a home, and what opens the village.
var hearth := Vector2.ZERO
# How much the hours of the day are seen here.
var day := 1.
var NOTES := []

# Everybody and everything that is said, from one file of words.
func learn(words):
	folk = Folk.new()
	folk.read(words,id)
	tales = Tales.new()
	tales.read(words,id,first)

# ------------------------------------------------------------- the save
var clock := Living.new()
var folk = null
var tales = null
var camp := HELD
var since := 0.
var burnt := 0
var defended := 0
var lasting := 1500.
var esteem := 0
var found := 0
var herbs := 0
var flags := []
var known := false
# ------------------------------------------------------- of the moment
var event := ""
var event_at := Vector2.ZERO
var event_left := 0.
var event_step := 0
var next_event := 150.
var scene
var land
var world
var pools := []
var rain := 0.
# Whoever is in the second half of a fight: its key and what it brings.
var fury := {}
var furious := 0
var landing := 1.5
var last := Vector3.INF
# What follows from a death, done at the next step: whoever is still being
# counted must not change under the count.
var queue := []
var beat := 0.
var inside := false
var ready := false
var now_ := ""

func store(data):
	var s := "vita_"+id
	data.set_value(s,"version",VERSION)
	data.set_value(s,"clock",clock.store())
	for key in ["camp","burnt","defended","esteem","found","herbs","known"]:
		data.set_value(s,key,get(key))
	data.set_value(s,"since",Living.short(since))
	data.set_value(s,"lasting",Living.short(lasting))
	data.set_value(s,"flags",flags.duplicate())
	data.set_value(s,"tales",tales.store())

# Nothing here for a journey made before: everything keeps its first value.
func restore(data):
	var s := "vita_"+id
	clock.restore(data.get_value(s,"clock",{}))
	for spec in [["camp",0,THREATENED],["burnt",0,7],["defended",0,999],["esteem",-20,100],["found",0,(1<<HIDDEN.size())-1],["herbs",0,99]]:
		var n = data.get_value(s,spec[0],0)
		set(spec[0],clampi(n,spec[1],spec[2]) if n is int else maxi(0,spec[1]))
	for spec in [["since",0.,1e7],["lasting",FORT.peace,1e7]]:
		var n = data.get_value(s,spec[0],spec[1])
		set(spec[0],clampf(n,spec[1],spec[2]) if n is float and is_finite(n) else spec[1])
	var seen = data.get_value(s,"known",false)
	known = seen is bool and seen
	var list = data.get_value(s,"flags",[])
	flags = list.filter(func(f): return f is String).slice(0,200) if list is Array else []
	tales.restore(data.get_value(s,"tales",{}))
	migrate(data.get_value(s,"version",0))
	landing = 1.5

# What an older version of this section meant. Each new version adds a step.
func migrate(_from):
	if camp==WEAK:
		burnt = 7
	if camp in [HELD,WEAK] and has("capo_morto"):
		camp = FREED

func build(g):
	world = weakref(g)
	land = g.land
	scene = g.land.open.vite[id]
	folk.build(g,self)
	tales.viva = weakref(self)
	ready = true
	dress(g)

# ---------------------------------------------------------- conditions

func holds(what: String) -> bool:
	for word in what.split(" ",false):
		if not one_holds(word):
			return false
	return true

func one_holds(w: String) -> bool:
	if w[0]=="!":
		return not one_holds(w.substr(1))
	if w.contains("."):
		return elsewhere(w.get_slice(".",0),w.get_slice(".",1))
	match w:
		"held": return camp in [HELD,WEAK]
		"full": return camp==HELD
		"weak": return camp==WEAK
		"free": return camp in [FREED,REBUILT]
		"built": return camp==REBUILT
		"again": return camp==THREATENED
		"calm": return camp not in [HELD,WEAK]
		"night": return clock.night()>.5
		"day": return clock.night()<=.5
		"mist": return mist()>.4
	match w[0]:
		"?": return world.get_ref().path.vocation==w.substr(1)
		"^": return world.get_ref().path.level()>=w.substr(1).to_int()
		"#": return world.get_ref().lands.tasks[w.substr(1).to_int()]==3
		"@": return event==w.substr(1)
		"+": return w.substr(1) in flags
		"-": return w.substr(1) not in flags
	for sign_ in [":","=","<"]:
		if w.contains(sign_):
			var n: int = tales.at(w.get_slice(sign_,0))
			var to := w.get_slice(sign_,1).to_int()
			return n>=to if sign_==":" else (n==to if sign_=="=" else n<to)
	push_error("condizione sconosciuta: "+w)
	return false

# What happened in another living land: "valbruma.free", "sale.+word".
func elsewhere(where: String,what: String) -> bool:
	var g = world.get_ref()
	if where!="valbruma":
		var other = g.vite.called(where)
		return other!=null and other.one_holds(what)
	match what:
		"held": return g.viva.camp in [HELD,WEAK]
		"free": return g.viva.camp in [FREED,REBUILT]
		"again": return g.viva.camp==THREATENED
	return g.viva.has(what.substr(1))

# The first line whose condition is true: [condition, words], or plain words.
func choose(list) -> String:
	if list is String:
		return list
	for one in list:
		if one is String:
			return one
		if holds(one[0]):
			return one[1]
	return ""

func has(flag: String) -> bool:
	return flag in flags

func mark(flag: String):
	if flag not in flags:
		flags.append(flag)

func praise(n: int):
	esteem = clampi(esteem+n,-20,100)

func standing() -> String:
	return "Forestiero" if esteem<10 else ("Conosciuto" if esteem<30 else ("Di casa" if esteem<60 else "Uno di noi"))

# What a choice, a find or an event leaves. The answer says it in words.
func apply(g,fx: Dictionary) -> String:
	var out := PackedStringArray()
	for flag in fx.get("mark",[]):
		mark(flag)
	for flag in fx.get("clear",[]):
		flags.erase(flag)
	praise(fx.get("love",0))
	lasting *= fx.get("lasting",1.)
	if fx.has("coins"):
		g.satchel.coins = clampi(g.satchel.coins+fx.coins,0,9999)
		out.append("%+d corone"%fx.coins)
	if fx.has("fame"):
		g.path.renown += fx.fame
		out.append("Fama +%d"%fx.fame)
	if fx.has("tonics"):
		g.satchel.tonics = mini(9,g.satchel.tonics+fx.tonics)
		out.append("Un tonico" if fx.tonics==1 else "%d tonici"%fx.tonics)
	if fx.has("herbs"):
		herbs = clampi(herbs+fx.herbs,0,99)
	if fx.has("heal"):
		g.health = mini(100,g.health+fx.heal)
	if fx.has("reveal"):
		g.atlas.reveal(at(fx.reveal[0]),fx.reveal[1])
		out.append("Mappa rivelata")
	if fx.get("find",false):
		var what: int = g.loot.choose(g.loot.CHOSEN)
		g.loot.gain(g,what)
		out.append(g.loot.FINDS[what][0])
	if fx.has("sound"):
		Foley.play(g.land,fx.sound,-2.,fx.get("pitch",1.))
	if fx.has("free"):
		free_camp(g,fx.free)
	return " • ".join(out)

# --------------------------------------------------------------- questions

# Places are written from the middle of the land, which for those of the
# valley is the middle of the world. A far land not yet built is flat.
func at(p: Vector2) -> Vector3:
	return land.terra.on(C.x+p.x,C.y+p.y)

func flat(p: Vector3) -> Vector2:
	return Vector2(p.x-C.x,p.z-C.y)

func within(_p: Vector3) -> bool:
	return false

# From 0 at the border to "day" inside.
func daylight(_p: Vector3) -> float:
	return day

func calm(g) -> bool:
	return ready and g.lands.calm(g) and not g.duel.trial

# When its people are there at all.
func open(g) -> bool:
	return not g.party

func mist() -> float:
	return EVENTS[event].get("mist",0.) if event else 0.

func lost() -> String:
	return EVENTS[event].who if event and EVENTS[event].kind=="lost" else ""

func lost_at() -> Vector2:
	return event_at

func sleep(g,to: float):
	g.vite.sleep(g,to)

func age(world,dt: float):
	clock.tick(dt)
	clock.hour = world.hour
	clock.days = world.days
	if known:
		since += dt

func clears(_g,c: int) -> bool:
	return c in TAKEN or c in KIN and camp in [FREED,REBUILT]

func refuge(g,usual: Vector3) -> Vector3:
	var home := at(hearth)
	if open(g) and (C or (g.hero.position.x<0.)==(hearth.x<0.)) and home.distance_to(g.hero.position)<usual.distance_to(g.hero.position):
		return home
	return usual

func refresh(g):
	if ready:
		dress(g)
		folk.refresh(g)

func dress(g):
	for one in scene.shown:
		one[0].visible = holds(one[1]) and not g.spirit
	for i in scene.stores.size():
		scene.stores[i][0].visible = camp in [HELD,WEAK] and not burnt&(1<<i)
		scene.stores[i][1].visible = camp in [HELD,WEAK] and burnt&(1<<i)!=0
	for i in scene.herbs.size():
		scene.herbs[i].visible = clock.vacant(first+HERB+i) and not g.spirit

# --------------------------------------------------------------- the time

func tick(g,dt: float):
	if not ready or g.party:
		return
	while queue:
		queue.pop_front().call()
	var here: Vector3 = g.hero.position
	if last==Vector3.INF or here.distance_to(last)>25.:
		landing = 1.5
	last = here
	landing = maxf(0.,landing-dt)
	if g.spirit:
		# Fallen here: whoever won stays where it stands.
		folk.sleep()
		return
	if not calm(g):
		if inside:
			leave(g)
		return
	var was := inside
	inside = within(here)
	beat -= dt
	if not inside:
		if was:
			leave(g)
		if beat<=0.:
			beat = 1.
			turn(g)
		return
	if beat<=0.:
		beat = .2
		if not known and open(g) and not g.onset.fresh():
			known = true
			since = 0.
			g.save.call_deferred()
		settle(g)
		turn(g)
		var hour_ := "%s%s"%[clock.night()>.5,event]
		if hour_!=now_:
			now_ = hour_
			dress(g)
		atmosphere(g)
	g.viva.hunt(g,dt,first,first+999)
	burn_ground(g,dt)
	happen(g,dt)
	tales.tick(g,dt)
	folk.tick(g,dt)
	moments(g,dt)

# What only this land does.
func moments(_g,_dt: float):
	pass

func leave(g):
	inside = false
	for key in g.foes.keys():
		if mine(key):
			g.land.road.remove(g,key)
	for one in pools:
		one[2].queue_free()
	pools.clear()
	if event:
		end_event(g,false)
	tales.give_up()
	folk.sleep()

func mine(key: int) -> bool:
	return key>=first and key<first+1000

func atmosphere(g):
	var here: Vector3 = g.hero.position
	var dark := clock.night()
	for l in scene.evening:
		l.visible = dark>.12
		l.light_energy = l.get_meta("force")*dark
	for key in g.foes:
		if mine(key):
			folk.shade(g.foes[key].actor,g.foes[key].actor.position.distance_to(here)<17.)
	for i in scene.herbs.size():
		scene.herbs[i].visible = clock.vacant(first+HERB+i)

# ---------------------------------------------------------- the stronghold

# What it becomes by itself, never under the eyes of the hero.
func turn(g):
	var away: float = flat(g.hero.position).distance_to(FORT.at)
	if away<FORT.get("away",62.) and inside:
		return
	if camp==FREED and since>FORT.build:
		change(g,REBUILT)
	elif camp==REBUILT and since>lasting and tales.at(FORT.story)>=tales.DONE:
		change(g,THREATENED)
		if inside:
			g.say(FORT.back)
			Foley.play(g.land,"bell",-6.,.6)

func change(g,to: int):
	camp = to
	since = 0.
	if to==THREATENED:
		clock.forget(first+BACK,first+BACK+99)
	dress(g)
	folk.refresh(g)
	g.save.call_deferred()

func free_camp(g,how: String):
	if camp not in [HELD,WEAK]:
		return
	mark(how)
	for one in ROLL:
		if one[0]<100:
			clock.rests[first+one[0]] = Living.NEVER
	for key in g.foes.keys():
		if key>=first and key<first+100:
			g.foes[key].warning.hide()
			g.land.road.remove(g,key)
	praise(15)
	g.path.renown += 3
	change(g,FREED)
	Foley.play(g.land,"bell",0.,.9)
	tales.freed(g)

func store_near(g) -> int:
	if camp==HELD:
		for i in FORT.stores.size():
			if not burnt&(1<<i) and g.near(at(FORT.stores[i]),2.7):
				return i
	return -1

func burn(g,i: int):
	burnt |= 1<<i
	Foley.play(g.land,"gush",-2.,.6)
	var p := at(FORT.stores[i])
	for k in 4:
		g.impact.sparks(g.land,p+Vector3.UP*(.6+k*.5),Color("ff8a3a"))
	if burnt==7:
		mark("affamati")
		for one in ROLL:
			# Those of the watch go home: there is nothing left to watch.
			if one[4]=="full":
				var key: int = first+one[0]
				clock.rests[key] = Living.NEVER
				if g.foes.has(key) and not g.foes[key].alert:
					g.land.road.remove(g,key)
		change(g,WEAK)
		g.say(FORT.weak)
	else:
		g.say(FORT.burnt%tales.bits(burnt))
		for foe in g.foes.values():
			if mine(foe.key) and foe.key<first+100 and foe.actor.position.distance_to(p)<9.5:
				foe.alert = true
		dress(g)

# ------------------------------------------------------------ the enemies

func settle(g):
	var here := flat(g.hero.position)
	var came := false
	for one in ROLL:
		var key: int = first+one[0]
		var gap: float = here.distance_to(one[2])
		var right: bool = holds(one[4]) and not g.onset.hushed(g,one[2])
		if g.foes.has(key):
			var foe = g.foes[key]
			var apart: float = foe.actor.position.distance_to(g.hero.position)
			if not foe.alert and (gap>FAR and apart>FAR or not right and apart>Living.SIGHT):
				g.land.road.remove(g,key)
		elif not came and right and gap<WAKE and clock.vacant(key) and (gap>Living.SIGHT or landing>0. and gap>13.):
			came = true
			var foe = summon(g,key,one[1],one[2],{"ground":one[5],"name":one[6] if one.size()>6 else "","body":one[7] if one.size()>7 else -1,"more":one[8] if one.size()>8 else 0})
			if one.size()>9:
				Ranks.crown(g,foe,one[9],one[6],3.2)
				foe.name_ = foe.title

func summon(g,key: int,breed: int,p: Vector2,more:={}):
	var spot: Vector3 = g.land.walkable(at(p),at(p))
	var rank: int = mini(Ranks.RANGES[zone][1]+2,Ranks.level(g,zone)+more.get("more",0))
	if more.has("rank"):
		# Of a story for grown heroes: it follows them past the top of the land.
		rank = more.rank+more.get("more",0)
	var foe = Foe.new(g.land,key,breed,spot,key,Ranks.force(rank),more.get("name",""),more.get("body",-1))
	foe.ground = more.get("ground",[]).map(func(q): return q+C)
	foe.home = self
	if breed==Foe.OFFICER:
		foe.song = FORT.song
	g.foes[key] = foe
	Ranks.weigh_in(g,foe,rank)
	g.remaining[key] = foe.vital
	if more.get("awake",false):
		foe.alert = true
	return foe

# Several around a point: [habit, away from it, name, body, more levels].
func company(g,base: int,list: Array,middle: Vector2,awake:=false,extra:={}):
	for i in list.size():
		var one: Array = list[i]
		var plan_ := {"name":one[2] if one.size()>2 else "","body":one[3] if one.size()>3 else -1,"more":one[4] if one.size()>4 else 0,"awake":awake,"ground":[middle+one[1],middle-one[1]] if one[0]==Foe.PREY else []}
		plan_.merge(extra)
		var foe = summon(g,first+base+i,one[0],middle+one[1],plan_)
		if base>=STORY:
			# Called as often as one likes: nothing to gain but the story.
			foe.set_meta("raised",true)

func standing_from(g,from: int,to: int) -> bool:
	return g.foes.keys().any(func(k): return k>=first+from and k<first+to)

func second_half(g,foe):
	fury = foe.rules.second if foe.rules else SECOND
	furious = foe.key
	g.say(fury.say)
	Foley.at(g.land,foe.actor.position,"man_pain",2.,.7)
	var called: Array = fury.get("call",[])
	var many: int = called.size()-(1 if camp==WEAK and not foe.rules else 0)
	for i in many:
		var key := first+HELPERS+i
		if not g.foes.has(key):
			var one: Array = called[i]
			var here := flat(foe.actor.position)
			var plan_ := {"name":one[2],"body":one[3] if one.size()>3 else -1,"awake":true}
			if foe.rules:
				plan_.rank = foe.rank
			var helper = summon(g,key,one[0],here+one[1],plan_)
			helper.vital = int(helper.vital*.6)
			g.remaining[key] = helper.vital
			helper.set_meta("raised",true)
	for i in fury.get("pools",0):
		spill(g,g.land.walkable(foe.actor.position,foe.actor.position+Vector3(sin(i*2.6+1.),0,cos(i*2.6+1.))*3.6))
	rain = fury.get("rain",0.)

func first_half(g):
	rain = 0.
	for i in 4:
		if g.foes.has(first+HELPERS+i):
			g.land.road.remove(g,first+HELPERS+i)

# Ground that burns, or bites. "after" is how long one has to step off it.
func spill(g,p: Vector3,after:=0.,life:=9.):
	var flat: Vector3 = land.terra.on(p.x,p.z)
	var mark_: MeshInstance3D = Omen.field(g.land,flat+Vector3.UP*.1,2.3,Omen.COLD if fury.get("cold",false) else Omen.FIRE)
	mark_.show()
	pools.append([flat,life,mark_,0.,after,after])

func burning(point: Vector3) -> bool:
	return pools.any(func(one): return point.distance_to(one[0])<2.3)

func burn_ground(g,dt: float):
	if rain>0.:
		var boss = g.foes.get(furious)
		if not boss or not boss.alert:
			rain = 0.
		else:
			rain -= dt
			if rain<=0.:
				rain = fury.rain
				spill(g,g.hero.position,1.5,3.5)
	for one in pools.duplicate():
		if one[4]>0.:
			one[4] -= dt
			Omen.ripen(one[2],true,1.-one[4]/one[5])
			continue
		one[1] -= dt
		one[3] -= dt
		Omen.ripen(one[2],true,.86+.1*sin(one[1]*6.))
		if one[1]<=0.:
			pools.erase(one)
			one[2].queue_free()
		elif g.hero.position.distance_to(one[0])<2.3 and one[3]<=0. and g.guard<=0.:
			one[3] = .8
			g.health = maxi(1,g.health-g.arts.ward(5))
			g.skin.wound = .5
			Foley.play(g.land,"blow_body",-8.,1.1)

func order(g) -> String:
	if burning(g.hero.position):
		return fury.get("word","Via dal fuoco a terra")
	return ""

func fell(g,key: int,foe) -> bool:
	if not mine(key):
		return false
	var n := key-first
	var p: Vector3 = foe.actor.position
	var kind := "missione"
	var named := false
	for one in ROLL:
		if one[0]==n:
			kind = one[3]
			named = one.size()>9
	clock.rest(key,kind)
	if foe.rules:
		# Who leads the great stories pays once, however many times they return.
		rain = 0.
		var badge := "vinto_%d"%n
		g.say(foe.name_+" cade")
		if not has(badge):
			mark(badge)
			g.path.renown += 3
			g.loot.spoils(g,g.loot.CHOSEN,p,40,1.)
		tales.fell(g,n,foe)
		g.save.call_deferred()
		return true
	var officer: bool = foe.breed==Foe.OFFICER
	if officer or named or foe.breed==Foe.HEAD:
		g.path.renown += 3 if officer or named else 1
		g.say(foe.name_+" cade")
		g.loot.spoils(g,g.loot.CHOSEN,p,18+randi()%8 if officer else 9,1. if officer or named and not has("caduto_%d"%n) else g.loot.SOME)
	elif not foe.has_meta("raised"):
		g.loot.spoils(g,g.loot.COMMON,p,0 if foe.wolf else 2+randi()%4,g.loot.SCANT*1.5)
	if named:
		mark("caduto_%d"%n)
		praise(5)
	if foe.breed==Foe.PREY:
		Foley.at(g.land,p,"yelp",-3.)
	if foe.family==Beast.BURNER:
		g.lands.ember(g,p)
	if officer:
		rain = 0.
		mark("capo_morto")
		if camp in [HELD,WEAK]:
			queue.append(free_camp.bind(g,"forza"))
	if n>=BACK and n<BACK+100 and camp==THREATENED and not ROLL.any(func(o): return o[0]>=BACK and o[0]<BACK+100 and clock.vacant(first+o[0])):
		defended += 1
		lasting = FORT.peace*(1.+.5*defended)
		praise(8)
		g.path.renown += 1
		g.satchel.coins = mini(9999,g.satchel.coins+30)
		g.say(FORT.defended+" • Fama +1 • +30 corone")
		queue.append(change.bind(g,REBUILT))
	if n>=EVENT and n<STORY and event and EVENTS[event].kind=="foes" and not standing_from(g,EVENT,STORY):
		queue.append(end_event.bind(g,true))
	tales.fell(g,n,foe)
	# The dead stay dead, whatever happens next.
	g.save.call_deferred()
	return true

# ----------------------------------------------------- what happens by chance

func happen(g,dt: float):
	if event:
		var e: Dictionary = EVENTS[event]
		event_left -= dt
		if e.kind=="lost" and event_step==1:
			if flat(g.hero.position).distance_to(e.home)<9.:
				end_event(g,true)
		elif event_left<=0. and not g.duel.fighting:
			end_event(g,e.kind=="air")
		return
	if not open(g) or g.duel.fighting or g.onset.on(g):
		return
	next_event -= dt
	if next_event>0.:
		return
	next_event = clock.rng.randf_range(210.,360.)
	var here := flat(g.hero.position)
	var list := EVENTS.keys().filter(func(one):
		var e: Dictionary = EVENTS[one]
		return holds(e.get("if","")) and (e.kind=="air" or not spots_of(e,here).is_empty()))
	var one := clock.fresh(list)
	if one:
		start_event(g,one)

# Far enough not to see it begin, near enough to go there.
func spots_of(e: Dictionary,here: Vector2) -> Array:
	return e.at.filter(func(p): return here.distance_to(p)>50. and here.distance_to(p)<170.)

func start_event(g,one: String):
	var e: Dictionary = EVENTS[one]
	var list := spots_of(e,flat(g.hero.position)) if e.kind!="air" else []
	event = one
	event_step = 0
	event_at = list[clock.rng.randi()%list.size()] if list else (e.at[0] if e.get("at",[]) else Vector2.ZERO)
	event_left = e.time
	clock.note(one)
	if e.has("prop"):
		scene.props[e.prop].position = at(event_at)
	match e.kind:
		"foes":
			company(g,EVENT,e.foes,event_at)
		"lost":
			folk.state[e.who].place = "perso"
			folk.state[e.who].path = []
			folk.state[e.who].at = event_at
	g.say(e.begin)
	Foley.play(g.land,e.get("sound","echo"),-6.,e.get("pitch",1.))
	dress(g)
	folk.refresh(g)

func end_event(g,good: bool):
	if not event:
		return
	var e: Dictionary = EVENTS[event]
	event = ""
	event_left = 0.
	for key in g.foes.keys():
		if key>=first+EVENT and key<first+STORY and (not g.foes[key].alert or not inside):
			g.land.road.remove(g,key)
	var how: Dictionary = e.good if good else e.get("bad",{})
	var gain := apply(g,how)
	if inside and how.get("say",""):
		g.say(how.say+("   "+gain if gain else ""))
	if not good:
		next_event = maxf(next_event,110.)
	dress(g)
	folk.refresh(g)

# ---------------------------------------------------------- hands on things

func herb_near(g) -> int:
	for i in HERBS.size():
		if clock.vacant(first+HERB+i) and g.near(at(HERBS[i]),1.9):
			return i
	return -1

func secret(g) -> int:
	for i in HIDDEN.size():
		if not found&(1<<i) and g.near(at(HIDDEN[i][1]),2.6):
			return i
	return -1

func verb(g) -> String:
	if not calm(g) or g.spirit:
		return ""
	# What a story asks for comes before a chat with who happens to be near,
	# unless that is the one the story waits for.
	var who: String = folk.at_hand(g)
	var word: String = "" if who and tales.news(g,who)=="?" else tales.verb(g)
	if word:
		return word
	word = folk.verb(g)
	if word:
		return word
	if store_near(g)>=0:
		return FORT.verb
	if herb_near(g)>=0:
		return "Raccogli"
	if secret(g)>=0:
		return HIDDEN[secret(g)][2]
	return ""

func interact(g,alt: bool) -> bool:
	if alt or not calm(g) or g.spirit:
		return false
	var who: String = folk.at_hand(g)
	if tales.verb(g) and not (who and tales.news(g,who)=="?"):
		tales.interact(g)
	elif folk.verb(g):
		folk.interact(g)
	elif store_near(g)>=0:
		burn(g,store_near(g))
	elif herb_near(g)>=0:
		var i := herb_near(g)
		herbs = mini(99,herbs+(2 if mist()>.4 or g.path.vocation=="druido" else 1))
		clock.rest(first+HERB+i,"erbe")
		scene.herbs[i].hide()
		Foley.play(g.land,"cloth",-5.,1.4)
		g.say("%s • Ne hai %d   •   Tre fanno un tonico"%[herb_name.substr(0,1).to_upper()+herb_name.substr(1),herbs])
	elif secret(g)>=0:
		var one: Array = HIDDEN[secret(g)]
		found |= 1<<secret(g)
		praise(1)
		Foley.play(g.land,"open",-2.,.8)
		var gain := apply(g,one[3])
		g.say(one[4]+("   "+gain if gain else ""))
	else:
		return false
	return true

# ----------------------------------------------------------- the diary

func journal(_g) -> Dictionary:
	var n: int = tales.bits(found)
	return {"id":"Vita"+id,"icon":icon,"tint":tint,"title":title,"line":"%s • %s: %s • Luoghi nascosti %d/%d"%[standing(),FORT.name,STATES[camp],n,HIDDEN.size()],
		"more":"Sono le %02d:%02d. "%[int(clock.hour),int(fmod(clock.hour,1.)*60.)]+NOTES[camp]+("  Hai %d di %s."%[herbs,herb_name] if herbs else ""),"on":false,"pips":[n,HIDDEN.size()]}
