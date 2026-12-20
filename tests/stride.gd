extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var game = preload("res://world.tscn").instantiate()
	game.file = "user://motion-%d.cfg"%Time.get_ticks_usec()
	root.add_child(game)
	game.set_physics_process(false)
	var hero = game.hero
	var dt := 1./60
	var origin: Vector3 = hero.position
	var knee = hero.get_node("Leg1/Knee")
	var elbow = hero.get_node("Arm1/Elbow")
	game.stick = Vector2.UP
	for i in 12:
		game._physics_process(dt)
	assert(hero.position.z<origin.z and hero.weight==1)
	assert(elbow.rotation.x>.6 and hero.get_node("Leg-1/Knee").rotation.x<-.5)
	game.stick = Vector2.ZERO
	var phase: float = hero.phase
	for i in 12:
		game._physics_process(dt)
	assert(hero.phase==phase and hero.weight==0 and is_zero_approx(knee.rotation.x))
	hero.position = Vector3(0,0,-39)
	game.stick = Vector2.UP
	for i in 15:
		game._physics_process(dt)
	assert(hero.phase==phase and hero.position.z==-39)
	hero.pose(dt,0,.2,0,0)
	assert(hero.get_node("Arm1").rotation.x>1)
	var forehand = hero.get_node("Arm1").rotation.y
	hero.hand = -1
	hero.pose(dt,0,.2,0,0)
	assert(hero.get_node("Arm1").rotation.x>1 and hero.get_node("Arm1").rotation.y*forehand<0)
	hero.hand = 1
	hero.overhead = true
	hero.pose(dt,0,.34,0,0)
	assert(hero.get_node("Arm1").rotation.x>1.8)
	hero.pose(dt,0,0,4,0)
	assert(hero.cast>0)
	hero.pose(dt,0,0,3.98,.13)
	assert(knee.rotation.x<-.6)
	hero.sample(Vector3.ZERO)
	assert(hero.speed==0)
	hero.sample(Vector3.FORWARD*.27)
	assert(is_equal_approx(hero.speed,5.4))
	hero.network_pose(.16,{"strike":0,"echo":0,"rush":0})
	assert(hero.speed==0)
	hero.sample(game.land.CRYPT)
	assert(hero.speed==0)
	game.free()
	print("PASS stride")
	quit()
