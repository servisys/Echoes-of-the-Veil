extends SceneTree

# Screenshots of the characters of this device on a given glass, as in
# capture_glass.gd: --resolution 1548x648 … -- /tmp/out left right bottom height
const Glass = preload("res://glass.gd")
const Roster = preload("res://roster.gd")
const Heroes = Roster.Heroes

func _initialize():
	run.call_deferred()

func shoot(path: String):
	for i in 4:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(path,.88)

func run():
	var args := OS.get_cmdline_user_args()
	Glass.trial = PackedFloat64Array([float(args[1]),float(args[2]),float(args[3]),float(args[4])])
	Heroes.folder = "user://capture-%s"%Time.get_ticks_usec()
	var g = preload("res://world.tscn").instantiate()
	g.file = Heroes.folder+".cfg"
	root.add_child(g)
	await process_frame
	g.set_physics_process(false)
	var ids: Array = Roster.Calls.Vocations.ALL.keys()
	for seat in Heroes.SEATS-1:
		Heroes.create(seat,Heroes.NAMES[seat],seat%5,0,ids[seat*2])
	Roster.picked = 1
	Roster.open(g)
	await shoot(args[0]+"/personaggi.jpg")
	Roster.farewell(g,1)
	await shoot(args[0]+"/elimina.jpg")
	Roster.select(g,Heroes.SEATS-1)
	await shoot(args[0]+"/posto-libero.jpg")
	for seat in Heroes.SEATS:
		Heroes.erase(seat)
	quit()
