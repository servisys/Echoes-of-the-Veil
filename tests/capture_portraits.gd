extends SceneTree

# The heads of the mounts for the page of Ivo, on nothing, four coats to a row.
# godot --script res://tests/capture_portraits.gd -- /tmp/mounts.png
# then: cwebp -q 90 /tmp/mounts.png -o assets/icons/mounts.webp
const FACE := 192
func _initialize():
	run.call_deferred()

func run():
	var Mounts = load("res://mounts.gd")
	var box := SubViewport.new()
	box.size = Vector2i(FACE,FACE)*2
	box.transparent_bg = true
	box.own_world_3d = true
	box.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(box)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(.7,.74,.84)
	env.environment.ambient_light_energy = 1.
	box.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-.7,.9,0)
	sun.light_energy = 2.1
	sun.light_color = Color(1.,.93,.82)
	box.add_child(sun)
	var camera := Camera3D.new()
	camera.fov = 24
	box.add_child(camera)
	var sheet := Image.create_empty(FACE*4,FACE*Mounts.KINDS.size(),false,Image.FORMAT_RGBA8)
	for id in Mounts.COUNT:
		var steed = load("res://steed.gd").new()
		box.add_child(steed)
		steed.build(false,id/4,Mounts.COATS[id/4][id%4])
		steed.quiet = true
		# The bay is nearly black on the dark of a medallion.
		sun.light_energy = 4.6 if id==0 else (3.6 if id in [20,23,26,30,35,36,39,41,47] else 2.1)
		for i in 12:
			steed.pose(1./30,0.,0.)
		var head: Vector3 = steed.carried("head",steed.skeleton.get_bone_global_rest(steed.bones.head).origin)
		var aim: Vector3 = head+[Vector3(0,-.12,.0),Vector3(0,.3,-.02),Vector3(0,-.02,.0),Vector3(0,.0,-.05),Vector3(0,-.12,.0),Vector3(0,-.08,-.12),Vector3(0,-.02,-.1),Vector3(0,-.1,-.1),Vector3(0,-.03,-.15),Vector3(0,.15,-.05),Vector3(0,-.12,-.1),Vector3(0,-.05,-.25)][id/4]
		camera.position = aim+Vector3(1.5,.25,-2.1).normalized()*[3.6,4.,3.1,2.7,3.6,3.5,3.1,3.2,3.2,5.,4.2,4.3][id/4]
		camera.look_at(aim)
		for i in 2:
			await RenderingServer.frame_post_draw
		var shot := box.get_texture().get_image()
		shot.convert(Image.FORMAT_RGBA8)
		shot.resize(FACE,FACE,Image.INTERPOLATE_LANCZOS)
		# Round, to lie on a medallion.
		for y in FACE:
			for x in FACE:
				var c := shot.get_pixel(x,y)
				c.a *= smoothstep(FACE*.5,FACE*.5-4.,Vector2(x+.5,y+.5).distance_to(Vector2(FACE,FACE)*.5))
				shot.set_pixel(x,y,c)
		sheet.blit_rect(shot,Rect2i(0,0,FACE,FACE),Vector2i(id%4,id/4)*FACE)
		steed.free()
	sheet.save_png(OS.get_cmdline_user_args()[0])
	quit()
