extends SceneTree

# What duel_hud.gd lists on the hero and on the enemies: every effect a class
# can leave has a name and a symbol, its time is the one the rules follow, and
# nothing stays on the list once it is over.
const Auras = preload("res://auras.gd")
const Names = preload("res://emblem_names.gd")
const STEP := 1./30.
var g

func _initialize():
	run.call_deferred()

func pass_time(seconds: float):
	for i in roundi(seconds/STEP):
		g._physics_process(STEP)

func find(list: Array,title: String) -> Dictionary:
	for e in list:
		if e.title==title:
			return e
	return {}

func hero(title: String) -> Dictionary:
	return find(g.duel.hud.auras.on_hero(),title)

func foe(f,title: String) -> Dictionary:
	return find(g.duel.hud.auras.on_foe(f),title)

# The ids are read from the sources, so that a new one cannot be forgotten.
func words():
	var calls := RegEx.new()
	calls.compile("\\b(buff|rally|bless|mark|dot|zone)\\((?:\\w+,)?\"([a-z.]+)\"")
	var seen := 0
	for folder in ["res://classes","res://evolutions"]:
		for file in DirAccess.get_files_at(folder):
			if not file.ends_with(".gd"):
				continue
			for m in calls.search_all(FileAccess.get_file_as_string(folder+"/"+file)):
				var kind := m.get_string(1)
				var id := m.get_string(2)
				if id.ends_with("."):
					# "el."+id in the Mago.
					continue
				seen += 1
				var known: bool
				match kind:
					"mark": known = Auras.MARKS.has(id) or id in Auras.HIDDEN
					"dot": known = Auras.WOUNDS.has(id)
					"zone": known = Auras.GROUNDS.has(id) or "zone."+id in Auras.HIDDEN
					_: known = not Auras.gift(id).is_empty() or not Auras.harm(id).is_empty() or id in Auras.HIDDEN
				assert(known,"%s: %s \"%s\" has no name in auras.gd"%[file,kind,id])
	var lists := RegEx.new()
	lists.compile("\\[\"(buff|mark|dot|zone)\",\"([a-z.]+)\"")
	for file in DirAccess.get_files_at("res://trades"):
		if file.ends_with(".gd"):
			for m in lists.search_all(FileAccess.get_file_as_string("res://trades/"+file)):
				var table: Dictionary = {"buff":Auras.GIFTS,"mark":Auras.MARKS,"dot":Auras.WOUNDS,"zone":Auras.GROUNDS}[m.get_string(1)]
				seen += 1
				assert(table.has(m.get_string(2)) or m.get_string(1)=="buff" and Auras.gift(m.get_string(2)),"%s: \"%s\" has no name in auras.gd"%[file,m.get_string(2)])
	assert(seen>90,"the sources are read: %d"%seen)
	for row in load("res://classes/barbaro.gd").TOTEMS:
		assert(Auras.GIFTS.has(row[1]))
	for row in load("res://classes/branco.gd").GIFT.values():
		assert(Auras.gift(row[0]) and Auras.gift(row[0]+"tre"))
	for table in [Auras.GIFTS,Auras.HARMS,Auras.MARKS,Auras.WOUNDS,Auras.GROUNDS]:
		for id in table:
			assert(table[id][1] in Names.NAMES,"no symbol "+table[id][1])
			assert(Color.html_is_valid(table[id][2]))

func become(id: String,spec: String):
	var d = g.duel
	g.close()
	g.path.renown = 38
	g.path.choose(id)
	g.path.spec = spec
	g.path.risen = []
	g.path.evolve("")
	g.refresh()
	g.craft.sync(g)
	g.craft.c.clear(true)
	g.arts.clear(g)
	d.restart(g,3)
	d.lessons = 4
	for f in g.foes.values():
		f.alert = true
		f.root = 60.
		g.battle_bar.selected = f.actor.get_instance_id()
	g.hero.position = g.foes.values()[0].actor.position+Vector3(0,0,20)
	return g.foes.values()[0]

func run():
	words()
	assert(Auras.clock(-1.)=="" and Auras.clock(1.24)=="1.2" and Auras.clock(7.2)=="8" and Auras.clock(65.)=="1:05")
	g = preload("res://world.tscn").instantiate()
	g.file = "user://auras-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.land.road.rehearse(g,"scontro")
	g.file = ""
	var a = g.duel.hud.auras
	# Curse and wound over time are one word with one time.
	var f = become("warlock","abisso")
	var c = g.craft.c
	assert(a.on_foe(f,false).is_empty() and a.on_hero().is_empty(),"clean at the start")
	assert(foe(f,"Fermo").left>50.)
	c.trade.act(c,0,f.key)
	var e := foe(f,"Maledetto")
	assert(e.bad and absf(e.left-9.5)<.1 and a.on_foe(f,false).size()==1)
	pass_time(4.)
	a.turn()
	e = foe(f,"Maledetto")
	assert(absf(e.left-5.5)<.15 and absf(e.full-9.5)<.15,"the time runs: %s"%e)
	c.trade.act(c,0,f.key)
	a.turn()
	assert(absf(foe(f,"Maledetto").left-9.5)<.1,"put again it starts over")
	pass_time(10.)
	assert(foe(f,"Maledetto").is_empty(),"and it ends")
	# Doses, and the old arts of the first classes.
	f = become("ladro","avvelenatore")
	c.buff("intinto",10.)
	for i in 3:
		c.struck(f.key,false)
	assert(foe(f,"Veleno").n==3 and hero("Lame avvelenate").left>9.)
	g.arts.bleed(f.key,1.,4,.7,Color.RED)
	assert(absf(foe(f,"Sanguina").left-2.8)<.05)
	g.riposte = 2.
	assert(absf(hero("Risposta").left-2.)<.05)
	# Three gifts of one song are one entry.
	f = become("bardo","guerra")
	c.trade.act(c,2,f.key)
	var songs: Array = a.on_hero().filter(func(x): return x.title=="Inno")
	assert(songs.size()==1 and songs[0].left>=8. and not songs[0].bad)
	# The gift of a totem lasts as long as the totem.
	f = become("barbaro","totemico")
	c.trade.act(c,2,f.key)
	pass_time(1.)
	assert(absf(hero("Totem dell’Orso").left-13.)<.2)
	# A leader has no end, a shield says how much it still takes.
	f = become("branco","alfa")
	pass_time(.2)
	assert(hero("Dono del branco").left==-1.)
	c.ward(20.,8.)
	e = hero("Scudo")
	assert(e.n==20 and absf(e.left-8.)<.05)
	# A circle counts only for who stands in it.
	f = become("guerriero","condottiero")
	c.trade.act(c,2,f.key)
	assert(absf(hero("Stendardo").left-10.)<.05)
	g.hero.position.z += 9.
	assert(hero("Stendardo").is_empty())
	# A blow charges the vibration and does not put off its end.
	f = become("monaco","palmo")
	c.trade.act(c,2,f.key)
	pass_time(3.)
	c.trade.strike(c,f.key,false)
	e = foe(f,"Vibrazione")
	assert(e.n==2 and absf(e.left-3.)<.15)
	pass_time(3.2)
	assert(foe(f,"Vibrazione").is_empty(),"it has rung")
	# What weakens the hero is told apart.
	c.buff("frail",5.,.25)
	assert(hero("Vulnerabile").bad)
	# Any class, any path: whatever they leave has a name and an end.
	for id in g.Path.Vocations.ALL:
		for spec in g.Path.Vocations.page(id).specs:
			f = become(id,spec)
			g.hero.position = f.actor.position+Vector3(0,0,2.4)
			g.facing = Vector3.FORWARD
			for slot in 3:
				c.pool = c.cap
				if id=="tessitore":
					c.trade.souls = ["ira","quiete","fame"]
				c.trade.act(c,slot,f.key)
				c.struck(f.key,true)
				pass_time(.1)
			a.turn()
			for x in a.on_hero()+a.on_foe(f):
				assert(x.title and (x.left==-1. or x.left>=0. and x.left<61. and x.full>=x.left-.001),"%s %s"%[spec,x])
	# Another life: nothing goes along.
	f = become("mago","piromante")
	assert(a.on_hero().is_empty() and a.on_foe(f,false).is_empty())
	print("PASS auras")
	quit()
