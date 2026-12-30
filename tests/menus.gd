extends SceneTree

# Every page, early and late in the story: each medallion explains itself,
# nothing leaves the frame, and a locked one can never be used.
const Folio = preload("res://folio.gd")

func _initialize():
	run.call_deferred()

func inspect(g):
	for i in 3:
		await process_frame
	var frame: Rect2 = g.panel.get_global_rect()
	var medals := 0
	for b in g.panel.find_children("*","Button",true,false):
		if not b is Folio.Emblem:
			continue
		assert(b.symbol in Folio.Emblem.Names.NAMES)
		if not b.has_meta("entry"):
			continue
		assert(frame.encloses(b.get_global_rect()))
		medals += 1
		var entry: Dictionary = b.get_meta("entry")
		assert(entry.title and entry.get("line",""))
		b.pressed.emit()
		assert(b.lit)
		var card: Control = g.panel.find_child("Card",true,false)
		var act = card.find_child("Act",true,false)
		assert((act!=null)==entry.has("act"))
		if b.locked and act:
			assert(act.disabled or entry.verb in ["Segui","Annulla","Cerca"])
		if act and act.disabled:
			assert(entry.has("why"),b.name)
	await process_frame
	assert(g.panel.get_global_rect()==frame)
	return medals

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://menus-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	for part in ["","strada","villaggio","corte","finale"]:
		if part:
			g.land.road.rehearse(g,part)
		for page in [2,3,5,6,7,8]:
			var medals := 0
			for leaf in (3 if page==6 else 1):
				if page==6:
					g.CharacterSheet.Calls.leaf[6] = leaf
				g.CharacterSheet.open(g,page)
				medals += await inspect(g)
			# Without a class there are no talents to show yet.
			assert(medals>=4 or page==3 and g.path.vocation=="","%s %d: %d"%[part,page,medals])
	g.path.verses = 4
	g.path.mastery = 1
	g.menu(true)
	assert(g.panel.find_child("Secret",true,false).get_meta("entry").title==g.path.SECRETS[g.path.job])
	assert(Folio.use(g,"Mastery2") and g.path.mastery==2)
	for merchant in 2:
		g.land.road.clear(g)
		g.hero.position = g.satchel.SITES[merchant]
		g.satchel.fragments = 2
		g.CharacterSheet.open(g,2,merchant)
		await inspect(g)
		assert(g.panel.find_child("SellTarget",true,false))
	g.land.road.town.shop(g)
	assert(await inspect(g)==4+preload("res://pages.gd").belongings(g,g.satchel.RAGMAN).size())
	assert(g.panel.find_child("SellTarget",true,false))
	g.CharacterSheet.open(g)
	await inspect(g)
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.8).timeout
	print("PASS menus")
	quit()
