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
	assert(game.land.wind.get_shader_parameter("rune_zone")==Vector4(0,-12,2.25,0))
	caster.root = .5
	game.enemies(.25)
	assert(caster.wind==caster.duration)
	game.view()
	assert(game.encounter.hint.contains("Bloccato"))
	assert(caster.paint.get_shader_parameter("frozen"))
	assert(caster.paint.get_shader_parameter("pattern")==1)
	game.hero.position.x = 3
	game.view()
	assert(not game.encounter.danger)
	game.enemies(1.3)
	assert(caster.warning.visible and is_equal_approx(caster.wind,.1))
	assert(not caster.paint.get_shader_parameter("frozen"))
	assert(caster.paint.get_shader_parameter("perfect"))
	assert(caster.center==Vector3(0,0,-12))
	game.enemies(.11)
	assert(game.health==100 and not caster.warning.visible)
	assert(game.land.wind.get_shader_parameter("rune_zone")==Vector4.ZERO)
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
	assert(boss.paint.get_shader_parameter("pattern")==2)
	assert(is_equal_approx(boss.paint.get_shader_parameter("hollow"),boss.inner/boss.radius))
	assert(boss.contains(boss.center+Vector3.RIGHT*boss.radius))
	assert(not boss.contains(boss.center+Vector3.RIGHT*(boss.inner-.01)))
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
	assert(game.land.wind.get_shader_parameter("bell_zone")==Vector4.ZERO)
	game.spirit = false
	game.refresh()
	var first = game.foes[-5]
	game.hero.position = first.actor.position
	first.prepare(game.hero.position)
	assert(first.paint.get_shader_parameter("pattern")==0)
	first.tick(game,.5)
	assert(first.actor.get_node("Arm1").rotation.x>2)
	first.tick(game,.25)
	game.dash = 1
	game.view()
	assert(game.encounter.hint.contains("0.1 s"))
	game.remaining[-5] = 1
	game.attack(false)
	game.impact.advance(game,.72)
	assert(not game.foes.has(-5) and game.land.wind.get_shader_parameter("pine_zone")==Vector4.ZERO)
	assert(game.satchel.has_trophy(game,0) and not game.satchel.has_trophy(game,1))
	for i in 2:
		caster.prepare(caster.actor.position+Vector3.RIGHT*3.)
	assert(caster.valley_variant and caster.paint.get_shader_parameter("pattern")==2)
	assert(not caster.contains(caster.actor.position) and caster.contains(caster.actor.position+Vector3.RIGHT*3.))
	caster.prepare(game.hero.position)
	assert(not caster.valley_variant and caster.inner==0. and caster.center==game.hero.position)
	var pine = preload("res://guardian.gd").new(game.land,-5)
	for i in 3:
		pine.prepare(pine.actor.position+Vector3.RIGHT)
	assert(pine.valley_variant and pine.paint.get_shader_parameter("pattern")==5)
	assert(pine.contains(pine.center+Vector3.RIGHT*3.) and not pine.contains(pine.center+Vector3.LEFT))
	pine.prepare(pine.center+Vector3.RIGHT)
	assert(not pine.valley_variant and pine.contains(pine.center+Vector3.LEFT))
	DirAccess.remove_absolute(game.file)
	game.free()
	await create_timer(1.2).timeout
	print("PASS guardians")
	quit()
