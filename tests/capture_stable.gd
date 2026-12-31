extends SceneTree

# The menu of the cart and the page of the mounts.
# godot --script res://tests/capture_stable.gd -- /tmp/out [origin,level,kind,owned ...]
func _initialize():
	run.call_deferred()

func run():
	var args := OS.get_cmdline_user_args()
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://capture-%s.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.land.road.rehearse(g,"mare")
	g.hero.position = g.ride.STOPS[0][1]+Vector3(1,0,0)
	g.satchel.coins = 260
	g.view()
	for shot in args.slice(1):
		var spec: PackedStringArray = shot.split(",")
		g.path.origin = int(spec[0])
		g.path.renown = 0
		g.path.feats = 0
		g.path.grow_to(int(spec[1]))
		g.ride.owned = int(spec[3])
		g.ride.mine = 0
		while g.ride.mine<g.ride.Mounts.COUNT and not g.ride.has(g.ride.mine):
			g.ride.mine += 1
		if g.ride.mine==g.ride.Mounts.COUNT:
			g.ride.mine = -1
		if spec[2]=="menu":
			g.ride.menu(g,0)
		elif spec[2]=="market":
			g.CharacterSheet.open(g,2)
		else:
			load("res://stable.gd").open(g,int(spec[2]))
		for i in 4:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("%s-%s.jpg"%[args[0],shot.replace(",","_")],.88)
	quit()
