extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://quality-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var q = g.quality
	assert(q.step==-1 and root.scaling_3d_scale==1. and not g.land.meadow.is_empty())
	g.skin.fingers()
	assert(q.step==1 and g.land.moon.shadow_enabled)
	var bed: MultiMesh = g.land.meadow[0].multimesh
	assert(bed.visible_instance_count<bed.instance_count)
	# Slow frames lower the picture, a smooth spell raises it once more, but
	# never back to the step that was too slow.
	q.judge(1./30)
	q.judge(1./30)
	assert(q.step==3 and g.land.moon.shadow_enabled)
	q.judge(1./30)
	assert(q.step==4)
	# The lightest picture is no faster: the phone itself holds thirty frames,
	# so the picture that was there before comes back and stays.
	q.judge(1./30)
	assert(q.step==1 and q.capped>0)
	for i in 20:
		q.judge(1./30)
	assert(q.step==1)
	q.capped = 0
	for mean in [1./20,1./24,1./30,1./40]:
		q.judge(mean)
	assert(q.step==4 and q.ceiling==4)
	for i in 40:
		q.judge(1./60)
	assert(q.step==4 and q.ceiling==4)
	q.ceiling = 0
	q.apply(2)
	for i in 6:
		q.judge(1./60)
	assert(q.step==1)
	# The diary offers a fixed choice, which stays until changed.
	g.menu(false)
	var pick: Button = g.panel.find_child("Quality",true,false)
	for wanted in [0,2,4,1]:
		pick.pressed.emit()
		assert(g.land.moon.shadow_enabled==(wanted!=4))
		assert(q.step==wanted and q.is_processing()==(q.choice==0))
	assert("Automatica" in pick.text)
	# The readout is off until asked for.
	assert(not g.gauge.visible)
	g.panel.find_child("Gauge",true,false).pressed.emit()
	assert(g.gauge.visible)
	g.close()
	g.gauge.span = 1.
	g.gauge.frames = 50
	g.gauge._process(.02)
	assert("FPS" in g.gauge.text)
	DirAccess.remove_absolute(q.FILE)
	Engine.max_physics_steps_per_frame = 8
	root.scaling_3d_scale = 1.
	g.free()
	await create_timer(.2).timeout
	print("PASS quality")
	quit()
