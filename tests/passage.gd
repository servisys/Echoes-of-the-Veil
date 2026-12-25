extends SceneTree

# Every defeat leads beyond the Veil: the body stays, memories give life back,
# and the way out at once is always open.
func _initialize():
	run.call_deferred()

func start(file):
	var g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	return g

func die(g,z: int):
	var foe = g.foes[z]
	g.guard = 0.
	g.jump = 0.
	g.roll = 0.
	g.hero.position = foe.actor.position+Vector3(0,0,1.2)
	foe.prepare(g.hero.position)
	g.health = 1
	foe.wind = .001
	g.enemies(.016)

func run():
	var file := "user://passage-%d.cfg"%Time.get_ticks_usec()
	var g = start(file)
	g.interact()
	g.remaining[-16] = 30
	die(g,-16)
	var p = g.passage
	assert(g.spirit and p.walking and p.count==3 and g.hero.position==g.land.START)
	assert(p.husk.visible and p.beacon.visible and not g.foes[-16].actor.visible)
	assert(g.waypoint()==p.body and p.life()==40)
	g.view()
	assert(g.quest.chapter=="Oltre il Velo" and not g.buttons[KEY_J].visible)
	# Every memory stands where the spirit can walk.
	for i in 3:
		var at: Vector3 = p.place(g,i)
		assert(at.distance_to(g.land.walkable(at,at))<.05)
	g.hero.position = p.place(g,1)
	g._physics_process(.016)
	assert(p.taken==2 and p.life()==60 and not p.motes[1].visible)
	g.free()
	# The walk survives closing the game.
	g = start(file)
	p = g.passage
	assert(g.spirit and p.walking and p.taken==2 and p.count==3 and p.husk.visible)
	g.interact()
	assert(g.spirit)
	g.hero.position = p.body
	g.view()
	assert(g.quest.ready_here and g.buttons[KEY_E].text.contains("Rialzati"))
	g.interact()
	assert(not g.spirit and not p.walking and g.health==60 and g.guard>2.)
	assert(g.remaining[-16]==30 and g.foes[-16].actor.visible and g.foes[-16].root>=2.)
	assert(not p.husk.visible and g.hero.position.distance_to(p.body)<1.5)
	for mesh in g.hero.look.find_children("*","MeshInstance3D",true,false):
		assert(p.veil==null or mesh.material_overlay!=p.veil)
	# Back at once.
	die(g,-5)
	assert(p.walking)
	g.interact(true)
	assert(not g.spirit and g.health==100 and g.hero.position==g.land.START)
	# The bell guardian still opens the way to the Guide.
	die(g,-30)
	assert(g.spirit and g.hero.position==g.land.ABBEY)
	g.hero.position = g.land.GUIDE
	g.interact()
	assert(g.discovered)
	g.interact(true)
	assert(not g.spirit and g.hero.position==g.land.ABBEY)
	g.free()
	DirAccess.remove_absolute(file)
	await create_timer(1.4).timeout
	print("PASS passage")
	quit()
