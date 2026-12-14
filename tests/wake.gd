extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://wake-%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	var lake = game.cloister
	assert(lake.wakes.is_empty())
	assert(game.hero.get_node("Contact").visible)
	game.stage = 3
	game.spirit = true
	game.discovered = true
	game.path.owned[1] = true
	game.hero.position = game.land.CHESTS[0]
	game.interact()
	assert(lake.wakes.size()==6 and lake.cursor==0)
	game.stick = Vector2.UP
	for i in 22:
		game._physics_process(1./60)
	assert(lake.cursor==2)
	var mark = lake.wakes[0].position
	assert(mark.x>0 and lake.wakes[1].position.x<0)
	assert(lake.wakes[1].position.z<mark.z)
	game.stick = Vector2.ZERO
	for i in 60:
		game._physics_process(1./60)
	assert(lake.cursor==2 and lake.wakes[0].position==mark)
	for wake in lake.wakes:
		assert(not wake.visible)
	game.evade()
	for i in 14:
		game._physics_process(1./60)
	assert(lake.wakes[2].visible and lake.wakes[2].material_override.get_shader_parameter("dash"))
	game.action(KEY_F)
	for wake in lake.wakes:
		assert(not wake.visible)
	game.action(KEY_F)
	game.hero.position = game.land.CHESTS[0]
	game.action(KEY_E)
	assert(lake.inside(game) and lake.wakes.size()==6)
	for wake in lake.wakes:
		assert(not wake.visible)
	DirAccess.remove_absolute(game.file)
	game.free()
	await create_timer(1.2).timeout
	print("PASS wake")
	quit()
