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
	assert(root.msaa_3d==Viewport.MSAA_4X)
	# One slow reading is forgiven, a slow spell lowers the picture.
	q.judge(1./30)
	q.judge(1./60)
	q.judge(1./30)
	assert(q.step==1)
	for i in 3:
		q.judge(1./30)
	assert(q.step==4 and g.land.moon.shadow_enabled and root.msaa_3d==Viewport.MSAA_DISABLED)
	# The lightest picture is no faster: the phone itself holds thirty frames,
	# so the picture that was there before comes back and stays.
	q.judge(1./30)
	assert(q.step==1 and q.capped>0)
	for i in 20:
		q.judge(1./30)
	assert(q.step==1)
	# A step that was too slow is tried again after a long smooth spell only,
	# and later still when it fails again.
	q.settle()
	for mean in [1./30,1./30,1./60]:
		q.judge(mean)
	assert(q.step==2 and q.ceiling==2)
	for i in 10:
		q.judge(1./60)
	assert(q.step==2)
	q.judge(1./60)
	assert(q.step==1)
	for i in 2:
		q.judge(1./30)
	assert(q.step==2 and q.patience==24)
	# With room to spare the picture climbs to the top.
	q.settle()
	for i in 4:
		q.judge(1./60)
	assert(q.step==0)
	# Not where the phone took the graphics away lately.
	q.best = 2
	q.settle()
	assert(q.step==2)
	for i in 30:
		q.judge(1./60)
	assert(q.step==2)
	q.best = 0
	q.settle()
	# The last colours come after the scene on every device, so that a lower
	# resolution never prepares the materials again. Phones do without the
	# shade in corners, and the lightest picture without the spill of light.
	assert(g.land.atmosphere.adjustment_enabled)
	assert(g.land.atmosphere.glow_enabled and not g.land.atmosphere.ssao_enabled)
	q.apply(4)
	assert(not g.land.atmosphere.glow_enabled and g.land.air.dust.multimesh.visible_instance_count<40)
	q.apply(0)
	# A computer gives up shadows and grass before any line, smooths the edges
	# at every step and by itself never goes under 1080 lines.
	q.desk()
	assert(q.DESK.size()==q.STEPS.size())
	for i in 3:
		q.apply(i)
		assert(root.scaling_3d_scale==1.)
	assert(bed.visible_instance_count<bed.instance_count)
	assert(q.DESK.all(func(row): return row[4]!=Viewport.MSAA_DISABLED))
	q.settle()
	for i in 3:
		q.judge(1./30)
	assert(q.step==3 and q.DESK[3][0]==1080.)
	# No faster there either: the better picture comes back, as on a phone.
	q.judge(1./30)
	assert(q.step==1 and q.capped>0)
	q.steps = q.STEPS
	q.last = q.STEPS.size()-1
	q.settle()
	# The bar of the arts is drawn again only when something on it changes.
	var bar = g.battle_bar
	bar.refresh()
	var seen: Array = bar.sight()
	assert(seen==bar.sight())
	g.echo = 3.
	assert(seen!=bar.sight())
	g.echo = 0.
	# The options offer a fixed choice, which stays until changed.
	g.CharacterSheet.open(g,7)
	for wanted in [0,2,4,1]:
		assert(g.CharacterSheet.Folio.use(g,"Quality"))
		assert(g.land.moon.shadow_enabled==(wanted!=4))
		assert(q.step==wanted and q.is_processing()==(q.choice==0))
	assert("Automatica"==g.panel.find_child("Quality",true,false).caption)
	# The readout is off until asked for.
	assert(not g.gauge.visible)
	assert(g.CharacterSheet.Folio.use(g,"Gauge"))
	assert(g.gauge.visible)
	g.close()
	g.gauge.span = 1.
	g.gauge.frames = 50
	g.gauge._process(.02)
	assert("FPS" in g.gauge.text)
	DirAccess.remove_absolute(q.FILE)
	Engine.max_physics_steps_per_frame = 8
	root.scaling_3d_scale = 1.
	root.msaa_3d = Viewport.MSAA_DISABLED
	g.free()
	await create_timer(.2).timeout
	print("PASS quality")
	quit()
