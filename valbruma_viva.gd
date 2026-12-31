extends RefCounted

# Valbruma as a region that goes on living: hours of the day, who holds the
# custom house, who has fallen and when somebody takes that place, things that
# happen by chance and are not forgotten. The people are in valbruma_gente.gd,
# the stories in valbruma_storie.gd, the enemies in valbruma_foe.gd, what
# stands there in valbruma_scena.gd. All of it is kept in the section "viva"
# of the character: old journeys do not have it and start from the first day.
const Living = preload("res://living.gd")
const T = preload("res://valbruma_terra.gd")
const Foe = preload("res://valbruma_foe.gd")
const Folk = preload("res://valbruma_gente.gd")
const Tales = preload("res://valbruma_storie.gd")
const Omen = preload("res://omen.gd")
const Foley = preload("res://foley.gd")
const Ranks = preload("res://ranks.gd")
const VERSION := 1
const FIRST := 10000
const first := FIRST
const LAST := 10999
# Who holds the custom house.
enum {HELD,WEAK,FREED,REBUILT,THREATENED}
const STATES := ["Occupato","Indebolito","Liberato","In ricostruzione","Nuovamente minacciato"]
# Enemies are made ready when the hero comes this close, never closer than
# Living.SIGHT, and leave the memory of the game beyond FAR.
const WAKE := 64.
const FAR := 78.
# Seconds of play before the village starts to build, and before somebody
# tries to take the place back. Every defence won makes the second longer.
const BUILD := 240.
const PEACE := 1500.
# key, habit, place, wait of living.gd, group, points of its round
const ROLL := [
	[10000,Foe.OFFICER,Vector2(136,94.5),"unico","dogana",[]],
	[10001,Foe.BLADE,Vector2(133.5,92),"banditi","dogana",[]],
	[10002,Foe.BLADE,Vector2(127.5,101.5),"banditi","dogana",[Vector2(127.5,101.5),Vector2(131,106),Vector2(138,103)]],
	[10003,Foe.SINGER,Vector2(131.5,99),"banditi","dogana",[]],
	[10011,Foe.BLADE,Vector2(117.5,94.6),"banditi","porta",[]],
	[10012,Foe.HEAD,Vector2(117,99.4),"banditi","porta",[]],
	[10013,Foe.BLADE,Vector2(143.5,92),"banditi","ronda",[Vector2(143.5,92),Vector2(142,101),Vector2(138.5,107)]],
	[10100,Foe.PREY,Vector2(-45,90),"predatore","soglia",[Vector2(-45,90),Vector2(-36,87),Vector2(-52,99)]],
	[10101,Foe.PREY,Vector2(-46.5,91.5),"predatore","soglia",[Vector2(-46.5,91.5),Vector2(-38,89),Vector2(-54,97)]],
	[10110,Foe.PREY,Vector2(-84,92),"predatore","fondo",[Vector2(-84,92),Vector2(-98,92),Vector2(-86,102)]],
	[10111,Foe.PREY,Vector2(-86,93),"predatore","fondo",[Vector2(-86,93),Vector2(-100,94),Vector2(-88,103)]],
	[10112,Foe.PREY,Vector2(-85,90),"predatore","fondo",[Vector2(-85,90),Vector2(-97,90),Vector2(-84,100)]],
	[10120,Foe.ECHO,Vector2(-79,109),"velo","veglia",[]],
	[10200,Foe.PREY,Vector2(-127,107),"unico","rossa",[]],
	[10201,Foe.PREY,Vector2(-130,104),"predatore","rossa",[]],
	[10202,Foe.PREY,Vector2(-124,109),"predatore","rossa",[]],
	[10600,Foe.HEAD,Vector2(133,95),"missione","ritorno",[]],
	[10601,Foe.BLADE,Vector2(130.5,97),"missione","ritorno",[]],
	[10602,Foe.BLADE,Vector2(135.5,98),"missione","ritorno",[]],
	[10603,Foe.SINGER,Vector2(136,92),"missione","ritorno",[]],
]
const RED := 10200
const EVENTS := 10300
const RITE := 10400
const TRADE := 10500
const SECRETS := 10900
const TITLES := {10200:"Dente Rosso",10110:"Lupo del fondo",10111:"Lupo del fondo",10112:"Lupo del fondo"}
# What can happen: place, seconds before it is over.
const HAPPENS := {
	"carro":[Vector2(66,83),260.],
	"lupi":[Vector2(-40,86),240.],
	"strappo":[Vector2(-66,104),300.],
	"tino":[Vector2(-50.6,107.6),420.],
	"nebbia":[Vector2(0,90),200.],
	"pellegrino":[Vector2(-29,84.6),300.],
}
const TEARS := [Vector2(-66,104),Vector2(-104,104),Vector2(-52,92),Vector2(33,84)]
const HIDDEN := [["Il tronco cavo",T.HOLLOW],["La botola",T.HATCH],["Il poggio dei nati",T.HILL],["La fossa dietro la dogana",T.DITCH]]
var hearth := T.LIME
var clock := Living.new()
var folk := Folk.new()
var tales := Tales.new()
var camp := HELD
var since := 0.
# Supplies burnt, one bit each; times the place was defended.
var burnt := 0
var defended := 0
var lasting := PEACE
# What the village thinks of the hero, from -20 to 100.
var esteem := 0
var found := 0
var herbs := 0
# Short words about what was done, for the lines of the people.
var flags := []
var event := ""
var event_at := Vector2.ZERO
var event_left := 0.
var event_step := 0
var next_event := 170.
var wares_shut := -1
var scene
var land
var pools := []
var landing := 1.5
var last := Vector3.INF
var beat := 0.
var pack_wait := 0.
var base := []
var lent := 0.
var fog := 0.
var inside := false
var ready := false

# ------------------------------------------------------------- the save

func store(data):
	data.set_value("viva","version",VERSION)
	data.set_value("viva","clock",clock.store())
	for key in ["camp","burnt","defended","esteem","found","herbs","wares_shut"]:
		data.set_value("viva",key,int(get(key)))
	data.set_value("viva","since",Living.short(since))
	data.set_value("viva","lasting",Living.short(lasting))
	data.set_value("viva","flags",flags.duplicate())
	data.set_value("viva","tales",tales.store())
	data.set_value("viva","camps",neighbours)

func restore(data):
	# Nothing here for a journey made before: everything keeps its first value.
	var v = data.get_value("viva","version",0)
	var from: int = v if v is int else 0
	clock.restore(data.get_value("viva","clock",{}))
	for spec in [["camp",0,THREATENED],["burnt",0,7],["defended",0,999],["esteem",-20,100],["found",0,15],["herbs",0,99],["wares_shut",-1,99999]]:
		var n = data.get_value("viva",spec[0],-1 if spec[0]=="wares_shut" else 0)
		set(spec[0],clampi(n,spec[1],spec[2]) if n is int else maxi(0,spec[1]))
	for spec in [["since",0.,1e7],["lasting",PEACE,1e7]]:
		var n = data.get_value("viva",spec[0],spec[1])
		set(spec[0],clampf(n,spec[1],spec[2]) if n is float and is_finite(n) else spec[1])
	var list = data.get_value("viva","flags",[])
	flags = list.filter(func(f): return f is String).slice(0,60) if list is Array else []
	tales.restore(data.get_value("viva","tales",{}))
	neighbours = {}
	var old = data.get_value("viva","camps",{})
	if old is Dictionary:
		for key in old:
			if key is int and old[key] is float and old[key]>0.:
				neighbours[key] = minf(old[key],Living.NEVER)
	migrate(from)
	landing = 1.5

# What an older version of this section meant. Version 0 is a journey from
# before living Valbruma. Each new version adds a step and never removes one.
func migrate(from: int):
	if from<1:
		pass
	if camp==WEAK and burnt!=7:
		burnt = 7
	if camp in [HELD,WEAK] and "vidone_morto" in flags:
		# A save can never bring back who has fallen for good.
		camp = FREED

# --------------------------------------------------------------- the build

func build(g):
	scene = g.land.open.viva
	land = g.land
	tales.viva = weakref(self)
	folk.build(g,self)
	ready = true
	dress(g)

func calm(g) -> bool:
	return ready and g.lands.calm(g) and not g.duel.trial

# The people live here once the story of the well has been told, whichever
# way: the old inhabitants came back, or others came to keep the place.
func open(g) -> bool:
	return g.village.choice!=0 and not g.party

# Who got lost, and where, while it lasts.
func lost() -> String:
	return "tino" if event=="tino" else ""

func lost_at() -> Vector2:
	return tales.LOST

# Somebody slept: every living land gets older together.
func sleep(g,to: float):
	g.vite.sleep(g,to)

func has(flag: String) -> bool:
	return flag in flags

func mark(flag: String):
	if flag not in flags:
		flags.append(flag)

func praise(n: int):
	esteem = clampi(esteem+n,-20,100)

# What the stories written as data ask of a land (contrada_storie.gd).

func holds(what: String) -> bool:
	return Array(what.split(" ",false)).all(one_holds)

func one_holds(w: String) -> bool:
	if w[0]=="!":
		return not one_holds(w.substr(1))
	match w:
		"calm": return camp not in [HELD,WEAK]
		"night": return clock.night()>.5
	if w[0]=="+":
		return has(w.substr(1))
	return tales.at(w.get_slice(":",0))>=w.get_slice(":",1).to_int()

func choose(list) -> String:
	if list is String:
		return list
	for one in list:
		if one is String or holds(one[0]):
			return one if one is String else one[1]
	return ""

func apply(g,fx: Dictionary) -> String:
	for flag in fx.get("mark",[]):
		mark(flag)
	praise(fx.get("love",0))
	g.path.renown += fx.get("fame",0)
	return "Fama +%d"%fx.fame if fx.has("fame") else ""

func mine(key: int) -> bool:
	return key>=FIRST and key<=LAST

func standing_from(g,from: int,to: int) -> bool:
	return g.foes.keys().any(func(k): return k>=FIRST+from and k<FIRST+to)

# Several around a point, as company of contrada.gd.
func company(g,base: int,list: Array,middle: Vector2,awake:=false,_extra:={}):
	for i in list.size():
		var one: Array = list[i]
		var ground := [middle+one[1],middle-one[1]] if one[0]==Foe.PREY else []
		var foe = summon(g,FIRST+base+i,one[0],middle+one[1],ground,one[4] if one.size()>4 else 0,one[2],one[3] if one.size()>3 else -1)
		foe.alert = awake
		foe.set_meta("raised",true)

func standing() -> String:
	return "Forestiero" if esteem<10 else ("Conosciuto" if esteem<30 else ("Di casa" if esteem<60 else "Uno di noi"))

func refresh(g):
	if not ready:
		return
	# The lights as the story left them: ours are laid over these.
	if lent<=0.:
		base = []
	else:
		keep()
	dress(g)
	folk.refresh(g)

# What is shown, by the state of the place.
func dress(g):
	var bandits: bool = camp in [HELD,WEAK]
	scene.toll.visible = bandits
	scene.works.visible = camp in [REBUILT,THREATENED]
	scene.threat.visible = camp==THREATENED
	for i in 3:
		scene.stores[i].visible = bandits and not burnt&(1<<i)
		scene.burnt[i].visible = bandits and burnt&(1<<i)!=0
	scene.ledger.visible = bandits and tales.at("dogana")<4 and not has("registro")
	scene.garland.visible = camp>=FREED and camp!=THREATENED and open(g)
	scene.gibbet.visible = has("ennio_consegnato")
	scene.shine.visible = tales.at("campana") in range(1,6) or has("voce_sveglia")
	for i in 3:
		scene.stones[i].visible = tales.lit(i)
	for i in scene.herbs.size():
		scene.herbs[i].visible = clock.vacant(SECRETS+i) and not g.spirit
	scene.rift.visible = event=="strappo"
	scene.cart.visible = event=="carro"

# --------------------------------------------------------------- the time

func tick(g,dt: float):
	if not ready or g.party:
		return
	# The hour is moved by contrade.gd, for every land at once.
	if g.vite.begun(g):
		since += dt
	var here: Vector3 = g.hero.position
	arrive(g)
	landing = maxf(0.,landing-dt)
	light(g,dt)
	if g.spirit:
		# Fallen here: whoever won stays where it stands, waiting for the body
		# to get up again.
		folk.sleep()
		return
	if not calm(g):
		if inside:
			leave(g)
		return
	var was := inside
	inside = T.within(here)
	if not inside:
		if was:
			leave(g)
		beat -= dt
		if beat<=0.:
			beat = 1.
			turn(g)
		return
	beat -= dt
	if beat<=0.:
		beat = .2
		settle(g)
		turn(g)
		atmosphere(g)
	hunt(g,dt)
	pitch(g,dt)
	happen(g,dt)
	tales.tick(g,dt)
	folk.tick(g,dt)

# Just arrived, by a load or by a road that does not cross the ground. The
# older camps ask it too, before their turn.
func arrive(g):
	var here: Vector3 = g.hero.position
	if last==Vector3.INF or here.distance_to(last)>25.:
		landing = 1.5
	last = here

func leave(g):
	inside = false
	for key in g.foes.keys():
		if key>=FIRST and key<=LAST:
			g.land.road.remove(g,key)
	for one in pools:
		one[2].queue_free()
	pools.clear()
	if event:
		end_event(g,false)
	folk.sleep()

# What the custom house becomes by itself. Never under the eyes of the hero.
func turn(g):
	var away: float = Vector2(g.hero.position.x,g.hero.position.z).distance_to(T.CAMP)
	if away<62. and calm(g):
		return
	if camp==FREED and since>BUILD:
		change(g,REBUILT)
	elif camp==REBUILT and since>lasting and tales.at("dogana")>=tales.DONE:
		change(g,THREATENED)
		if inside:
			g.say("Fumo a est • I Gabellieri sono tornati alla Dogana")
			Foley.play(g.land,"bell",-6.,.6)

func change(g,to: int):
	camp = to
	since = 0.
	if to==THREATENED:
		clock.forget(10600,10699)
	dress(g)
	folk.refresh(g)
	g.save.call_deferred()

# The place is taken, by force or by a trick.
func free_camp(g,how: String):
	if camp not in [HELD,WEAK]:
		return
	mark(how)
	for one in ROLL:
		if one[4] in ["dogana","porta","ronda"]:
			clock.rests[one[0]] = Living.NEVER
	for key in g.foes.keys():
		if key>=FIRST and key<10100:
			g.foes[key].warning.hide()
			g.land.road.remove(g,key)
	praise(15)
	g.path.renown += 3
	change(g,FREED)
	Foley.play(g.land,"bell",0.,.9)
	tales.freed(g)

func burn(g,i: int):
	burnt |= 1<<i
	Foley.play(g.land,"gush",-2.,.6)
	var p: Vector3 = scene.at(T.STORES[i])
	for k in 4:
		g.impact.sparks(g.land,p+Vector3.UP*(.6+k*.5),Color("ff8a3a"))
	if burnt==7 and camp==HELD:
		mark("dogana_affamata")
		for key in [10003,10011,10012,10013]:
			# Those who are not paid or fed go home.
			clock.rests[key] = Living.NEVER
			if g.foes.has(key) and not g.foes[key].alert:
				g.land.road.remove(g,key)
		change(g,WEAK)
		g.say("Tre scorte in fumo • La Dogana è indebolita: metà degli uomini se ne va")
	else:
		g.say("La scorta brucia • %d di 3"%tales.bits(burnt))
		for foe in g.foes.values():
			if foe.get("breed")!=null and foe.key<10100 and foe.actor.position.distance_to(p)<9.5:
				foe.alert = true
		dress(g)

# ------------------------------------------------------------ the enemies

func wanted(g,group: String) -> bool:
	match group:
		"dogana":
			return camp in [HELD,WEAK]
		"porta","ronda":
			return camp==HELD
		"soglia":
			# With the custom house in friendly hands the guards walk the edge.
			return camp not in [FREED,REBUILT] and event!="lupi"
		"fondo","rossa":
			return true
		"veglia":
			return clock.night()>.5 and tales.at("campana")<tales.DONE
		"ritorno":
			return camp==THREATENED
	return false

func settle(g):
	var here := Vector2(g.hero.position.x,g.hero.position.z)
	var came := false
	for one in ROLL:
		var key: int = one[0]
		var gap: float = here.distance_to(one[2])
		var right: bool = wanted(g,one[4]) and not g.onset.hushed(g,one[2])
		if g.foes.has(key):
			var foe = g.foes[key]
			var apart: float = foe.actor.position.distance_to(g.hero.position)
			if not foe.alert and (gap>FAR and apart>FAR or not right and apart>Living.SIGHT):
				g.land.road.remove(g,key)
		elif not came and right and gap<WAKE and clock.vacant(key) and (gap>Living.SIGHT or landing>0. and gap>13.):
			if key==10602 and has("predone_graziato"):
				# One of those who would have come back mends roofs here.
				continue
			came = true
			# Sent away with a sheet of paper, the officer reads it again.
			var back: bool = key==10600 and has("vidone_via") and not has("vidone_morto")
			summon(g,key,Foe.OFFICER if back else one[1],one[2],one[5])

func summon(g,key: int,breed: int,p: Vector2,ground:=[],more:=0,called:="",shape:=-1):
	var spot: Vector3 = g.land.walkable(scene.at(p),scene.at(p))
	var rank: int = mini(g.path.TOP,Ranks.level(g,"valle")+more)
	if key==RED or key in [RED+1,RED+2]:
		rank = clampi(g.path.level()+2,5,g.path.TOP)
	var foe = Foe.new(g.land,key,breed,spot,key,Ranks.force(rank),called if called else TITLES.get(key,""),shape)
	foe.ground = ground
	g.foes[key] = foe
	Ranks.weigh_in(g,foe,rank)
	g.remaining[key] = foe.vital
	if key==RED:
		Ranks.crown(g,foe,[Ranks.FURY,Ranks.BLOOD],"Dente Rosso",3.4)
		foe.name_ = foe.title
	return foe

# One prowler at a time leaves the ring, better from behind.
func hunt(g,dt: float,from:=FIRST,to:=LAST):
	pack_wait -= dt
	var ring := []
	for key in g.foes:
		if key<from or key>to:
			continue
		var foe = g.foes[key]
		if not (foe.wolf or foe.bird) or not foe.alert or foe.root>0. or foe.limp>0. or foe.dart>0.:
			continue
		if foe.turn:
			return
		ring.append(foe)
	if ring.is_empty() or pack_wait>0.:
		return
	pack_wait = 1.3 if ring.size()>1 else .8
	var best = ring[0]
	var least := INF
	for foe in ring:
		var score: float = g.facing.dot((foe.actor.position-g.hero.position).normalized())
		if score<least:
			least = score
			best = foe
	best.turn = true
	best.wait = 0.

# How far eyes reach, by what they can see of the hero: movement, darkness,
# mist, and the trade of whoever learnt to go unseen.
func cover(g) -> float:
	var k := 1.
	if g.pace>.5 or g.ride.active():
		k *= 1.25
	elif g.travel().length()<.05:
		k *= .72
	k *= 1.-.28*clock.night()
	k *= 1.-.4*fog
	if has("voce_nome"):
		k *= .82
	if g.path.vocation in ["ladro","ranger"] or g.path.job in [2,3]:
		k *= .74
	return clampf(k,.35,1.3)

# Half of Vidone gone: two more come out of the tent, pitch on the ground.
func second_half(g,foe):
	g.say("Vidone • «Bruciate tutto. Lo metto in conto a lui!»   Via dalla pece")
	Foley.at(g.land,foe.actor.position,"man_pain",2.,.7)
	for i in 1 if camp==WEAK else 2:
		var key := 10008+i
		if not g.foes.has(key):
			var helper = summon(g,key,Foe.BLADE,T.TENT+Vector2(-1.8,i*2.4-1.2))
			helper.vital = int(helper.vital*.6)
			g.remaining[key] = helper.vital
			helper.alert = true
			helper.set_meta("raised",true)
	for i in 2:
		spill(g,g.land.walkable(foe.actor.position,foe.actor.position+Vector3(sin(i*2.6+1.),0,cos(i*2.6+1.))*3.6))

# The fight starts again from the beginning: so do those he had called.
func first_half(g):
	for key in [10008,10009]:
		if g.foes.has(key):
			g.land.road.remove(g,key)

func spill(g,at: Vector3):
	var flat: Vector3 = land.terra.on(at.x,at.z)
	var mark_: MeshInstance3D = Omen.field(g.land,flat+Vector3.UP*.1,2.3,Omen.FIRE)
	mark_.show()
	pools.append([flat,9.,mark_,0.])

func burning(point: Vector3) -> bool:
	for one in pools:
		if point.distance_to(one[0])<2.3:
			return true
	return false

func pitch(g,dt: float):
	for one in pools.duplicate():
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

# A word for the advice of the slow fight, before the usual ones.
func order(g) -> String:
	if burning(g.hero.position):
		return "Via dalla pece che brucia"
	var f = g.battle_bar.current()
	if f and f.get("breed")!=null and f.cover>0. and f.root<=.15 and f.cracks==0 and not g.duel.singer(g):
		return "Scudo alzato: aspetta, o spezzalo con due crepe"
	return ""

func fell(g,key: int,foe) -> bool:
	if key<FIRST or key>LAST:
		return false
	var at: Vector3 = foe.actor.position
	var kind := "missione"
	for one in ROLL:
		if one[0]==key:
			kind = one[3]
	clock.rest(key,kind)
	var strong: bool = foe.breed in [Foe.OFFICER,Foe.HEAD] or key==RED
	if strong:
		g.path.renown += 3 if foe.breed==Foe.OFFICER or key==RED else 1
		g.say(foe.name_+" cade")
		g.loot.spoils(g,g.loot.CHOSEN,at,18+randi()%8 if foe.breed==Foe.OFFICER else 9,1. if foe.breed==Foe.OFFICER or key==RED and not has("dente_rosso") else g.loot.SOME)
	elif not foe.has_meta("raised"):
		g.loot.spoils(g,g.loot.COMMON,at,0 if foe.wolf else 2+randi()%4,g.loot.SCANT*1.5)
	match foe.breed:
		Foe.PREY:
			Foley.at(g.land,at,"yelp",-3.)
		Foe.OFFICER:
			mark("vidone_morto")
			if camp!=THREATENED:
				free_camp.call_deferred(g,"forza")
	if key==RED:
		mark("dente_rosso")
		praise(6)
	if key>=10600 and key<10700 and not g.foes.keys().any(func(k): return k>=10600 and k<10700):
		defended += 1
		lasting = PEACE*(1.+.5*defended)
		praise(8)
		g.path.renown += 2
		g.satchel.coins = mini(9999,g.satchel.coins+30)
		g.say("La Dogana resta al villaggio • Fama +2 • +30 corone")
		change.call_deferred(g,REBUILT)
	if key>=EVENTS and key<RITE and not g.foes.keys().any(func(k): return k>=EVENTS and k<RITE):
		if event in ["carro","lupi","strappo"]:
			end_event.call_deferred(g,true)
	tales.fell(g,key,foe)
	# The dead stay dead, whatever happens next.
	g.save.call_deferred()
	return true

# Where one wakes up after a defeat.
func refuge(g) -> Vector3:
	if open(g):
		return scene.at(T.INN+Vector2(-5.4,1.2))
	return g.lands.refuge(g.hero.position)

# ---------------------------------------- the camps that were there before

# Seconds left for the camps of all the open lands, kept with the save. They
# rest as long as everything else here, instead of seven minutes of memory.
var neighbours := {}

func pause(g,key: int) -> float:
	var kind: String = "" if g.party else g.vite.kind(g,g.lands.camp_of(key))
	if kind=="":
		return -1.
	clock.rest(key,kind)
	var left: float = clock.rests[key]
	clock.rests.erase(key)
	return left

func remember(g):
	neighbours = {}
	for key in g.lands.rests:
		if g.vite.kind(g,g.lands.camp_of(key)) and g.lands.rests[key]>0.:
			neighbours[key] = Living.short(g.lands.rests[key])

func hand_back(g):
	for key in neighbours:
		g.lands.rests[key] = neighbours[key]

# ----------------------------------------------------- what happens by chance

func happen(g,dt: float):
	if event:
		event_left -= dt
		if event=="tino" and event_step==1 and Vector2(g.hero.position.x,g.hero.position.z).distance_to(T.LIME)<9.:
			end_event(g,true)
		elif event_left<=0. and not (event=="tino" and event_step==1) and not g.duel.fighting:
			end_event(g,event=="nebbia")
		return
	if not open(g) or g.duel.fighting:
		return
	next_event -= dt
	if next_event>0.:
		return
	next_event = clock.rng.randf_range(230.,380.)
	var here := Vector2(g.hero.position.x,g.hero.position.z)
	var list := []
	for id in HAPPENS:
		var p: Vector2 = HAPPENS[id][0]
		var gap := here.distance_to(p)
		if id!="nebbia" and (gap<50. or gap>150.):
			continue
		if id=="strappo" and tales.at("campana")>=tales.DONE or id=="nebbia" and clock.night()<.6 or id=="tino" and (clock.night()>.4 or here.distance_to(folk.spot("tino"))<22. or tales.at("campana") in [3,4]) or id=="carro" and camp in [FREED,REBUILT] and clock.rng.randf()<.6:
			continue
		list.append(id)
	var id := clock.fresh(list)
	if id:
		start_event(g,id)

func start_event(g,id: String):
	event = id
	event_step = 0
	event_at = HAPPENS[id][0]
	event_left = HAPPENS[id][1]
	clock.note(id)
	match id:
		"carro":
			scene.cart.position = scene.at(event_at)
			for i in 3:
				summon(g,EVENTS+i,Foe.BLADE if i else Foe.HEAD,event_at+[Vector2(-2.6,2.4),Vector2(2.4,2.8),Vector2(.5,-3.2)][i],[],0,"Capo dei predoni" if i==0 else "Predone")
			g.say("Grida sulla strada delle vigne • Qualcuno ha fermato il carro di Sabina")
			Foley.play(g.land,"woman_pain",-8.)
		"lupi":
			for i in 3:
				summon(g,EVENTS+i,Foe.PREY,event_at+Vector2(-2.+i*2.,1.5*(i%2)),[event_at,Vector2(-22,86),Vector2(-20,93)])
			g.say("Ululati vicini • Il branco è uscito dal bosco, verso le case")
			Foley.play(g.land,"howl",-5.)
		"strappo":
			var far := TEARS.filter(func(p): return Vector2(g.hero.position.x,g.hero.position.z).distance_to(p)>50.)
			event_at = far[clock.rng.randi()%far.size()] if far else event_at
			scene.rift.position = scene.at(event_at)
			summon(g,EVENTS,Foe.ECHO,event_at+Vector2(1.6,0),[],1)
			g.say("L’aria si strappa • Una luce fredda, "+("nel bosco" if event_at.x<0. else "verso le vigne"))
			Foley.play(g.land,"echo",-4.,.5)
		"tino":
			# He went in a while ago: nobody saw him go.
			folk.state.tino.place = "perso"
			folk.state.tino.path = []
			folk.state.tino.at = tales.LOST
			g.say("Una donna chiama un nome • Tino è entrato nel bosco e non è tornato")
		"nebbia":
			g.say("La nebbia sale dal fiume • Si vede poco, e si è visti poco. Le erbe rendono il doppio")
		"pellegrino":
			g.say("Un viandante si è fermato dove comincia il bosco")
	dress(g)
	folk.refresh(g)

func end_event(g,good: bool):
	var id := event
	event = ""
	event_left = 0.
	for key in g.foes.keys():
		if key>=EVENTS and key<RITE and (not g.foes[key].alert or not inside):
			g.land.road.remove(g,key)
	var before: int = g.satchel.coins
	match id:
		"carro":
			if good:
				praise(5)
				g.path.renown += 1
				g.satchel.coins = mini(9999,before+25)
				mark("carro_salvato")
				g.say("Sabina • «Le ruote girano ancora. Anch’io.»   +25 corone • Al mercato ti farà un prezzo")
			else:
				wares_shut = clock.days+1
				praise(-2)
				if inside:
					g.say("Il carro di Sabina è stato svuotato • Domani il banco resterà chiuso")
		"lupi":
			if good:
				praise(4)
				g.satchel.coins = mini(9999,before+15)
				g.say("Il branco non è arrivato alle case • +15 corone")
			else:
				mark("capre_prese")
				if inside:
					g.say("Il branco è tornato nel bosco • Manca una capra")
		"strappo":
			if good:
				praise(2)
				g.path.renown += 1
				g.satchel.tonics = mini(9,g.satchel.tonics+1)
				g.say("Lo strappo si richiude • Resta un tonico, tiepido • Fama +1")
		"tino":
			if good:
				praise(6)
				mark("tino_salvato")
				g.path.renown += 1
				g.say("Tino corre a casa • «Mi sono perso solo un po’!»   Fama +1")
			elif inside:
				g.say("Le guardie hanno trovato Tino • Sta bene, e non ha intenzione di dire dov’era")
	if not good:
		next_event = maxf(next_event,120.)
	dress(g)
	folk.refresh(g)

# ------------------------------------------------------------ the light

# Morning, noon, evening and night as four lights laid over the one the story
# has chosen. Only here: whoever leaves finds the light that was there.
const HOURS := [
	[0.,Color(.62,.72,1.),.8,Color(.72,.8,1.05)],[5.2,Color(.66,.74,1.),.85,Color(.78,.84,1.05)],
	[7.,Color(1.3,.94,.74),1.35,Color(1.12,1.,.95)],[10.,Color(1.16,1.12,1.05),2.1,Color(1.3,1.3,1.24)],
	[16.,Color(1.2,1.1,.98),2.,Color(1.28,1.24,1.16)],[18.8,Color(1.42,.86,.6),1.35,Color(1.14,.94,.9)],
	[20.6,Color(.8,.74,1.),.95,Color(.86,.86,1.06)],[24.,Color(.62,.72,1.),.8,Color(.72,.8,1.05)]]

func sun() -> Array:
	for i in HOURS.size()-1:
		if clock.hour<HOURS[i+1][0]:
			var a: Array = HOURS[i]
			var b: Array = HOURS[i+1]
			var k: float = (clock.hour-a[0])/(b[0]-a[0])
			return [a[1].lerp(b[1],k),lerpf(a[2],b[2],k),a[3].lerp(b[3],k)]
	return [HOURS[0][1],HOURS[0][2],HOURS[0][3]]

func keep():
	base = [land.moon.light_color,land.moon.light_energy,land.atmosphere.ambient_light_color,land.atmosphere.fog_light_color]

func light(g,dt: float):
	var here: Vector3 = g.hero.position
	var on := 0.
	if calm(g) and T.within(here):
		on = smoothstep(62.,74.,here.z)*smoothstep(118.5,112.,here.z)*smoothstep(170.,156.,absf(here.x))
	elif calm(g):
		on = g.vite.daylight(here)
	if on<=0. and lent<=0.:
		return
	if base.is_empty():
		keep()
	lent = move_toward(lent,on,dt*.8) if on>0. else 0.
	fog = move_toward(fog,maxf(1. if event=="nebbia" else 0.,g.vite.misty(g)),dt*.25) if on>0. else 0.
	paint_sky(0. if lent<=0. else lent*(1.-clock.night()))
	if lent<=0.:
		land.moon.light_color = base[0]
		land.moon.light_energy = base[1]
		land.atmosphere.ambient_light_color = base[2]
		land.atmosphere.ambient_light_energy = land.FILL_FORCE
		if calm(g) and here.z<118.:
			land.atmosphere.fog_light_color = base[3]
			land.atmosphere.fog_density = g.land.HAZE
		base = []
		return
	var now := sun()
	land.moon.light_color = base[0].lerp(base[0]*now[0],lent)
	land.moon.light_energy = base[1]*lerpf(1.,now[1],lent)
	land.atmosphere.ambient_light_color = base[2].lerp(base[2]*now[2],lent)
	# By day the whole sky gives light: shadows are shadows, not holes.
	land.atmosphere.ambient_light_energy = land.FILL_FORCE*(1.+3.6*lent*(1.-clock.night()))
	var red := smoothstep(22.,9.,Vector2(here.x,here.z).distance_to(T.RED))
	var veil_: Color = base[3]*now[2]
	land.atmosphere.fog_light_color = base[3].lerp(veil_,lent).lerp(Color("5a2024"),red*.7).lerp(Color("5f6b80"),fog*.5)
	if absf(here.x)<=14. or here.z< -150.:
		# Out in the open lande.gd sets the density first, and it is stretched.
		land.atmosphere.fog_density = g.land.HAZE*lerpf(1.,lerpf(1.,.72,1.-clock.night()),lent)
	land.atmosphere.fog_density *= 1.+1.5*fog+1.1*red

# The sky is drawn again only when it has changed enough to be seen.
var painted := 0
func paint_sky(day: float):
	var step_ := roundi(day*40.)*100+roundi(20.*maxf(smoothstep(2.2,.4,absf(clock.hour-6.8)),smoothstep(2.6,.5,absf(clock.hour-18.6))))
	if step_==painted or step_<100 and painted<100:
		return
	painted = step_
	var above: ShaderMaterial = land.atmosphere.sky.sky_material
	above.set_shader_parameter("daylight",(step_/100)/40.)
	above.set_shader_parameter("ember",(step_%100)/20.)

# Things that need no more than five looks a second.
func atmosphere(g):
	var here: Vector3 = g.hero.position
	var dark := clock.night()
	for l in scene.evening:
		l.visible = dark>.12
		l.light_energy = l.get_meta("force")*dark
	for key in g.foes:
		if key>=FIRST and key<=LAST:
			folk.shade(g.foes[key].actor,g.foes[key].actor.position.distance_to(here)<17.)
	var woods: bool = here.x<-24. and here.x>-150. and here.z>78.
	scene.flies.emitting = woods and dark>.45 and g.quality.choice!=3
	if scene.flies.emitting:
		scene.flies.position = here+Vector3.UP*1.3
	scene.mist.emitting = Vector2(here.x,here.z).distance_to(T.RED)<80.
	for i in scene.herbs.size():
		scene.herbs[i].visible = clock.vacant(SECRETS+i)

# ---------------------------------------------------------- hands on things

func herb(g) -> int:
	for i in scene.HERBS.size():
		if clock.vacant(SECRETS+i) and g.near(scene.at(scene.HERBS[i]),1.9):
			return i
	return -1

func secret(g) -> int:
	for i in HIDDEN.size():
		if not found&(1<<i) and g.near(scene.at(HIDDEN[i][1]),2.6):
			return i
	return -1

func supply(g) -> int:
	if camp==HELD:
		for i in 3:
			if not burnt&(1<<i) and g.near(scene.at(T.STORES[i]),2.7):
				return i
	return -1

func verb(g) -> String:
	if not calm(g) or not T.within(g.hero.position):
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
	if supply(g)>=0:
		return "Brucia"
	if herb(g)>=0:
		return "Raccogli"
	if secret(g)>=0:
		return ["Fruga","Solleva","Guarda","Scava"][secret(g)]
	return ""

func interact(g,alt: bool) -> bool:
	if not calm(g) or not T.within(g.hero.position):
		return false
	if alt:
		return false
	var who: String = folk.at_hand(g)
	if tales.verb(g) and not (who and tales.news(g,who)=="?"):
		tales.interact(g)
	elif folk.verb(g):
		folk.interact(g)
	elif supply(g)>=0:
		burn(g,supply(g))
	elif herb(g)>=0:
		var i := herb(g)
		var n := 2 if fog>.4 or has("voce_dorme") or g.path.vocation=="druido" else 1
		herbs = mini(99,herbs+n)
		clock.rest(SECRETS+i,"erbe")
		scene.herbs[i].hide()
		Foley.play(g.land,"cloth",-5.,1.4)
		g.say("Erba di luna • Ne hai %d   •   Tre fanno un tonico, da Sabina o alla locanda"%herbs)
	elif secret(g)>=0:
		uncover(g,secret(g))
	else:
		return false
	return true

func uncover(g,i: int):
	found |= 1<<i
	praise(1)
	Foley.play(g.land,"open",-2.,.8)
	match i:
		0:
			g.satchel.coins = mini(9999,g.satchel.coins+28)
			g.say("Nel tronco, un sacchetto e un biglietto • «Per la dote di Ines. Non dirlo a Lapo.»   +28 corone")
		1:
			var id: int = g.loot.choose(g.loot.CHOSEN)
			g.loot.gain(g,id)
			g.say("Sotto la botola, una cassa asciutta • "+g.loot.FINDS[id][0])
		2:
			g.atlas.reveal(scene.at(T.HILL),70.)
			g.path.renown += 1
			g.say("Dal poggio si vede tutto il bosco • Mappa rivelata • Fama +1")
		3:
			mark("fossa_scavata")
			g.satchel.tonics = mini(9,g.satchel.tonics+1)
			g.say("Sotto la croce, una bisaccia e un nome inciso • «Ennio, di Valbruma». Ma la fossa è vuota.   Un tonico")

# ----------------------------------------------------------- the diary

func journal(g) -> Dictionary:
	var n: int = tales.bits(found)
	return {"id":"Viva","icon":"water-well","tint":"4f86a0","title":"Valbruma viva","line":"%s • Dogana: %s • Luoghi nascosti %d/4"%[standing(),STATES[camp].to_lower(),n],
		"more":"Sono le %02d:%02d. "%[int(clock.hour),int(fmod(clock.hour,1.)*60.)]+["A est i Gabellieri tengono la Dogana. Si possono affrontare, affamare bruciando le tre scorte, o ingannare.","Senza scorte metà degli uomini se n’è andata. Vidone resta.","La Dogana è vuota. Il villaggio sta decidendo che cosa farne.","Alla Dogana si costruisce: un mulino a braccia e un tetto per i viandanti.","I Gabellieri sono tornati alla Dogana. Chi lavorava lì è scappato."][camp]+" A ovest c’è il bosco dei nati, un albero per ogni bambino del villaggio. In fondo, dove la nebbia è rossa, non va nessuno."+("  Hai %d erbe di luna."%herbs if herbs else ""),"on":false,"pips":[n,4]}
