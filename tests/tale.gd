extends SceneTree

# Story pages: readable on a phone, every answer reachable, long words scroll.
func _initialize():
	run.call_deferred()

func check(g,story: String,rows: int,scrolls: bool):
	var list := []
	for i in rows:
		list.append(["Intreccia i nomi di chi è disposto a prestarli",g.close])
	g.land.road.sheet(g,"ORSOLA, CAPITANA DI PORTO",story,list)
	for i in 4:
		await process_frame
	var tale = g.panel.find_child("Story",true,false)
	var screen: Rect2 = root.get_visible_rect()
	assert(screen.encloses(g.panel.get_global_rect()),"page on the glass")
	for b in g.panel.find_children("*","Button",true,false):
		assert(g.panel.get_global_rect().encloses(b.get_global_rect()),"answer on the page")
		assert(not b.get_global_rect().intersects(tale.get_global_rect()))
	assert(tale.below==scrolls,"%d letters, %d answers: %s"%[story.length(),rows,tale.below])
	return tale

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://tale-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var line := "«Io tengo il conto dei morti. Non dei nomi: dei morti. Qualcuno deve dire loro che è finita.» "
	for phone in [false,true]:
		if phone:
			g.skin.fingers()
		for size in [Vector2i(1152,648),Vector2i(956,440)]:
			root.size = size
			await process_frame
			await check(g,line,1,false)
			await check(g,line.repeat(3),2,false)
			await check(g,line.repeat(20),6,true)
	var tale = await check(g,line.repeat(20),2,true)
	assert(tale.text.get_theme_font_size("font_size")>=30)
	# To the end with a wheel or a finger: the arrow goes away.
	tale.scroll.scroll_vertical = 99999
	await process_frame
	await process_frame
	assert(not tale.below)
	g.close()
	# A long sentence takes two lines, stays large and stays longer.
	g.say("Saverna • «Il timone… è tuo. Non so più da che parte girarlo.»   Fama +6")
	g.note.show()
	await process_frame
	await process_frame
	assert(g.note.get_line_count()<=2 and g.note.get_theme_font_size("font_size")>=27)
	assert(g.message_time>5.)
	g.say("Il gioco")
	assert(g.message_time==3.2)
	print("PASS tale")
	quit()
