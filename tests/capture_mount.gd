extends SceneTree

# Pictures of the hero in the saddle, from the side, the front and behind.
# godot --script res://tests/capture_mount.gd -- /tmp/out [origin,speed,mount ...]
var g

func _initialize():
	run.call_deferred()

func run():
	var args := OS.get_cmdline_user_args()
	g = preload("res://world.tscn").instantiate()
	g.file = "user://capture-%s.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	g.land.road.rehearse(g,"mare")
	g.hud.hide()
	# Drawing only the frames that are kept saves most of the time.
	RenderingServer.render_loop_enabled = false
	# A grey room of its own, so that nothing stands in the way.
	var room := MeshInstance3D.new()
	room.mesh = SphereMesh.new()
	room.mesh.radius = 9.
	room.mesh.height = 18.
	room.mesh.flip_faces = true
	var wall := StandardMaterial3D.new()
	wall.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	wall.albedo_color = Color(.3,.33,.38)
	wall.disable_fog = true
	room.material_override = wall
	g.add_child(room)
	var lamp := OmniLight3D.new()
	lamp.omni_range = 14.
	lamp.light_energy = 2.6
	g.add_child(lamp)
	for shot in args.slice(1):
		var spec: PackedStringArray = shot.split(",")
		g.hero.position = Vector3(0,0,24)
		g.path.origin = int(spec[0])
		g.view()
		g.satchel.apply(g)
		g.hero.look.outfit(g)
		if spec.size()>2:
			g.ride.owned = (1<<g.ride.Mounts.COUNT)-1
			g.ride.pick(g,int(spec[2]))
		if not g.ride.active():
			g.ride.whistle(g)
			for i in 100:
				g._physics_process(1./30)
		print(shot," mode ",g.ride.mode)
		var fast := float(spec[1])
		for i in 60:
			g.ride.speed = fast
			g.ride.steed.pose(1./30,fast/30.,0.)
			g.hero.pose(1./30,fast/30.,0.,0.,0.,0.,0.,0.)
		var look = g.hero.look
		print("look ",look.position," scale ",look.scale," hero ",g.hero.position," steed ",g.ride.steed.position," saddle ",look.saddle)
		print("pelvis ",look.skeleton.global_transform*look.skeleton.get_bone_global_pose(look.skeleton.find_bone("pelvis")).origin)
		var side := 0
		for way: Vector3 in [Vector3(3.4,.2,-.3),Vector3(-1.6,.5,-3.4),Vector3(1.8,1.,3.)]:
			var turned: Vector3 = way.rotated(Vector3.UP,g.hero.rotation.y)
			g.camera.position = g.hero.position+turned+Vector3.UP*1.6
			g.camera.look_at(g.hero.position+Vector3.UP*1.55)
			# Only the head, from near.
			if OS.has_environment("HEAD"):
				var head: Vector3 = g.ride.steed.to_global(g.ride.steed.carried("head",g.ride.steed.spec.bit*Vector3(0,1,1)))
				g.camera.position = head+turned*.42+Vector3.UP*.25
				g.camera.look_at(head)
			room.position = g.hero.position
			lamp.position = g.camera.position+Vector3(0,2.,0)
			RenderingServer.render_loop_enabled = true
			for i in 3:
				await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s-%s-%d.png"%[args[0],shot.replace(",","_"),side])
			side += 1
			RenderingServer.render_loop_enabled = false
	quit()
