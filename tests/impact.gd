extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://blows-%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	game.interact()
	var bar = game.battle_bar
	game.view()
	var aim: Vector2 = game.camera.unproject_position(game.foes[-5].actor.position+Vector3.UP)
	assert(bar.pick(aim) and bar.current()==game.foes[-5])
	bar.clear()
	var select_key := InputEventKey.new()
	select_key.keycode = KEY_TAB
	select_key.pressed = true
	root.push_input(select_key,true)
	assert(bar.current()==game.foes[-5])
	root.push_input(select_key,true)
	assert(bar.current()==game.foes[-16])
	select_key.shift_pressed = true
	root.push_input(select_key,true)
	assert(bar.current()==game.foes[-5])
	select_key.shift_pressed = false
	select_key.keycode = KEY_ESCAPE
	root.push_input(select_key,true)
	assert(not bar.current() and not bar.auto)
	game.hero.position = Vector3(0,0,-3)
	game.foes[-16].actor.position = Vector3(1,0,-3)
	bar.cycle()
	bar.cycle()
	assert(bar.current()==game.foes[-5])
	select_key.keycode = KEY_1
	root.push_input(select_key,true)
	bar.tick(.016)
	assert(bar.auto and game.impact.waves[-1].targets.keys()==[-5])
	var other = game.foes[-16]
	other.prepare(game.hero.position)
	game.view()
	assert("Tessitrice" in game.encounter.title and "Guardia" in game.encounter.selected_title)
	other.wind = 0.
	other.warning.hide()
	other.clear_ground(false)
	game.impact.clear()
	game.strike = 0.
	game.combo = 0
	game.foes[-16].actor.position = Vector3(0,0,-16)
	game.hero.position = Vector3(0,0,24)
	bar.tick(.016)
	assert(not bar.auto and not bar.current() and game.strike==0.)
	game.hero.position = Vector3(0,0,-3)
	bar.cycle()
	for job in 6:
		game.path.job = job
		game.guard = 0.
		game.echo = 3.
		game.health = 50
		game.foes[-5].root = 0.
		bar.cooldown = 0.
		bar.activate(4)
		assert(bar.cooldown==12.)
		match job:
			0: assert(game.guard>1.)
			1: assert(game.foes[-5].root==2. and game.echo==1.)
			2: assert(game.riposte==3.)
			3: assert(game.foes[-5].root>1.)
			4: assert(game.health==82)
			5: assert(game.health==70 and game.echo==1.)
		bar.activate(4)
		assert(game.health<=82)
	game.path.branches = [0,0,3]
	bar.cooldown = 0.
	bar.activate(4)
	assert(bar.cooldown==9.)
	game.path.branches = [0,0,0]
	game.path.job = 0
	game.health = 100
	game.riposte = 0.
	game.echo = 0.
	var Foley = game.Foley
	Foley.heard.clear()
	bar.clear()
	game.hero.position = Vector3(2,0,-30)
	var boss = game.foes[-30].actor
	game.foes[-5].actor.position = Vector3(2,0,-32.6)
	game.foes[-5].root = 5.
	var origin = game.hero.position
	for hit in 3:
		var hp = game.remaining[-30]
		game.action(KEY_J)
		assert(game.hero.overhead==(hit==2))
		assert(game.combo==hit+1 and game.hero.hand==[1,-1,1][hit])
		for frame in 7:
			game._physics_process(1./60)
		assert(game.remaining[-30]==hp)
		game._physics_process(1./60)
		assert(game.remaining[-30]<hp and game.remaining[-5]==55 and boss.recoil>0)
		assert(game.facing.is_equal_approx(Vector3.LEFT))
		# The hero steps in until the blade reaches, never past the target.
		assert(game.hero.position.distance_to(boss.position)<=origin.distance_to(boss.position))
		assert(game.hero.position.distance_to(boss.position)>1.2)
		game.hero.position = origin
		game.reach_left = 0.
		game.action(KEY_J)
		assert(game.combo==hit+1)
		for frame in 18:
			game._physics_process(1./60)
	assert(game.remaining[-30]==58)
	game.action(KEY_K)
	game.action(KEY_B)
	game._physics_process(.3)
	assert(game.impact.waves[-1].age==0 and game.remaining[-30]==58)
	game.close()
	game.impact.advance(game,.18)
	assert(game.remaining[-30]==16 and game.remaining[-5]==55)
	game.impact.advance(game,.04)
	assert(game.remaining[-30]==16 and game.remaining[-5]==13)
	assert(game.impact.ribbons.size()==3)
	# Air, a cut, the bone on the third blow, the Echo. No blow without its sound.
	for id in ["swing","flesh","deep","surge"]:
		assert(id in Foley.heard)
	for frame in 60:
		game._physics_process(1./60)
	game.hero.position = boss.position
	game.action(KEY_J)
	game.impact.advance(game,.14)
	assert(game.combo==1 and not game.foes.has(-30))
	assert("fall" in Foley.heard and "gush" in Foley.heard)
	assert(game.satchel.fragments==3 and game.battle_bar.loot_time>0)
	game.hero.position = game.land.START
	game.strike = 0
	game.action(KEY_J)
	assert(game.combo==0)
	game.impact.advance(game,.8)
	assert(game.impact.waves.is_empty())
	game.strike = 0
	game.hero.position = game.foes[-5].actor.position
	game.action(KEY_J)
	game.evade()
	game.impact.advance(game,.16)
	assert(game.strike==0 and game.combo==0 and game.remaining[-5]==13)
	game.action(KEY_J)
	game.foes[-5].actor.position += Vector3.RIGHT*4
	game.impact.advance(game,.16)
	assert(game.combo==0 and game.remaining[-5]==13)
	game.echo = 0
	game.action(KEY_K)
	game.spirit = true
	game.refresh()
	assert(game.impact.waves.is_empty() and game.remaining[-5]==13)
	await create_timer(1.2).timeout
	assert(not is_instance_valid(boss))
	game.spirit = false
	game.refresh()
	game.cancel_motion()
	game.strike = 0.
	game.remaining[-5] = 55
	var pine = game.foes[-5]
	pine.actor.position = game.hero.position+Vector3.FORWARD*1.35
	var origin_step: Vector3 = game.hero.position+Vector3.BACK
	var slide: Vector3 = game.melee_step(origin_step,Vector3(.32,0,-2.))
	assert(is_equal_approx(slide.x,.32) and slide.z> -1.2 and slide.z<0.)
	assert(game.melee_step(origin_step,Vector3.BACK)==Vector3.BACK)
	pine.root = 0.
	pine.prepare(game.hero.position)
	game.view()
	game.action(KEY_V)
	assert(game.parry_wait>1. and pine.wind>0. and game.riposte==0.)
	game.parry_wait = 0.
	pine.wind = .18
	game.view()
	assert(game.encounter.can_parry and "Ora" in game.buttons[KEY_V].text)
	game.action(KEY_V)
	assert(pine.wind==0 and not pine.warning.visible and game.riposte>0)
	assert(game.hero.brace>0 and pine.root>=.7)
	game.action(KEY_J)
	game.impact.advance(game,.14)
	assert(game.remaining[-5]==13 and game.riposte==0.)
	game.strike = .12
	game.action(KEY_J)
	assert(game.queued_hit)
	game._physics_process(.13)
	assert(not game.queued_hit and game.strike>.3 and game.combo==2)
	game.strike = .1
	game.action(KEY_J)
	game.action(KEY_B)
	assert(not game.queued_hit)
	game.close()
	game.impact.clear()
	game.strike = 0.
	game.combo = 2
	game.chain_left = .4
	game.remaining[-5] = 55
	pine.root = 0.
	pine.prepare(game.hero.position)
	game.action(KEY_J)
	assert(game.impact.waves[-1].fx.material_override.get_shader_parameter("overhead"))
	game.impact.advance(game,.14)
	assert(pine.wind==0. and pine.break_wait>0. and game.remaining[-5]==19)
	var caster = game.foes[-16]
	caster.actor.position = game.hero.position+Vector3.RIGHT*2.35
	caster.sequence = 2
	caster.prepare(game.hero.position)
	caster.wind = .16
	game.parry_wait = 0.
	game.view()
	assert(caster.inner>0. and caster.contains(game.hero.position))
	assert(not game.encounter.can_parry and game.parry_target()==null)
	game.action(KEY_V)
	assert(caster.wind>0. and game.riposte==0.)
	caster.stagger()
	game.impact.clear()
	game.strike = 0.
	game.hero.position = game.land.START
	await process_frame
	# Left click selects, right click also starts the automatic attack.
	var prey = game.foes.values()[0]
	game.battle_bar.clear()
	prey.actor.position = game.hero.position+Vector3(0,0,-1.5)
	game.view()
	var click := InputEventMouseButton.new()
	click.position = game.camera.unproject_position(prey.actor.global_position+Vector3.UP*1.2)
	for index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
		click.button_index = index
		for down in [true,false]:
			click.pressed = down
			root.push_input(click,true)
		assert(game.battle_bar.current()==prey)
		assert(game.battle_bar.auto==(index==MOUSE_BUTTON_RIGHT))
	game.hero.brace = 0.
	game._physics_process(1./60)
	assert(game.strike>0)
	game.battle_bar.clear()
	game.strike = 0.
	var key := InputEventKey.new()
	key.keycode = KEY_J
	key.pressed = true
	root.push_input(key,true)
	for i in 30:
		game._physics_process(1./60)
	assert(game.key_attack and game.strike>0.)
	key.pressed = false
	root.push_input(key,true)
	assert(not game.key_attack)
	await create_timer(.8).timeout
	DirAccess.remove_absolute(game.file)
	game.free()
	await create_timer(.25).timeout
	print("PASS impact")
	quit()
