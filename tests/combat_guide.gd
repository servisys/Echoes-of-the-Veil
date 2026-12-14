extends SceneTree

const Combat = preload("res://combat_guide.gd")

func _initialize():
	run.call_deferred()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://combat-guide-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.interact()
	var q = g.quest
	var pine = g.foes[-5]
	var rune = g.foes[-16]
	g.hero.position.z = -9
	g.view()
	assert(q.keys==[KEY_K] and "distanza" in q.instruction)
	g.echo = 3
	g.view()
	assert(q.keys.is_empty())
	g.hero.position.z = -8.5
	g.forms.curse = 2
	g.forms.left = 4
	g.echo = 0
	g.view()
	assert(q.keys==[KEY_J] and "bestiale" in q.instruction and "bloccata" in g.status.text)
	g.forms.left = 0
	g.path.job = 5
	g.path.secret = true
	g.health = 6
	g.view()
	assert(q.keys.is_empty())
	g.health = 7
	g.view()
	assert(q.keys==[KEY_K])
	g.hero.position.z = -6
	pine.prepare(g.hero.position)
	rune.prepare(g.hero.position)
	pine.root = 2
	g.view()
	assert("Runa" in q.instruction and "Tessitrice" in g.encounter.title)
	assert(q.keys==[KEY_L] and not q.escape.is_zero_approx())
	var direction = q.escape
	var move := Combat.exit_vector(g)
	assert(not Combat.exposed(g,g.hero.position+move))
	assert("freccia" in g.task.text)
	var block = g.hero.position+move*.5
	g.land.blockers.append(Vector3(block.x,.55,block.z))
	var alternative := Combat.exit_vector(g)
	assert(not alternative.is_zero_approx() and not alternative.is_equal_approx(move))
	assert(not Combat.exposed(g,g.hero.position+alternative))
	g.land.blockers.pop_back()
	g.yaw += PI
	g.dash = .6
	g.view()
	assert(q.escape.is_equal_approx(-direction) and q.keys.is_empty())
	g.hero.position += move
	g.view()
	assert(q.escape.is_zero_approx() and "Al sicuro" in q.instruction)
	g.hero.position -= move
	pine.root = 0
	g.view()
	assert("Impatto" in q.instruction)
	g.spirit = true
	g.view()
	assert(q.escape.is_zero_approx())
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(1.3).timeout
	print("PASS combat_guide")
	quit()
