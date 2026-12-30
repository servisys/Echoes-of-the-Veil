extends SceneTree

func _initialize():
	run.call_deferred()

func touch(id,pos,down):
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = pos
	e.pressed = down
	root.push_input(e,true)

func drag(id,pos,delta):
	var e := InputEventScreenDrag.new()
	e.index = id
	e.position = pos
	e.relative = delta
	root.push_input(e,true)

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://touch-%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	var bar = game.battle_bar
	var deck = game.deck
	assert(bar.visible and not deck.visible)
	# The first finger replaces the desktop bar with the thumb controls.
	touch(0,Vector2(600,300),true)
	touch(0,Vector2(600,300),false)
	assert(deck.visible and not bar.visible)
	var skill: Vector2 = deck.center(KEY_5)
	assert(deck.at(skill)==KEY_5)
	touch(0,skill,true)
	assert(bar.cooldown==12. and game.guard>1. and game.finger==-1)
	touch(0,skill,false)
	# Round controls never overlap and stay on the glass.
	for a in deck.RING:
		assert(Rect2(Vector2.ZERO,deck.size).encloses(deck.area(a)) and deck.reach(a)==deck.SIZE)
		for b in deck.RING:
			assert(a==b or deck.center(a).distance_to(deck.center(b))>deck.reach(a)+deck.reach(b))
		for b in deck.PILLS:
			assert(not deck.area(b).intersects(deck.area(a)))
	# The picture they are painted on is shown in two pieces: none is cut.
	for a in deck.PILLS:
		assert(deck.spot_of(a).y-deck.PILL.y*.5-8.>=deck.BAND)
	for a in deck.RING:
		assert(deck.spot_of(a).y-deck.reach(a)-5.>=deck.BAND)
	for a in deck.MENU:
		assert(deck.spot_of(a).y+deck.reach(a)+5.<=deck.BAND)
	assert(deck.plain("F Parla a Mira")=="Parla a Mira")
	assert(deck.plain("In mischia • Tieni J")=="In mischia • Tieni premuto Colpo")
	assert("premi" not in deck.plain("Alla campana premi G. Sotto l’arco premi F e poi G."))
	assert(deck.plain("1 • Colpo finale")=="Colpo finale" and deck.plain("Ora • 3 Para   /   CTRL Schiva")=="Ora • Para   /   Schiva")
	assert(deck.plain("2 Usa Eco accanto alla lente")=="Usa Eco accanto alla lente" and deck.plain("Voci • 2 Fama")=="Voci • 2 Fama")
	assert(deck.plain("3 • Para ora e rispondi con 1")=="Para ora e rispondi con Colpo")
	game.guard = 0.
	var start := Vector2(157,410)
	touch(0,start,true)
	assert(game.pad.held and game.finger==0)
	drag(0,start+Vector2.UP*5,Vector2.UP*5)
	assert(game.stick==Vector2.ZERO)
	drag(0,start+Vector2.UP*130,Vector2.UP*125)
	assert(game.stick.is_equal_approx(Vector2.UP))
	for key in [KEY_SPACE]:
		var point = game.buttons[key].get_global_rect().get_center()
		touch(1,point,true)
		touch(1,point,false)
	assert(game.running and game.jump>0 and game.stick==Vector2.UP)
	var hit = game.buttons[KEY_J].get_global_rect().get_center()
	touch(1,hit,true)
	assert(game.strike>0)
	for i in 35:
		game._physics_process(1.0/60)
	assert(game.strike>0 and game.hero.position.z<7)
	touch(1,hit,false)
	assert(game.held_keys.is_empty())
	var turn := Vector2(785,235)
	touch(2,turn,true)
	drag(2,turn+Vector2.RIGHT*95,Vector2.RIGHT*95)
	assert(game.yaw< -0.5 and game.stick==Vector2.UP)
	# A second finger on the view changes the distance.
	var far: float = game.zoom
	touch(3,turn+Vector2.UP*100,true)
	drag(3,turn+Vector2.UP*190,Vector2.UP*90)
	assert(game.zoom<far and game.pinch==3)
	touch(3,turn,false)
	touch(2,turn,false)
	assert(game.pinch==-1 and game.turning==-1)
	var dodge = game.buttons[KEY_L].get_global_rect().get_center()
	touch(1,dodge,true)
	touch(1,dodge,false)
	assert(game.roll>0 and game.jump==0 and game.finger==0)
	touch(0,start,false)
	assert(not game.pad.held and game.stick==Vector2.ZERO)
	game.action(KEY_N)
	assert(Vector3.FORWARD.rotated(Vector3.UP,game.yaw).is_equal_approx(game.hero.position.direction_to(game.land.MIRA)))
	touch(0,start,true)
	touch(1,game.buttons[KEY_B].get_global_rect().get_center(),true)
	assert(not game.panel)
	touch(1,game.buttons[KEY_B].get_global_rect().get_center(),false)
	assert(game.panel and game.finger==-1 and not game.pad.held)
	game.close()
	game.cancel_motion()
	game.strike = 0.
	game.view()
	touch(0,hit,true)
	assert(game.strike>0. and game.held_keys.has(0))
	for i in 29:
		game._physics_process(1./60)
	assert(game.strike>.25)
	touch(0,hit,false)
	assert(game.held_keys.is_empty())
	game.hero.position = Vector3(-8,0,79)
	game.stage = 3
	game.phase = 4
	game.village.started = true
	game.village.found = 1
	assert(game.next_point()==Vector3(0,0,79))
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(FileAccess.file_exists(game.file))
	DirAccess.remove_absolute(game.file)
	# Let the 360 ms strike clips finish before detaching their players.
	await create_timer(.65).timeout
	game.free()
	await create_timer(.3).timeout
	print("PASS touch")
	quit()
