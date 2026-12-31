extends SceneTree

# Every people has a full row in every table, may be born to some classes and
# not to others, and no class is left to one people only. A character that
# exists keeps its class whatever the table says.
const Races = preload("res://races.gd")
const Path = preload("res://path.gd")
const Pages = preload("res://pages.gd")
const Visage = preload("res://visage.gd")
const Figure = preload("res://figure.gd")
const Arts = preload("res://arts.gd")
const Words = preload("res://valbruma_testi.gd")
const Vocations = preload("res://vocations.gd")
const Heroes = preload("res://heroes.gd")
const Roster = preload("res://roster.gd")
var g

func _initialize():
	run.call_deferred()

func press(id: String):
	g.panel.find_child(id,true,false).pressed.emit()

func run():
	var many := Path.ORIGINS.size()
	for table in [Path.ROOTS,Pages.ORIGIN,Races.CLASSES,Races.SCORES,Races.MANY,Visage.SKINS,Visage.FLESH,Visage.FACE,Visage.IRISES,Visage.DYES,Visage.BEARDS,Visage.OWN_STYLE[0],Visage.OWN_STYLE[1],Figure.RACE,Arts.ORIGIN,Arts.LAST,Words.ORIGIN]:
		assert(table.size()==many,str(table))
	var homes := {}
	for origin in many:
		assert(Visage.SKINS[origin].size()==Visage.FLESH[origin].size() and Visage.FACE[origin].size()==Visage.SKINS[origin].size())
		assert(Pages.ORIGIN[origin] in preload("res://emblem_names.gd").NAMES)
		# The slow fight knows what the art of these people is for.
		var art: String = Arts.ORIGIN[origin][0]
		assert(preload("res://duel_lore.gd").ARTS.has(art) and FileAccess.get_file_as_string("res://duel_lore.gd").count("\""+art+"\"")>1,art)
		var scores: Array = Races.scores(origin)
		assert(scores.size()==6 and scores.reduce(func(a,b): return a+b)==3 and scores.max()<=2 and scores.min()>=0)
		var list: Array = Races.classes(origin)
		assert(list.size()>=6 and list.size()<Vocations.ALL.size())
		for id in list:
			assert(Vocations.known(id) and list.count(id)==1)
			homes[id] = homes.get(id,0)+1
	for id in Vocations.ALL:
		assert(homes.get(id,0)>=2,id)
	Heroes.folder = "user://races-%d"%Time.get_ticks_usec()
	Heroes.ancient = Heroes.folder+"-old.cfg"
	g = preload("res://world.tscn").instantiate()
	g.file = "user://races-world-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	current_scene = g
	await process_frame
	g.set_physics_process(false)
	# The goblin sells dearer, small folk are missed now and then, the others never.
	g.close()
	g.hero.position = g.satchel.SITES[0]
	g.foes.clear()
	g.satchel.fragments = 1
	var price: Array = [0,6].map(func(origin):
		g.path.origin = origin
		return g.satchel.offer(g,0,g.satchel.SHARD))
	assert(price==[3,4],str(price))
	seed(7)
	var missed := 0
	for i in 6000:
		assert(i%12==7 or not Arts.missed(i%12))
		missed += int(Arts.missed(7))
	assert(missed in range(420,580),str(missed))
	# Another people, another class when the one in hand is not for it.
	Roster.picked = 0
	Roster.draft = {"name":"Vesna","origin":0,"vocation":"paladino","step":0}
	Roster.forge(g)
	press("Origin6")
	assert(Roster.draft.origin==6 and Roster.draft.vocation==Races.classes(6)[0])
	press("Next")
	# A class of others can be read about, not taken, whatever way one tries.
	Roster.draft.shelf = "acciaio"
	Roster.forge(g)
	assert(g.panel.find_child("Class_paladino",true,false).locked and not g.panel.find_child("Class_ladro",true,false).locked)
	press("Class_paladino")
	assert(g.panel.find_child("Barred",true,false) and g.panel.find_child("Next",true,false).disabled)
	press("Step3")
	assert(Roster.draft.step==1)
	press("Class_ladro")
	assert(not g.panel.find_child("Next",true,false).disabled)
	press("Next")
	press("Next")
	press("Next")
	press("Begin")
	var born := Heroes.portrait(Heroes.read(Heroes.path(0)))
	assert(born.path.origin==6 and born.path.vocation=="ladro")
	# An orc of before the rule stays the paladin it was.
	assert(Heroes.create(1,"Antico",5,0,"paladino"))
	var old := Heroes.portrait(Heroes.read(Heroes.path(1)))
	assert(old.path.origin==5 and old.path.vocation=="paladino")
	print("PASS races")
	quit()
