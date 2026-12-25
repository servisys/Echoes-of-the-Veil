extends SceneTree

# Senzavolto: the gate, three errands, the ragman, the stones and the save.
const Town = preload("res://senzavolto.gd")

func _initialize():
	run.call_deferred()

func start(file):
	var game = preload("res://world.tscn").instantiate()
	game.file = file
	root.add_child(game)
	game.set_physics_process(false)
	return game

# Follows the guide with the controls of a player, fighting on the way.
func play(g,stop: Callable,limit:=120.) -> bool:
	for i in int(limit*60):
		if stop.call():
			g.stick = Vector2.ZERO
			return true
		if i%6==0:
			g.action(KEY_N)
		var foe = preload("res://combat_guide.gd").focus(g)
		g.stick = Vector2.ZERO if (foe and g.near(foe.actor.position,1.9)) or g.quest.ready_here and not foe else Vector2.UP
		if foe and g.near(foe.actor.position,g.melee_radius()):
			g.attack(false)
		g._physics_process(1./60)
		g.health = 100
	print("Fermo a ",g.hero.position," verso ",g.next_point()," • ",g.quest.instruction)
	return false

func press(g,caption: String):
	for b in g.panel.find_children("*","Button",true,false):
		if b.text.contains(caption) or b.tooltip_text.contains(caption):
			if b.has_meta("entry"):
				assert(g.CharacterSheet.Folio.use(g,String(b.name)))
			else:
				b.pressed.emit()
			return
	assert(false,caption)

func talk(g):
	g.action(KEY_E)
	assert(g.panel)
	g.close()

func run():
	var file := "user://town-%d.cfg"%Time.get_ticks_usec()
	var g = start(file)
	var road = g.land.road
	var town = road.town
	road.rehearse(g,"villaggio")
	g.refresh()
	# Shut gate, shut stones.
	assert(not g.ride.open(g,g.ride.TOWN))
	g.hero.position = Vector3(0,0,-140)
	for i in 200:
		g.hero.position = g.land.walkable(g.hero.position,g.hero.position+Vector3.FORWARD*.1)
	assert(is_equal_approx(g.hero.position.z,road.WALLS.z+1.2))
	g.view()
	assert(g.quest.keys==[KEY_E])
	g.action(KEY_E)
	assert(road.knocked)
	g.close()
	# The wall holds beside the gate.
	assert(g.land.walkable(Vector3(5,0,-150.8),Vector3(5,0,-151.4)).z>-151.)
	assert(play(g,func(): return g.near(town.ODA,2.6),40.))
	talk(g)
	assert(town.met and road.guiding(g))
	# Everyone is asked in turn.
	for i in 3:
		g.hero.position = town.PEOPLE[i]+Vector3(0,0,1.4)
		g.view()
		talk(g)
		assert(town.tasks[i]==Town.ASKED)
	# The wrong grave wakes two sleepers, the right one gives a name.
	for i in [0,2,1]:
		g.hero.position = town.GRAVES[i]+Vector3(0,0,1.2)
		g.view()
		g.action(KEY_E)
		assert(town.read&(1<<i))
		press(g,"Incidi")
		assert((town.tasks[1]==Town.FOUND)==(i==Town.TRUE_GRAVE))
		assert(g.foes.has(Town.AMBUSH)==(i!=Town.TRUE_GRAVE))
		road.clear(g)
	# Bells: three notes, two ambushes.
	g.hero.position = Vector3(-3,0,-92)
	for n in 3:
		assert(play(g,func(): return not town.ambushed(g) and g.near(town.TREE,5.4) and g.echo<=0.,90.))
		g.hero.position = town.TREE+Vector3(3,0,0)
		g.attack(true)
		assert(town.bells==n+1 and town.ambushed(g)==(n<2))
	assert(town.tasks[0]==Town.FOUND)
	assert(play(g,func(): return town.tasks[2]==Town.FOUND,200.))
	road.clear(g)
	# Walk home through the gate and give the names back.
	g.save()
	g.free()
	g = start(file)
	road = g.land.road
	town = road.town
	assert(town.tasks==[2,2,2] and road.rests.has(road.BOSS))
	for n in 3:
		assert(play(g,func(): return g.quest.ready_here and town.inside(g),120.))
		talk(g)
		assert(town.given()==n+1)
	assert(town.letters.all(func(word): return word.visible) and not town.masks[0].visible)
	assert(play(g,func(): return g.near(town.ODA,2.6),60.))
	var worth: int = g.loot.count()
	talk(g)
	assert(town.thanked and g.loot.count()>=worth and road.target(g)==town.STAIR and not town.masks[3].visible)
	# The ragman takes the right price and refills his stall.
	# A pause near the stair keeps its place.
	g.hero.position = Vector3(1,0,-192)
	g.save()
	g.free()
	g = start(file)
	road = g.land.road
	town = road.town
	assert(is_equal_approx(g.hero.position.z,-192.))
	g.hero.position = town.RAGMAN+Vector3(1.6,0,0)
	g.satchel.coins = 200
	g.view()
	g.action(KEY_E)
	var cost: int = town.price(town.wares[0])
	var tonics: int = g.satchel.tonics
	press(g,g.loot.FINDS[town.wares[0]][0])
	assert(g.satchel.coins==200-cost and town.wares.size()==3)
	press(g,"Tonico")
	assert(g.satchel.tonics==tonics+1 and g.satchel.coins==190-cost)
	g.satchel.coins = 0
	press(g,"Tonico")
	assert(g.satchel.tonics==tonics+1)
	g.close()
	# Ivo's cart from stop to stop and back.
	var stops: Array = g.ride.STOPS
	g.hero.position = stops[3][1]+Vector3(1.2,0,0)
	g.view()
	g.action(KEY_E)
	assert(town.stones)
	for to in [0,2,1,3]:
		press(g,stops[to][0])
		assert(g.ride.mode==g.ride.CART and not g.near(stops[to][1],20.))
		g.ride.finish(g)
		assert(g.ride.mode==g.ride.FOOT and g.ride.stop(g)==to)
		assert(g.hero.position.is_equal_approx(g.land.walkable(g.hero.position,g.hero.position)))
		if to!=3:
			assert(play(g,func(): return true))
			g.hero.position = stops[to][1]+Vector3(1.3,0,0)
			g.view()
			g.action(KEY_E)
	assert(town.inside(g))
	g.save()
	g.free()
	g = start(file)
	town = g.land.road.town
	assert(town.thanked and town.stones and town.wares.size()==3 and g.hero.position.z<-155.)
	g.free()
	for i in 3:
		await process_frame
	await create_timer(1.2).timeout
	print("PASS senzavolto")
	quit()
