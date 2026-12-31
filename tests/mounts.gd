extends SceneTree

# Mounts are bought: from level 10 the animal of one's own origin, from 20 any.
const Heroes = preload("res://heroes.gd")
const Mounts = preload("res://mounts.gd")
const STEP := 1./30.
var file := "user://mounts-%d.cfg"%Time.get_ticks_usec()

func _initialize():
	run.call_deferred()

func start():
	var g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	return g

func step(g,seconds: float):
	for i in ceili(seconds/STEP):
		g._physics_process(STEP)

func reach(g,level: int):
	g.path.renown = 0
	g.path.feats = 0
	g.path.grow_to(level)

func r_kinds() -> int:
	return preload("res://steed.gd").KINDS.size()

func run():
	# The goods: an animal for each people, four coats each, all told apart.
	assert(Mounts.KINDS.size()*4==Mounts.COUNT and Mounts.COATS.size()==Mounts.KINDS.size() and Mounts.ORIGINS.size()==Mounts.KINDS.size() and Mounts.MAKERS.size()==Mounts.KINDS.size() and r_kinds()==Mounts.KINDS.size())
	var ids := {}
	for row in Mounts.COATS:
		assert(row.size()==4)
		for coat in row:
			ids[coat.id+coat.name] = true
			assert(coat.line and coat.cloth.length()==6)
	assert(ids.size()==Mounts.COUNT)
	for kind in Mounts.KINDS.size():
		for origin in Mounts.KINDS.size():
			assert(Mounts.needed(kind,origin)==(10 if kind==origin else 20))
	# A people without an animal would ride the horse.
	assert(Mounts.needed(0,40)==10 and Mounts.needed(1,40)==20)

	var g = start()
	var r = g.ride
	g.land.road.rehearse(g,"mare")
	g.path.origin = 1
	g.satchel.settle(g)
	g.satchel.coins = 1000
	g.hero.position = r.STOPS[0][1]+Vector3(1,0,0)
	# Before the level nobody rides and nobody sells, however rich.
	reach(g,9)
	r.told = true
	g.refresh()
	step(g,6.)
	assert(r.stop(g)==0 and not r.able(g) and not g.deck.offered(KEY_X))
	assert(not r.told and not r.news and "tornato libero" in g.note.text)
	g.action(KEY_X)
	assert(r.mode==r.FOOT and "livello 10" in g.note.text)
	for id in Mounts.COUNT:
		assert(not r.buy(g,id))
	# At level 10 the stag of the Elves, and nothing else.
	reach(g,10)
	step(g,6.)
	assert(r.news and "Ivo" in g.note.text and not r.able(g))
	for id in Mounts.COUNT:
		assert((r.refusal(g,id)=="")==(id/4==1),str(id))
	assert(not r.buy(g,0) and not r.buy(g,-1) and not r.buy(g,20) and r.owned==0)
	g.satchel.coins = Mounts.PRICE[2]-1
	assert(not r.buy(g,6) and g.satchel.coins==Mounts.PRICE[2]-1)
	# Nothing is sold far from the cart.
	g.satchel.coins = 1000
	g.hero.position = Vector3(0,0,6)
	assert(not r.buy(g,6))
	g.hero.position = r.STOPS[0][1]+Vector3(1,0,0)
	# A purchase that cannot be kept gives the money back.
	g.file = "user://nowhere/at/all.cfg"
	assert(not r.buy(g,6) and g.satchel.coins==1000 and r.owned==0 and r.mine==-1)
	g.file = file

	# From the menu of the cart to the saddle, with the buttons of the pages.
	r.menu(g,0)
	assert(g.panel and g.panel.find_children("*","Button",true,false).any(func(b): return b.get("mount")==4))
	preload("res://stable.gd").open(g)
	assert(g.panel.find_child("Mount4",true,false) and not g.panel.find_child("Mount0",true,false))
	assert(g.CharacterSheet.Folio.use(g,"Mount6"))
	assert(r.has(6) and r.mine==6 and g.satchel.coins==1000-Mounts.PRICE[2])
	assert(not r.buy(g,6) and g.satchel.coins==1000-Mounts.PRICE[2])
	g.panel.find_child("Animal3",true,false).pressed.emit()
	assert(not g.CharacterSheet.Folio.use(g,"Mount12") and not r.has(12))
	g.close()
	step(g,.1)
	assert(r.able(g) and g.deck.offered(KEY_X) and r.caption()=="Cervo")
	g.action(KEY_X)
	step(g,3.2)
	assert(r.mode==r.HORSE and r.steed.spec==r.Steed.STAG)
	# A second one, chosen away from Ivo: the first leaves, the other comes.
	r.owned |= 1<<4
	g.hero.position = Vector3(0,0,6)
	step(g,.1)
	preload("res://stable.gd").open(g)
	assert(g.CharacterSheet.Folio.use(g,"Mount4"))
	assert(r.mine==4 and r.mode==r.FOOT and not r.steed.visible)
	g.close()
	g.action(KEY_X)
	step(g,3.2)
	assert(r.mode==r.HORSE and r.steed.get_meta("id")==4)
	g.action(KEY_X)

	# It stays with the character, also on another device.
	assert(g.save())
	var card := Heroes.read(file)
	card.set_value("who","name","Oda")
	var back := Heroes.inspect(Heroes.encode(card),g.snapshot())
	assert(back.get_value("ride","owned")==1<<4|1<<6 and back.get_value("ride","mine")==4)
	g.free()
	g = start()
	assert(g.ride.mine==4 and g.ride.has(6) and g.ride.news)
	# What makes no sense is put right.
	var odd := ConfigFile.new()
	for pair in [[0,7,0,-1],[1<<60|2,9,2,1],["x",2.5,0,-1],[-1,-5,(1<<Mounts.COUNT)-1,0]]:
		odd.set_value("ride","owned",pair[0])
		odd.set_value("ride","mine",pair[1])
		g.ride.restore(odd)
		assert(g.ride.owned==pair[2] and g.ride.mine==pair[3],str([pair,g.ride.owned,g.ride.mine]))

	# Whoever has none gets a horse from Ercole, for the lanterns only.
	r = g.ride
	r.owned = 0
	r.mine = -1
	g.hero.position = g.alba.LAND
	assert(not r.lent(g) and r.choice(g)==-1)
	g.alba.tasks[g.alba.RACE] = 1
	assert(r.lent(g) and r.choice(g)==0)
	r.mine = 6
	assert(not r.lent(g) and r.choice(g)==6)
	r.mine = -1
	g.hero.position = Vector3(0,0,10)
	assert(not r.lent(g) and not r.able(g))
	g.free()
	DirAccess.remove_absolute(file)
	await create_timer(1.2).timeout
	print("PASS mounts")
	quit()
