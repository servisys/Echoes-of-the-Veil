extends SceneTree

# The mounts by themselves in a grey room, every coat in one picture.
# godot --script res://tests/capture_steeds.gd -- /tmp/out [kind,coat,speed,camera ...]
# Camera: 0 from the side, 1 from the front, 2 from behind, 3 the head, 4 the belly, 5 the pack.
func _initialize():
	run.call_deferred()

func run():
	var Mounts = load("res://mounts.gd")
	var args := OS.get_cmdline_user_args()
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(.33,.36,.4)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(.6,.68,.8)
	env.environment.ambient_light_energy = .7
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-.8,.6,0)
	sun.light_energy = 1.7
	sun.light_color = Color(1.,.93,.82)
	sun.shadow_enabled = true
	world.add_child(sun)
	var floor_ := MeshInstance3D.new()
	floor_.mesh = PlaneMesh.new()
	floor_.mesh.size = Vector2(30,30)
	world.add_child(floor_)
	var camera := Camera3D.new()
	camera.fov = 38
	world.add_child(camera)
	for shot in args.slice(1):
		var spec := shot.split(",")
		var steed = load("res://steed.gd").new()
		world.add_child(steed)
		steed.build(OS.has_environment("HARNESS"),int(spec[0]),Mounts.COATS[int(spec[0])][int(spec[1])])
		steed.quiet = true
		var fast := float(spec[2])
		for i in int(OS.get_environment("STEPS")) if OS.has_environment("STEPS") else 53:
			steed.pose(1./30,fast/30.,0.)
		camera.position = [Vector3(5.6,1.7,-.3),Vector3(2.6,1.9,-5.2),Vector3(2.6,2.3,4.8),Vector3(1.5,2.,-3.2),Vector3(2.6,.7,-3.),Vector3(1.6,2.1,2.6)][int(spec[3])]
		var head: Vector3 = steed.carried("head",steed.skeleton.get_bone_global_rest(steed.bones.head).origin)
		camera.look_at(Vector3(0,1.25,-.1) if spec[3]!="3" else head+Vector3(0,.0,-.2))
		for i in 3:
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s-%s.png"%[args[0],shot.replace(",","_")])
		steed.free()
	quit()
