extends "res://tests/esordio.gd"

# The way back home of each people, after the ford: called by Mira, walked to
# the choice about the name, kept; then what the rest of the story says.
# "-- --race=nano --table" plays one of them and prints each stretch.

# After the ford: called back by Mira, home, and the choice about the name.
func home(race: int,vocation: String,pick: int,table: bool):
	var o = g.onset
	g.stage = 3
	g.phase = 4
	g.fate = 1
	g.health = 100
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	g.remaining.clear()
	g.hero.position = g.land.MIRA+Vector3(0,0,2)
	g.refresh()
	for i in 200:
		if g.panel:
			break
		g._physics_process(STEP)
	assert(g.panel and o.step==o.DONE,"%s %s %s %s %s %s %s"%[o.step,g.phase,g.village.started,o.scene,o.pause,g.lands.calm(g),g.foes])
	assert(play(race,vocation,pick,table,true)>90.)
	assert(o.home_==pick+1 and not o.on(g) and not o.standing(g))
	for step in g.onset.R.RACES[race].steps:
		if step.get("show","")=="soul":
			assert(g.onset.scene.things.any(func(t): return t[3]=="soul" and t[0].visible==(pick==1)))

# What the rest of the story says, each thing once.
func moments(race: int):
	var o = g.onset
	g.hero.position = g.land.START
	g.village.started = true
	g.village.choice = 1
	g.salt.complete = true
	g.archive.choice = 1
	for due in 4:
		for i in 200:
			if g.panel:
				break
			g._physics_process(STEP)
		assert(g.panel and o.heard==(2<<due)-1,"%s %s"%[due,o.heard])
		answer(0)
	for i in 200:
		g._physics_process(STEP)
	assert(not g.panel)

func run():
	var table := "--table" in OS.get_cmdline_user_args()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--race="):
			people = a.get_slice("=",1)
	Heroes.folder = "user://ritorno-%d"%Time.get_ticks_usec()
	var R = Onset.new().R
	for race in Onset.R.RACES:
		# Every page, call and choice is there.
		for step in R.RACES[race].steps:
			assert(not step.has("page") or R.page(step.page))
		assert(R.CALL.has(race) and R.RECALL[race].size()==3 and R.CHOSEN[race].size()==3 and R.MOMENTS[race].size()==4)
	var seat := 0
	for plan in [[T.DEAD,"negromante",0],[T.ELF,"ranger",1],[T.FERAL,"ladro",0],[T.MAN,"guerriero",1],[T.DWARF,"chierico",1]]+LATER:
		var race: int = plan[0]
		if not T.RACES[race].trial in people.split(",") if people else race>4:
			continue
		assert(Heroes.create(seat,"Prova",race,0,plan[1]))
		var data: ConfigFile = Heroes.read(Heroes.path(seat))
		data.set_value("esordio","step",Onset.DONE)
		data.set_value("esordio","told",true)
		data.set_value("esordio","pick",1+seat%2)
		data.set_value("hero","position",preload("res://valley.gd").START)
		assert(Heroes.write(Heroes.path(seat),data))
		open(Heroes.path(seat))
		await process_frame
		g.duel.begin(g,null)
		for i in 3:
			g.onset.give(g)
		home(race,plan[1],plan[2],table)
		g.save()
		var file: String = g.file
		g.free()
		open(file)
		assert(g.onset.step==Onset.HOMED and g.onset.home_==plan[2]+1)
		if race==T.DWARF:
			door()
		moments(race)
		g.free()
		seat += 1
	if not people:
		halfway()
	print("PASS "+("ritorno" if label=="esordio" else label))
	quit()

# The city can be entered again, and left.
func door():
	var D = g.deep
	g.hero.position = g.land.terra.on(D.DOOR.x,D.DOOR.y)
	assert(D.verb(g)=="Entra")
	g.interact()
	assert(D.within(g.hero.position))
	g._physics_process(STEP)
	assert(D.verb(g)=="Esci" and D.scene)
	g.interact()
	assert(g.hero.position.distance_to(g.land.terra.on(D.DOOR.x,D.DOOR.y))<.1)
	g.path.origin = T.MAN
	assert(D.verb(g)=="Ascolta" and D.interact(g,false) and not D.within(g.hero.position))
	g.path.origin = T.DWARF

# Saved on the way home and opened again; and who goes straight on.
func halfway():
	for race in Onset.R.RACES:
		var data := ConfigFile.new()
		for one in [["race",race],["step",Onset.DONE+2],["told",true],["pick",1]]:
			data.set_value("esordio",one[0],one[1])
		data.set_value("hero","stage",3)
		data.set_value("hero","position",preload("res://valley.gd").START)
		data.set_value("ferry","phase",4)
		var file := "user://ritorno-meta.cfg"
		data.save(file)
		open(file)
		assert(g.onset.step==Onset.DONE+2 and g.onset.on(g) and g.phase==4)
		assert(g.objective()!="" and g.quest.chapter.begins_with(g.onset.R.RACES[race].title),g.quest.chapter)
		assert(g.waypoint().distance_to(g.quest.destination)<1.)
		g.free()
	assert(Heroes.create(6,"Fretta",T.ELF,0,"mago"))
	open(Heroes.path(6))
	g.onset.told = true
	g.onset.skip(g)
	g.stage = 3
	g.phase = 4
	for i in 200:
		if g.panel:
			break
		g._physics_process(STEP)
	answer(1)
	assert(g.onset.step==Onset.HOMED and g.onset.home_==0 and not g.onset.on(g))
	for i in 200:
		g._physics_process(STEP)
	assert(not g.panel)
	g.free()
