extends SceneTree

# The page of the looks as a Pixel 8 Pro shows it under the bar of the browser,
# and on a common screen. Pictures in build/.
const Glass = preload("res://glass.gd")
const Roster = preload("res://roster.gd")

func _initialize():
	run.call_deferred()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://capture-visage-%s.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	for screen in [["pixel",Vector2i(1670,648),[0,0,24,368]],["desk",Vector2i(1152,648),[0,0,0,1080]]]:
		Glass.trial = PackedFloat64Array(screen[2])
		root.size = screen[1]
		for shot in [["corpo",0,2],["capelli",1,0],["occhi",1,1]]:
			Roster.draft = {"name":"Vesna","origin":shot[2],"vocation":"ladro","visage":[shot[1],0,0,0,1,1,1,1,8,2,0]}
			Roster.draft.step = 2
			Roster.forge(g)
			if shot[0]!="corpo":
				g.panel.find_child("Shelf%d"%(5 if shot[0]=="capelli" else 2),true,false).pressed.emit()
			for i in 6:
				await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://build/aspetto_%s_%s.png"%[screen[0],shot[0]])
	quit()
