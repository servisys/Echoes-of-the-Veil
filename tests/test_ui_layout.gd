extends SceneTree

func _initialize():
	run.call_deferred()

func drag(g,source,target):
	for i in 4:
		await process_frame
	var a = g.panel.find_child(source,true,false).get_global_rect().get_center()
	var b = g.panel.find_child(target,true,false).get_global_rect().get_center()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.button_mask = MOUSE_BUTTON_MASK_LEFT
	click.position = a
	click.pressed = true
	root.push_input(click,true)
	for i in range(1,6):
		var motion := InputEventMouseMotion.new()
		motion.position = a.lerp(b,i/5.)
		motion.relative = (b-a)/5.
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(motion,true)
		await process_frame
	assert(root.gui_is_dragging())
	click.position = b
	click.pressed = false
	click.button_mask = 0
	root.push_input(click,true)
	await process_frame
	assert(not root.gui_is_dragging())

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://layout-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	var sheet = g.CharacterSheet
	assert(not sheet.accepts(g,1,0) and not sheet.accepts(g,99,1))
	g.path.owned = [true,true,true,true]
	g.satchel.owned = [true,true,true,true]
	assert(not sheet.accepts(g,8,4))
	g.descent.completed = 3
	g.health = 71
	sheet.open(g,1)
	for size in [Vector2i(480,240),Vector2i(1152,648),Vector2i(1280,720)]:
		root.size = size
		for i in 5:
			await process_frame
		assert(root.gui_get_focus_owner()!=null)
		for id in ["DropSlot0","DropSlot3","Stash","PackItem3","PackRelic3","PackCharm2","PackCharm3","DropSlot4"]:
			var control = g.panel.find_child(id,true,false)
			assert(g.panel.get_global_rect().encloses(control.get_global_rect()))
	await drag(g,"PackItem1","DropSlot3")
	assert(g.satchel.weapon==0)
	for id in range(1,11):
		var slot = sheet.SLOTS[id]
		var source = "PackItem%d"%id if id<4 else ("PackRelic%d"%(id-4) if id<8 else "PackCharm%d"%(id-7))
		var target = "DropSlot%d"%slot
		await drag(g,source,target)
		assert(sheet.equipped(g)[slot]==id)
		await drag(g,target,"Stash")
		assert(sheet.equipped(g)==[0,-1,-1,-1,-1])
		assert(g.health==71 and g.path.damage(false,0)==28 and g.path.damage(true,0)==42)
		assert(not g.hero.has_node("Leg1/Knee/BootStrap"))
	g.close()
	await process_frame
	assert(root.gui_get_focus_owner()==null)
	DirAccess.remove_absolute(g.file)
	g.free()
	print("PASS test_ui_layout")
	quit()
