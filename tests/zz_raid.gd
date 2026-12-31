extends SceneTree

# The first raid, played from the door to the spoils by a player who follows
# the advice on the screen, once for each role. "-- --only=mago" takes one
# class, "--careless" a player who ignores the marks and the orders, "--table"
# prints the measures, "--seeds=5" repeats every fight.
const Guide = preload("res://combat_guide.gd")
const Scene = preload("res://raid_scena.gd")
const Raid = preload("res://raid.gd")
const STEP := 1./30.
var g
var bad := []

func _initialize():
	run.call_deferred()

func option(name: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"+name):
			return a.get_slice("=",1)
	return ""

func check(what: String,good: bool):
	if not good:
		bad.append(what)
		print("FAIL ",what)

func press(key: int):
	if key in [KEY_5,KEY_6,KEY_7]:
		g.battle_bar.activate(4+key-KEY_5)
	elif key in [KEY_8,KEY_9,KEY_5+5,KEY_5+6]:
		g.battle_bar.activate(key)
	elif key:
		g.action(key)

func world(file: String):
	if g:
		g.free()
	g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame

# One attempt. The careless one never leaves a mark and never runs anywhere.
func fight(id: String,careless:=false) -> Dictionary:
	var r = g.raid
	r.trial = true
	g.close()
	if not r.on():
		r.cast(g,id)
		await process_frame
		g.close()
	r.start(g)
	var clock := 0.
	var lowest := 100
	var downs := {}
	var phases := [0.,0.,0.]
	var marks := {}
	var fed := 0
	var was_left := 0
	# "--slip=30": three marks in ten are seen too late.
	var slip := float(option("slip"))/100.
	var blind := false
	var heavy := 0.
	while clock<700. and r.step==r.FIGHT:
		var f = g.battle_bar.current()
		var here: Vector3 = g.hero.position
		var way := Vector3.ZERO
		if not r.slags.is_empty() and r.role(g)!="Tank" and not careless:
			var slag = r.slags.values()[0]
			if f==r.boss:
				g.battle_bar.selected = slag.actor.get_instance_id()
				f = slag
		var now: float = r.boss.wind if r.boss else 0.
		if now>heavy:
			blind = randf()<slip
		heavy = now
		if careless or blind and now>0.:
			if f and f.actor.position.distance_to(here)>g.duel.reach(g,f)-.3:
				way = f.actor.position-here
		elif r.boss and r.boss.ringing() and r.choice>=0:
			if not r.sheltered(here):
				way = Scene.refuge(r.choice)-here
		elif Guide.exposed(g,here):
			way = Guide.exit_vector(g)
		elif r.fallen() and r.hand<=0.:
			way = r.fallen().body.position-here
			if r.verb(g)=="Rialza":
				way = Vector3.ZERO
				g.action(KEY_E)
		elif f and f.actor.position.distance_to(here)>g.duel.reach(g,f)-.3:
			way = f.actor.position-here
			if Guide.exposed(g,here+way.normalized()*.5):
				way = Vector3.ZERO
		g.stick = Vector2(way.x,way.z).normalized().rotated(g.yaw) if way else Vector2.ZERO
		if g.duel.casting.is_empty() and g.duel.advised and g.duel.gcd<=0.:
			press(g.duel.advised)
		g._physics_process(STEP)
		clock += STEP
		if OS.has_environment("DBG") and r.boss:
			if fmod(clock,3.)<STEP*1.01 or r.boss.ringing():
				print("T %.1f f%d hp %d mana %.0f adv %s cast %s key %s left %s sheltered %s way %s pos %s slags %d sel %s ring %s deny %s"%[clock,r.phase,g.health,g.duel.amount(g),g.duel.advised,g.duel.casting.get("key",0),g.duel.gcd,g.remaining.get(r.boss.key),r.sheltered(here) if r.choice>=0 else "-",way,here,r.slags.size(),f.key if f else 0,r.boss.ringing(),g.duel.refused_])
		if r.boss:
			if g.remaining[r.boss.key]>was_left+300 and was_left:
				fed += 1
			was_left = g.remaining[r.boss.key]
		phases[r.phase] += STEP
		lowest = mini(lowest,g.health)
		for m in r.mates:
			if "--trace" in OS.get_cmdline_user_args():
				var was: float = marks.get(m.name_,100.)
				if m.life<was-.5:
					print("%5.1f %s -%d (%d) fase %d %s"%[clock,m.name_,was-m.life,m.life,r.phase,r.boss.move[0] if r.boss and r.boss.move else ""])
				marks[m.name_] = m.life
			if m.down():
				downs[m.name_] = downs.get(m.name_,0.)+STEP
	g.stick = Vector2.ZERO
	return {"won":r.step==r.WON,"fed":fed,"time":clock,"phases":phases.map(func(t): return roundi(t)),"lowest":lowest,"downs":downs,"left":roundi(r.least*100.),"saved":r.saved,"bells":r.bits(),"tonics":g.satchel.tonics}

func trial():
	await world("user://raid-%d.cfg"%Time.get_ticks_usec())
	g.land.road.rehearse(g,"raid")
	g.file = ""
	if option("fame"):
		g.path.renown = int(option("fame"))
	g.duel.begin(g,null)

func roles():
	var only := option("only")
	var careless := "--careless" in OS.get_cmdline_user_args()
	for id in [only] if only else ["guerriero","chierico","ladro","mago"]:
		for n in maxi(1,int(option("seeds"))):
			await trial()
			seed(hash(id)+n)
			var before: int = g.path.renown
			var r: Dictionary = await fight(id,careless)
			if "--table" in OS.get_cmdline_user_args():
				print("%-10s %s %4d s  fasi %s  vita min %d  a terra %s  resta %d%%  rialzato %s  campane %d  scorie tornate %d"%[id,"vinto" if r.won else "PERSO",r.time,r.phases,r.lowest,str(r.downs),r.left,r.saved,r.bells,r.fed])
			if careless or option("seeds") or option("slip"):
				continue
			check(id+" wins",r.won)
			check(id+" takes a fair time: %d"%r.time,r.time>150. and r.time<480.)
			check(id+" earns fame",g.path.renown==before+Raid.FAME)
			if r.won:
				spoils()

# One thing of the raid lies on the ground, and nobody can lose it.
func spoils():
	var things: Array = g.loot.ground.filter(func(item): return item.id>=0)
	check("one thing",things.size()==1)
	var id: int = things[0].id
	check("epic or legendary",g.loot.FINDS[id][2]>=3)
	var had: int = g.loot.owned[id]
	var kept: ConfigFile = g.snapshot()
	check("the save keeps the door",kept.get_value("hero","position").distance_to(g.raid.door(g))<.1)
	check("the save keeps the thing",kept.get_value("loot","ground").any(func(row): return row[0]==id and row[3]!=0))
	check("no enemy of the hall is saved",kept.get_value("battle","remaining").keys().all(func(key): return key<Raid.FIRST))
	g.raid.leave(g)
	check("out",not g.raid.on() and g.hero.position.distance_to(g.raid.door(g))<.1 and g.raid.scene.stage==null)
	check("the thing comes along",g.loot.owned[id]==had+1)
	check("no company outside",g.raid.mates.is_empty())
	for i in 30:
		g._physics_process(STEP)

func odds():
	var count := {}
	seed(5)
	for i in 6000:
		var id := Raid.prize()
		count[id] = count.get(id,0)+1
	check("only the pool",count.size()==Raid.SPOILS.size())
	var total := 0
	for row in Raid.SPOILS:
		total += row[1]
		check("odds of %d"%row[0],absf(count.get(row[0],0)/60.-row[1])<2.)
		check("quality of %d"%row[0],g.loot.FINDS[row[0]][2] in [3,4])
	check("a hundred",total==100)

# The walls of the hall, the rules of the bells, defeat and the door.
func rules():
	await trial()
	var r = g.raid
	r.cast(g,"ladro")
	await process_frame
	check("the page of the company",g.panel!=null)
	g.close()
	check("three companions",r.mates.map(func(m): return m.id)==["oreste","ilde","nerio"])
	check("not twice",not g.descent.level)
	g.descent.enter(g,1)
	check("no descent from here",g.descent.level==0)
	# Nobody leaves the walls, whatever the push.
	for i in 40:
		var way := Vector3.FORWARD.rotated(Vector3.UP,i*TAU/40.)
		var at: Vector3 = Scene.C
		for j in 90:
			at = g.land.walkable(at,at+way*.3)
		var v: Vector3 = at-Scene.C
		check("walls %d"%i,Vector2(v.x,v.z).length()<=Scene.RADIUS+.01 or absf(v.x)<=Scene.WIDE and v.z<=Scene.END)
		for bell in Scene.BELLS:
			check("bells %d"%i,v.distance_to(bell)>=Scene.GIRTH-.01)
	r.start(g)
	check("closed in",g.land.walkable(Scene.C+Vector3(0,0,15.),Scene.C+Vector3(0,0,17.)).z<Scene.C.z+Scene.RADIUS+.1)
	# He stops at every change, however strong the blow.
	g.arts.hit(g,r.boss.key,99999.)
	check("first change",g.remaining[r.boss.key]==ceili(r.boss.vital*Raid.TURNS[0]) or g.remaining[r.boss.key]==int(r.boss.vital*Raid.TURNS[0]))
	g._physics_process(STEP)
	check("second phase",r.phase==1)
	for i in 70:
		g._physics_process(STEP)
	check("the slag comes",r.slags.size()==2)
	var low: int = g.remaining[r.boss.key]
	r.melt(g,r.slags.values()[0])
	check("it heals him, never past the change",g.remaining[r.boss.key]>=low and g.remaining[r.boss.key]<=r.boss.vital*Raid.TURNS[0])
	g.arts.hit(g,r.boss.key,99999.)
	g._physics_process(STEP)
	check("third phase",r.phase==2)
	# The stroke: safe behind a bell, not elsewhere, and dodging does not help.
	for m in r.mates:
		m.life = 100.
	r.boss.root = 0.
	r.boss.wind = 0.
	r.toll = 0.
	g.health = 100
	g._physics_process(STEP)
	check("it rings",r.boss.ringing())
	g.duel.interrupt(g)
	r.boss.stagger()
	check("nothing stops it",r.boss.ringing())
	check("the middle is not safe",r.boss.contains(Scene.C+Vector3(3,0,0)))
	check("behind a bell it is",not r.boss.contains(Scene.refuge(0)))
	check("the screen says so",g.duel.Lore.advise(g)[1].contains("campana"))
	g.hero.position = Scene.refuge(r.choice)
	var life: int = g.health
	for i in 200:
		if not (r.boss and r.boss.ringing()):
			break
		g._physics_process(STEP)
	check("safe",g.health>life-25)
	check("the company is safe",r.mates.all(func(m): return m.life>40.))
	check("a bell cracks",r.bits()==3)
	r.toll = 0.
	r.boss.wind = 0.
	r.boss.root = 0.
	g._physics_process(STEP)
	g.hero.position = Scene.C+Vector3(4,0,0)
	g.health = 100
	r.saved = true
	while r.boss and r.boss.ringing():
		g.guard = 1.
		g.stick = Vector2.ZERO
		g._physics_process(STEP)
	check("in the open it hurts, dodging or not",g.health<60 or r.step==r.READY)
	# Defeat: everybody again before the gate, with the tonics of the start.
	if r.step==r.FIGHT:
		g.satchel.tonics = 0
		g.health = 1
		r.lost(g,"prova")
	check("again",r.step==r.READY and g.health==100 and g.satchel.tonics==3 and r.boss==null and r.mates.size()==3)
	check("no enemy left",g.foes.keys().all(func(key): return key<Raid.FIRST or key>Raid.FIRST+99))
	check("a page explains",g.panel!=null)
	# A companion raised by hand.
	r.start(g)
	r.mates[2].wound(g,999)
	check("down",r.mates[2].down())
	g.hero.position = r.mates[2].body.position+Vector3(1,0,0)
	check("the hand",r.verb(g)=="Rialza")
	g.action(KEY_E)
	check("up again",r.mates[2].up() and r.verb(g)=="")
	r.leave(g)
	check("left",not r.on())

# In the open game: shut before the end of the story, then a place to follow.
func story():
	await world("user://raid-%d.cfg"%Time.get_ticks_usec())
	var file: String = g.file
	g.land.road.rehearse(g,"raid")
	g.raid.trial = false
	g.duel.begin(g,null)
	g.path.choose("chierico")
	g.refresh()
	g.land.road.tower.ending = 0
	check("shut before the end",not g.raid.open(g) and g.raid.verb(g)=="")
	g.land.road.tower.ending = 3
	g.raid.track(g)
	g.view()
	check("followed",g.waypoint()==g.raid.door(g) and g.quest.instruction.contains("Entra"))
	g.hero.position = g.raid.door(g)
	g.view()
	check("the button",g.buttons[KEY_E].text.contains("Entra"))
	check("in the diary",g.CharacterSheet.Pages.trials(g).any(func(e): return e.id=="Raid" and not e.locked) if "Pages" in g.CharacterSheet else true)
	g.action(KEY_E)
	check("inside",g.raid.on() and g.raid.mates.map(func(m): return m.id)==["oreste","nerio","ambra"])
	g.close()
	for i in 60:
		g._physics_process(STEP)
	check("the healer looks after the company",g.duel.mate in g.raid.mates and g.craft.mates()==[0,1,2,3])
	g.raid.mates[1].life = 40.
	g._physics_process(STEP)
	check("cures reach who needs them",g.duel.mate==g.raid.mates[1])
	g.duel.grace(g)
	check("cured",g.raid.mates[1].life>70.)
	g.raid.wins = 2
	g.save()
	await world(file)
	check("saved at the door",g.hero.position.distance_to(g.raid.door(g))<.2 and not g.raid.on())
	check("victories are kept",g.raid.wins==2)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))

func run():
	var part := option("part")
	if part!="roles" and not (option("only") or option("seeds") or "--careless" in OS.get_cmdline_user_args() or "--table" in OS.get_cmdline_user_args()):
		await rules()
		odds()
		await story()
	if part!="rules":
		await roles()
	g.free()
	if bad.is_empty():
		print("PASS raid")
	quit()
