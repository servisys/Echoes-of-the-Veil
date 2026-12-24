extends SceneTree

# The tower: three phases, defeat, choices made earlier, three endings.
const Tower = preload("res://torre.gd")

func _initialize():
	run.call_deferred()

func start(file):
	var game = preload("res://world.tscn").instantiate()
	game.file = file
	root.add_child(game)
	game.set_physics_process(false)
	return game

func step(g,n:=1):
	for i in n:
		g.health = 100
		g._physics_process(1./60)

# A careful player: fights by the guide and keeps silent when asked for a name.
func play(g,stop: Callable,limit:=120.) -> bool:
	for i in int(limit*60):
		if stop.call():
			g.stick = Vector2.ZERO
			return true
		if i%6==0:
			g.action(KEY_N)
		var foe = preload("res://combat_guide.gd").focus(g)
		var voice = g.foes.get(Tower.VOICE)
		var hush: bool = voice!=null and voice.calling
		g.stick = Vector2.ZERO if (foe and g.near(foe.actor.position,2.2)) or g.quest.ready_here and not foe else Vector2.UP
		if foe and not hush and g.near(foe.actor.position,g.melee_radius()):
			g.attack(false)
		step(g)
	print("Fermo a ",g.hero.position," verso ",g.next_point()," • ",g.quest.instruction)
	return false

func run():
	var file := "user://tower-%d.cfg"%Time.get_ticks_usec()
	var g = start(file)
	var road = g.land.road
	var tower = road.tower
	road.rehearse(g,"finale")
	g.refresh()
	g.view()
	assert(road.guiding(g) and tower.witnesses(g))
	assert(play(g,func(): return g.quest.ready_here,20.))
	g.action(KEY_E)
	assert(road.court.seen and g.panel)
	tower.climb(g)
	assert(tower.greeted and g.panel and Tower.within(g.hero.position))
	g.close()
	step(g,2)
	assert(tower.stage.visible and not g.land.get_node("Keep").visible and road.here(g) and road.guiding(g))
	# The terrace has an edge, and a save made here reopens in the court.
	assert(g.land.walkable(g.hero.position,Tower.CENTER+Vector3(40,0,0)).distance_to(Tower.CENTER)<Tower.ROOM+.01)
	var data := ConfigFile.new()
	g.save()
	data.load(file)
	assert(data.get_value("hero","position").is_equal_approx(Tower.BELOW))
	# Leaving and coming back finds the same king.
	g.hero.position = Tower.EXIT
	g.action(KEY_E)
	step(g,2)
	assert(g.hero.position.z>-240. and not tower.stage.visible and not g.foes.has(Tower.KING))
	assert(is_equal_approx(g.land.atmosphere.fog_density,g.land.HAZE))
	tower.climb(g)
	assert(not g.panel)
	# First phase, down to his knees.
	assert(play(g,func(): return tower.depth==1,200.))
	assert(not g.foes.has(Tower.KING) and tower.king)
	step(g,200)
	assert(g.foes.has(Tower.SHADE) and g.foes[Tower.SHADE+1].title.contains("Tessitrice"))
	# Defeat sends the player to the door, and the shades wait.
	g.health = 1
	g.guard = 0.
	var foe = g.foes[Tower.SHADE]
	foe.root = 0.
	foe.wind = .001
	foe.duration = 1.
	foe.calling = false
	foe.fan = false
	foe.inner = 0.
	foe.radius = 40.
	foe.center = g.hero.position
	g.jump = 0.
	g.enemies(.02)
	assert(g.hero.position.is_equal_approx(Tower.BELOW) and tower.depth==1 and not tower.king)
	step(g,2)
	tower.climb(g)
	assert(play(g,func(): return tower.depth==2,200.))
	step(g,240)
	assert(g.foes.has(Tower.VOICE) and is_equal_approx(tower.bell.position.y,Tower.LOW_BELL))
	# Nobody walks through the bell, and the bell does not move.
	assert(g.land.walkable(Tower.CENTER+Vector3(0,0,3),Tower.CENTER).distance_to(Tower.CENTER)>1.7)
	assert(play(g,func(): return tower.fallen,200.))
	step(g,30)
	assert(g.foes.is_empty() and road.guiding(g))
	assert(play(g,func(): return g.quest.ready_here,20.))
	g.action(KEY_E)
	assert(g.panel)
	# Without witnesses the third way stays shut.
	g.village.heard = 3
	assert(not tower.witnesses(g))
	g.village.heard = 7
	g.save()
	var plain: int = g.loot.bonus(g,"eco")
	for which in [Tower.BREAK,Tower.WATCH,Tower.WEAVE]:
		tower.ending = Tower.NONE
		for choice in [[1,1],[2,2]]:
			g.fate = choice[0]
			g.village.choice = choice[1]
			g.stage = 2+choice[0]
			tower.confirm(g,which)
			tower.seal(g,which)
			assert(tower.ending==which and not road.guiding(g))
			step(g)
			tower.homecoming(g)
			assert(g.panel)
			tower.curtain(g)
			g.close()
			step(g,3)
			assert(g.hero.position.z>0. and g.land.atmosphere.fog_light_color.is_equal_approx(g.land.mist))
			assert(not g.land.mist.is_equal_approx(g.land.MIST))
			assert(tower.ghosts.size()==5)
			assert(tower.ghosts[0].visible==(which!=Tower.WATCH))
		assert(road.town.masks[5].visible==(which==Tower.WATCH))
		if which==Tower.BREAK:
			assert(g.loot.bonus(g,"eco")==plain+6)
		g.hero.position = g.land.MIRA+Vector3(0,0,1)
		g.interact()
		assert(g.note.text==tower.word("mira"))
	g.menu(false)
	g.close()
	g.save()
	g.free()
	g = start(file)
	assert(g.land.road.tower.ending==Tower.WEAVE and not g.land.road.guiding(g))
	assert(g.land.fill.is_equal_approx(Color("d9b493")))
	g.free()
	for i in 3:
		await process_frame
	await create_timer(1.2).timeout
	print("PASS torre")
	quit()
