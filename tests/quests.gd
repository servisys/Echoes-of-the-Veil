extends SceneTree

# Many tasks in hand at once: the list of the diary, what the screen follows,
# an errand for each side, rites put aside, and old journeys.
const Quests = preload("res://quests.gd")
var g

func _initialize():
	run.call_deferred()

func start(file):
	g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)

func ids() -> Array:
	return Quests.list(g).map(func(e): return e.id)

func followed() -> Array:
	return Quests.list(g).filter(func(e): return e.followed).map(func(e): return e.id)

func title(id: String) -> String:
	return Quests.list(g).filter(func(e): return e.id==id)[0].title

# What was chosen is what the screen says, the only one marked, and the
# diamond and the words agree on where to go.
func choose(id: String):
	Quests.follow(g,id)
	assert(Quests.now(g)==id,id+" but "+Quests.now(g))
	assert(followed()==[id],str(followed()))
	g.quest.describe(g)
	if not id in ["Story","SeaQuest","IsleQuest","AlbaStory","NeviStory","PaludeStory","Voice","Rite","RaidQuest"]:
		assert(g.quest.chapter.begins_with(title(id)),"%s: %s"%[id,g.quest.chapter])
	assert(g.quest.destination.distance_to(g.waypoint())<1.,id)

func press(label: String):
	for b in g.panel.find_children("*","Button",true,false):
		if b.get_meta("answer","")==label or label in b.text:
			b.pressed.emit()
			return
	assert(false,label)

func run():
	var file := "user://quests-test.cfg"
	DirAccess.remove_absolute(file)
	start(file)
	# At the beginning there is only the story, already written on the page.
	assert(ids()==["Story"] and followed()==["Story"])
	g.CharacterSheet.open(g,6)
	assert(g.panel.find_child("Quests",true,false)==null)
	g.close()
	g.land.road.rehearse(g,"fazioni")
	g.path.vocation = "guerriero"
	g.refresh()
	var s = g.sides
	# One errand for each side, and more from the open lands.
	for i in 3:
		s.take(g,i)
	assert(s.stage==[0,0,0] and followed()==["Task2"])
	assert(s.props.lamp.visible and s.props.box.visible and s.suspects.all(func(x): return x.visible))
	g.lands.take(g,1)
	g.lands.take(g,5)
	assert(followed()==["Lande5"] and s.stage==[0,0,0])
	g.bane.track(g,g.bane.VAMPIRE)
	g.bane.step = 2
	g.bane.chalice = 3
	g.rise.want = "disc:"+g.rise.Lessons.ALL.keys()[0]
	assert(["Task0","Task1","Task2","Rite","Voice","Lande1","Lande5"].all(func(id): return id in ids()),str(ids()))
	for id in ids()+["Task0","Rite","Lande1"]:
		choose(id)
	# The rite is where it was, and the lands count what was found meanwhile.
	assert(g.bane.want==g.bane.VAMPIRE and g.bane.step==2 and g.bane.chalice==3)
	choose("RaidQuest") if g.raid.open(g) else choose("Task1")
	choose("Lande5")
	Quests.rest(g)
	assert(not "Lande5" in followed() and g.lands.tasks[5]==1)
	# An errand under way does not stop the others.
	g.hero.position = s.post(s.BELL)+Vector3(1.4,0,0)
	choose("Lande1")
	g.interact()
	assert(s.stage[s.BELL]==1 and followed()==["Task0"])
	s.stage[s.SHORE] = 1
	s.flasks = 3
	s.life = 100
	g.health = 100
	for i in 60:
		s.tick(g,1./30.)
	assert(s.wave>0 and s.mine(g))
	s.halt(g,s.SHORE)
	assert(s.stage==[1,0,0] and s.mine(g))
	s.halt(g,s.BELL)
	assert(s.stage==[0,0,0] and not s.mine(g))
	# A journey with all of this comes back as it was.
	choose("Task1")
	g.save()
	g.free()
	start(file)
	s = g.sides
	assert(s.stage==[0,0,0] and followed()==["Task1"])
	assert(g.bane.want==g.bane.VAMPIRE and g.bane.chalice==3 and not g.bane.followed)
	assert(g.lands.tasks[1]==1 and g.lands.tasks[5]==1)
	# The page: a line for each, one touch follows, giving up asks twice.
	g.CharacterSheet.Calls.leaf[6] = 0
	g.CharacterSheet.open(g,6)
	assert(g.panel.find_child("Quests",true,false).get_child_count()==ids().size())
	g.panel.find_child("Line_Lande5",true,false).find_child("Follow",true,false).pressed.emit()
	assert(followed()==["Lande5"] and not g.panel)
	g.CharacterSheet.open(g,6)
	g.panel.find_child("Task2",true,false).pressed.emit()
	press("Abbandona")
	assert(s.stage[s.SHORE]==0 and g.panel)
	press("Sicuro?")
	assert(s.stage[s.SHORE]==-1 and not "Task2" in ids() and followed()==["Lande5"])
	# The banners wait for what is under way, and leave the others in hand.
	s.sworn = 1
	s.war = 1
	assert("Banners" in ids())
	choose("Banners")
	s.stage[s.WAX] = 1
	g.hero.position = s.ARENA+Vector3(0,0,1.)
	g.foes.clear()
	g.interact()
	assert(s.war==1)
	s.stage[s.WAX] = 0
	g.interact()
	assert(s.war==2 and s.stage==[0,0,-1] and followed()==["Banners"])
	s.retreat(g)
	assert(s.war==1 and s.stage==[0,0,-1])
	# In the world of the spirits nothing can be chosen.
	g.spirit = true
	assert(Quests.bar(g)!="" and Quests.list(g).all(func(e): return e.off and not e.has("quit")))
	g.spirit = false
	# Journeys of before: one errand, with its own step.
	g.save()
	g.free()
	for phase in 3:
		var old := ConfigFile.new()
		old.load(file)
		if old.has_section_key("fazioni","stage"):
			old.erase_section_key("fazioni","stage")
		if old.has_section_key("bane","followed"):
			old.erase_section_key("bane","followed")
		old.set_value("fazioni","war",0)
		old.set_value("fazioni","sworn",0)
		old.set_value("fazioni","job",0)
		old.set_value("fazioni","phase",phase)
		old.set_value("fazioni","tracked",true)
		old.save(file)
		start(file)
		assert(g.sides.stage==[[0,0,2][phase],-1,-1] and g.sides.job==0 and g.sides.tracked and g.bane.followed)
		g.free()
	print("PASS quests")
	quit()
