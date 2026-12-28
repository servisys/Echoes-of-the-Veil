extends SceneTree

# Man above, woman below, in the same clothes, origin and build:
# godot --script res://tests/capture_sexes.gd -- <picture.png> [origin]
const Heroes = preload("res://heroes.gd")
const Visage = preload("res://visage.gd")
const JOBS := ["guerriero","ladro","negromante","barbaro","paladino","mago","ranger"]

func _initialize(): run.call_deferred()

func run():
	var CS = load("res://character_sheet.gd")
	var a := OS.get_cmdline_user_args()
	var grid := GridContainer.new()
	grid.columns = JOBS.size()
	root.add_child(grid)
	for sex in 2:
		for job in JOBS:
			var p := Heroes.Portrait.new()
			p.path.origin = int(a[1]) if a.size()>1 else 0
			p.path.choose(job)
			var list = Visage.plain()
			list[0] = sex
			p.path.visage = list
			CS.portrait(p,grid,Vector2(270,460),false,true)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(274*JOBS.size(),928)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(a[0])
	quit()
