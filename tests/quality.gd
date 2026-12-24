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
	assert(q.step==3 and not g.land.moon.shadow_enabled)
	q.judge(1./30)
	q.judge(1./30)
	assert(q.step==4 and Engine.max_fps==30)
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
		assert(q.step==wanted and q.is_processing()==(q.choice==0))
	assert("Automatica" in pick.text)
	g.close()
	DirAccess.remove_absolute(q.FILE)
	Engine.max_fps = 0
	root.scaling_3d_scale = 1.
	g.free()
	await create_timer(.2).timeout
	print("PASS quality")
	quit()
