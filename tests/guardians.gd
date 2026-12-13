extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://guardian-%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	game.interact()
	game.hero.position = Vector3(0,0,-12)
	var caster = game.foes[-16]
	game.enemies(.1)
	game.view()
	assert(game.encounter.danger and caster.center==game.hero.position)
	assert(caster.warning.visible and caster.warning.position.z==-12)
	caster.root = .5
	game.enemies(.25)
	assert(caster.wind==caster.duration)
	game.hero.position.x = 3
	game.view()
	assert(not game.encounter.danger)
	game.enemies(1.3)
	assert(game.health==100 and not caster.warning.visible)
	var boss = game.foes[-30]
	game.hero.position = Vector3(0,0,-28)
	game.enemies(.1)
	game.enemies(.8)
	assert(game.health<100 and boss.ring_next)
	var hp = game.health
	game.hero.position.z = -26
	game.enemies(1.1)
	game.view()
	assert(boss.inner>0 and game.encounter.danger)
	assert(not boss.contains(Vector3(0,0,-23)))
	assert(boss.contains(Vector3(0,0,-24)))
	game.hero.position.z = -29
	game.enemies(1.4)
	assert(game.health==hp)
	boss.prepare(game.hero.position)
	game.echo = 4
	game.evade()
	assert(game.echo==4)
	game.dash = 0
	boss.tick(game,.6)
	game.view()
	assert(game.encounter.hint.contains("Ora"))
	game.evade()
	assert(game.echo==2)
	game.evade()
	assert(game.echo==2)
	game.spirit = true
	game.refresh()
	game.view()
	assert(not game.encounter.visible and not boss.actor.visible)
	DirAccess.remove_absolute(game.file)
	game.free()
	await create_timer(1.2).timeout
	print("PASS guardians")
	quit()
