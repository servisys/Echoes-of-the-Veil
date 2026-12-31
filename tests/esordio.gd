extends SceneTree

# The first chapters: each is walked from its first page to Mira by somebody
# who follows what the screen says, on foot and with real fights; then what is
# kept, what a new character starts with and what older journeys keep.
# "-- --table" prints how long each stretch took.
const T = preload("res://esordio_testi.gd")
const Onset = preload("res://esordio.gd")
const Heroes = preload("res://heroes.gd")
const Guide = preload("res://combat_guide.gd")
const STEP := 1./30.
# The peoples that came later: tests/esordio_sud.gd and tests/esordio_strada.gd.
const LATER := [[5,"barbaro",1],[6,"ladro",0],[7,"burattinaio",1],[8,"guerriero",0],[9,"ranger",1],[10,"paladino",0],[11,"druido",1]]
var g
# tests/esordio_nano.gd plays the longest one, so that both can run together.
var label := "esordio"
var people := ""
# Only the chapters, without what is the same for everybody.
var brief := false
var words := 0
var falls := 0

func _initialize():
	run.call_deferred()

func open(file: String):
	g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)

func answer(i:=0):
	var list: Array = g.panel.find_children("*","Button",true,false)
	var text = g.panel.find_child("Words",true,false)
	if text:
		words += text.text.length()
	list[mini(i,list.size()-1)].pressed.emit()

func press(key: int):
	if key in [KEY_5,KEY_6,KEY_7]:
		g.battle_bar.activate(4+key-KEY_5)
	elif key in [KEY_8,KEY_9]:
		g.battle_bar.activate(key)
	elif key:
		g.action(key)

# One moment of somebody who does what the screen asks.
var side := 0.
var hand := -1.
var from := Vector3.ZERO
var beat := 0.
func live():
	var d = g.duel
	var here: Vector3 = g.hero.position
	var way := Vector3.ZERO
	var foe = null
	for f in g.foes.values():
		if f.alert and f.actor.position.distance_to(here)<20. and not f.get("fled") and (not foe or f.actor.position.distance_to(here)<foe.actor.position.distance_to(here)):
			foe = f
	if foe:
		if not g.battle_bar.current():
			g.battle_bar.selected = foe.actor.get_instance_id()
		foe = g.battle_bar.current() if g.battle_bar.current() else foe
		if Guide.exposed(g,here) and g.foes.values().any(func(x): return x.wind>0. and x.contains(here) and x.wind<x.duration*.72):
			way = Guide.exit_vector(g)
		elif foe.actor.position.distance_to(here)>d.reach(g,foe)-.3 or d.tactical and not d.sight(g,here,foe.actor.position):
			way = foe.actor.position-here
		if d.casting.is_empty() and d.gcd<=0. and d.advised:
			press(d.advised)
	elif g.onset.going() and g.onset.plan().kind=="sneak" and unseen()!=null:
		way = unseen()
	elif g.onset.going() and g.onset.plan().kind=="tune":
		# Who has listened knows which bell comes next.
		var p: Dictionary = g.onset.plan()
		var bell: Vector3 = g.onset.ground(p.marks[p.tune[g.onset.marks]].x,p.marks[p.tune[g.onset.marks]].y)
		g.objective()
		if here.distance_to(bell)<1.6:
			g.action(KEY_E)
		else:
			way = bell-here
	else:
		g.objective()
		g.speaker.follow(g)
		if g.quest.ready_here and g.quest.keys:
			var key: int = g.quest.keys[0]
			if key==KEY_E:
				assert(g.speaker.verb!="Agisci","no word on the button at %d"%g.onset.step)
			g.action(key)
		else:
			var goal: Vector3 = g.next_point()
			if g.quest.destination.distance_to(here)>.8:
				way = goal-here
	way = way.slide(Vector3.UP)
	beat += STEP
	if beat>.6:
		beat = 0.
		# A trunk may stand between, also on the way to an enemy.
		if way and from.distance_to(here)<.7 and (not foe or foe.actor.position.distance_to(here)>d.reach(g,foe)+1.):
			side = .8
			# Now on one hand, now on the other: a bank may close the first.
			hand = -hand
		from = here
	if side>0.:
		side -= STEP
		way = way.rotated(Vector3.UP,1.2*hand)
	g.stick = Vector2(way.x,way.z).normalized().rotated(g.yaw) if way else Vector2.ZERO
	g._physics_process(STEP)

# Who walks where no lantern will look in the next moments: null when there is
# nothing to be afraid of, or when what is wanted is at hand.
func unseen():
	var o = g.onset
	var p: Dictionary = o.plan()
	var here := Vector2(g.hero.position.x,g.hero.position.z)
	if o.at_hand(g)>=0 or o.places().is_empty() or not p.lamps.any(func(l): return o.lantern(l).distance_to(here)<16.):
		return null
	g.objective()
	var to: Vector3 = g.next_point()-g.hero.position
	var goal := here+Vector2(to.x,to.z).limit_length(9.)
	var best := Vector2.ZERO
	var least := INF
	var now: float = o.pulse
	for k in 17:
		var dir := Vector2.from_angle(k*TAU/16.) if k else Vector2.ZERO
		var cost := INF
		var fear := 0.
		for i in 9:
			o.pulse = now+i*.2
			var at := here+dir*5.*.2*i
			cost = minf(cost,at.distance_to(goal)+.02*i)
			for l in p.lamps:
				var near: float = o.lantern(l).distance_to(at)
				if near<o.SEEN+.9:
					fear += 40.*(o.SEEN+1.4-near)
			if g.land.terra.blocked(Vector3(at.x,0,at.y)):
				fear += 30.
		o.pulse = now
		cost += fear
		if cost<least:
			least = cost
			best = dir
	return Vector3(best.x,0,best.y)

# The answers that a riddle wants, by page.
const RIGHT := {"riddle":1,"dead_name":1,"feral_name":1,"man_circle":1,"dwarf_name":1,"pog_riddle":1,"tro_word":2,"borc_name":1,"bgob_name":2,"bpog_name":1,"bfer_name":2,"bmez_name":1,"briv_name":2,"btro_name":2}
const CHOICES := ["carve","free","mute","plate","hammer","dead_end","elf_end","feral_end","man_end","dwarf_end","orc_soup","gob_share","pog_end","fer_name","mez_bud","riv_bag","tro_name","borc_end","bgob_end","bpog_end","bfer_end","bmez_end","briv_end","btro_end"]

func play(race: int,vocation: String,pick: int,table: bool,back:=false) -> float:
	var o = g.onset
	var clock := 0.
	var last := 0
	var since := 0.
	var goal: int = o.HOMED if back else o.DONE
	words = 0
	falls = 0
	while o.step!=goal and clock<700. and clock-since<260.:
		if g.panel:
			var page: String = o.plan().get("page","") if o.told and o.going() else ""
			answer(RIGHT.get(page,pick if page in CHOICES else 0))
		elif g.passage.walking:
			falls += 1
			g.interact(true)
			assert(o.on(g) and not o.standing(g))
		else:
			live()
			clock += STEP
			# What the step speaks of is really there.
			if o.going() and o.told and o.step==last:
				var here: Dictionary = o.plan()
				if here.kind=="march" and o.marks and not o.scene.banners.any(func(b): return b[0].visible and b[0].position.distance_to(o.ground(o.walker.x,o.walker.y))<1.):
					assert(false,"no banner at %d"%o.step)
				if here.kind=="fish":
					assert(o.scene.floats.any(func(b): return o.scene.beside(b[1],here.at)) or here.verb=="Gira")
				if here.kind=="tune":
					assert(o.scene.bells.filter(func(b): return here.marks.any(func(q): return o.scene.beside(b[3],q))).size()==3)
		if o.step!=last:
			if table and last:
				print("  %d  %.0f s, life %d, at %.0f %.0f"%[last,clock-since,g.health,g.hero.position.x,g.hero.position.z])
			last = o.step
			since = clock
	assert(o.step==goal,"stuck at step %d, %s, %s, %s %s"%[o.step,g.hero.position,g.quest.instruction,o.burning,g.foes.keys().map(func(k): return [k,g.foes[k].actor.position,g.remaining[k]])])
	print("%s %s%s: %.0f s on foot and fighting, %d falls, %d letters, level %d"%[T.RACES[race].trial,vocation," back home" if back else "",clock,falls,words,g.path.level()])
	return clock

func run():
	var table := "--table" in OS.get_cmdline_user_args()
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--class="):
			only = a.get_slice("=",1)
		if a.begins_with("--race="):
			people = a.get_slice("=",1)
	Heroes.folder = "user://esordio-%d"%Time.get_ticks_usec()
	var seat := 0
	for plan in [[T.DEAD,"negromante",0],[T.ELF,"ranger",1],[T.FERAL,"ranger",0],[T.MAN,"guerriero",1],[T.DWARF,"chierico",0]]+LATER:
		var race: int = plan[0]
		if not T.RACES[race].trial in people.split(",") if people else race>=T.DWARF and race!=T.FERAL and race!=T.DEAD:
			continue
		var vocation: String = only if only else plan[1]
		assert(Heroes.create(seat,"Prova",race,0,vocation))
		seat += 1
		open(Heroes.path(seat-1))
		# From where it wakes, a character can still be carried to another device.
		g.who = "Prova"
		assert(g.save() and Heroes.inspect(Heroes.encode(Heroes.read(Heroes.path(seat-1))),g.snapshot()))
		await process_frame
		var o = g.onset
		assert(o.step==1 and not o.told and g.hero.position.distance_to(o.ground(T.RACES[race].home.x,T.RACES[race].home.y))<.1)
		g.duel.begin(g,null)
		# No camp of the open lands wakes along the road.
		for spec in g.lands.CAMPS+g.lands.LAIRS:
			assert(o.hushed(g,spec[0])==(spec[0].distance_to(T.RACES[race].home)<o.HOME or T.RACES[race].road.any(func(q): return spec[0].distance_to(q)<o.HUSH)))
		var time := play(race,vocation,plan[2],table)
		# A floor against a chapter that skips steps: the fights vary by 20 seconds.
		assert(time>(130. if race<5 else 95.),"too short: %.0f s"%time)
		assert(g.stage==1 and g.foes.size()>=3 and g.path.renown>=2 and o.pick==plan[2]+1)
		assert(g.near(g.land.MIRA) and not o.on(g) and not g.lands.CAMPS.any(func(c): return o.hushed(g,c[0])))
		assert(g.loot.owned.any(func(n): return n>0))
		# Kept, and read again.
		g.save()
		var file: String = g.file
		g.free()
		open(file)
		assert(g.onset.step==Onset.DONE and g.onset.pick==plan[2]+1 and g.stage==1)
		g.free()
	if brief:
		print("PASS "+label)
		quit()
		return
	# Halfway, saved at every step and opened again: nothing is lost.
	for race in T.RACES:
		for step in range(1,T.RACES[race].steps.size()+1):
			var data := ConfigFile.new()
			data.set_value("esordio","race",race)
			data.set_value("esordio","step",step)
			data.set_value("esordio","told",true)
			data.set_value("esordio","marks",1)
			data.set_value("hero","position",Onset.home(race))
			var file := "user://esordio-meta.cfg"
			data.save(file)
			open(file)
			assert(g.onset.step==step and g.onset.on(g))
			assert(g.objective()!="" and g.quest.chapter.begins_with(T.RACES[race].title))
			assert(g.waypoint().distance_to(g.quest.destination)<1. or g.onset.plan().kind=="watch")
			assert(preload("res://quests.gd").list(g)[0].id=="Story")
			g.free()
			break
	# Who was made before the chapters existed stays where it was.
	assert(Heroes.create(7,"Umano",0,0,"guerriero"))
	var old: ConfigFile = Heroes.read(Heroes.path(7))
	old.erase_section("esordio")
	old.set_value("hero","position",preload("res://valley.gd").START)
	assert(Heroes.write(Heroes.path(7),old))
	open(Heroes.path(7))
	assert(g.onset.step==0 and g.hero.position==g.land.START and not g.onset.on(g))
	g.free()
	# Mira lets one stay, and lets one go back.
	assert(Heroes.create(8,"Fretta",T.ELF,0,"mago"))
	open(Heroes.path(8))
	g.onset.told = true
	g.hero.position = g.land.MIRA+Vector3(0,0,2)
	g.interact()
	answer(0)
	assert(g.stage==0 and g.onset.step==1)
	g.interact()
	answer(1)
	assert(g.stage==0 and g.onset.step==Onset.DONE)
	g.interact()
	assert(g.stage==1)
	g.free()
	# Beaten in the middle of a watch: one gets up along the road, whoever won
	# is gone and the watch can be begun again.
	open("")
	await process_frame
	g.close()
	g.onset.rehearse(g,T.DEAD)
	g.duel.welcomed = true
	var o = g.onset
	o.told = true
	o.step = o.turn("watch")
	o.refresh(g)
	g.hero.position = g.land.terra.on(236,81)
	g.interact()
	assert(o.burning==0.)
	for i in 1500:
		g.stick = Vector2.ZERO
		g.health = mini(g.health,1)
		g._physics_process(STEP)
		if g.passage.walking:
			break
	assert(g.passage.walking,"%s %s %s %s"%[o.burning,g.health,g.foes.keys(),g.panel])
	for i in 1500:
		if not g.passage.walking:
			break
		g.interact(true)
		g._physics_process(STEP)
	assert(not o.standing(g) and o.burning<0. and o.down==0 and o.step==o.turn("watch"))
	assert(g.hero.position.distance_to(o.home(T.DEAD))<60. and o.target(g).distance_to(g.land.terra.on(236,81))<.5)
	g.free()
	print("PASS "+label)
	quit()
