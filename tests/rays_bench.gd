extends "res://tests/look.gd"

# How many frames a second the full renderer gives, without and with the
# travelling light. On the computer to be measured, from the project folder:
# godot --rendering-method forward_plus res://tests/rays_bench.tscn -- FOLDER [1920x1080]
# It writes pictures and misure.json there.
const PLACES := ["archivio","borgo","ponte","monte"]

func _ready():
	var args := OS.get_cmdline_user_args()
	g = preload("res://world.tscn").instantiate()
	g.file = "user://rays_bench.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.file))
	add_child(g)
	g.file = ""
	g.set_physics_process(false)
	for node in g.get_children():
		if node is CanvasLayer and node!=g.hud and node.get_script()==preload("res://overture.gd"):
			node.queue_free()
	g.quality.choice = 1
	g.quality.desk()
	g.quality.begin()
	# The project opens on the whole screen: the size asked for comes after it.
	if args.size()>1:
		var wanted := Vector2i(int(args[1].get_slice("x",0)),int(args[1].get_slice("x",1)))
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		await get_tree().create_timer(.5).timeout
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,true)
		DisplayServer.window_set_size(wanted)
		await get_tree().create_timer(.5).timeout
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var out := {"card":RenderingServer.get_video_adapter_name(),"driver":RenderingServer.get_current_rendering_method(),"window":str(get_window().size),"places":{}}
	# The mountain moves the story on, and with it the sky and the banners:
	# before the first picture, or the two rounds would not be alike.
	await arrange("monte")
	for place in PLACES:
		await arrange(place)
		await run(out,place,"senza")
	var Rays = preload("res://rays.gd")
	var rays = Rays.begin(g)
	if rays:
		for place in PLACES:
			await arrange(place)
			for coarse in [2,1]:
				rays.light.coarse = coarse
				await run(out,place,"raggi mezzi" if coarse==2 else "raggi interi")
			print(place," things ",rays.count)
	else:
		out.rays = "this card does not follow rays"
	FileAccess.open(args[0]+"/misure.json",FileAccess.WRITE).store_string(JSON.stringify(out,"  "))
	print(JSON.stringify(out))
	get_tree().quit()

func run(out: Dictionary,place: String,how: String):
	var view := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(view,true)
	for i in 90:
		await RenderingServer.frame_post_draw
	var spans := []
	var gpu := 0.
	var last := Time.get_ticks_usec()
	var start := last
	while Time.get_ticks_usec()-start<4000000 or spans.size()<20:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		spans.append((now-last)/1000.)
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(view)
		last = now
	get_viewport().get_texture().get_image().save_png("%s/%s %s.png"%[OS.get_cmdline_user_args()[0],place,how])
	var all := 0.
	for s in spans:
		all += s
	spans.sort()
	if not out.places.has(place):
		out.places[place] = {}
	out.places[place][how] = {"fps":snappedf(1000.*spans.size()/all,.1),"worst_ms":snappedf(spans[-1],.1),"slow_1_percent_ms":snappedf(spans[int(spans.size()*.99)],.1),"gpu_ms":snappedf(gpu/spans.size(),.01),
		"video_mb":snappedf(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)/1048576.,1.)}
	print(place," ",how," ",out.places[place][how])
