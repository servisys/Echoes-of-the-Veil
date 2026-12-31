extends SceneTree

# Aerial pictures of every place, from which art/atlas.py paints the map.
# xvfb-run godot --rendering-driver opengl3 --resolution 2760x1425 --script res://tests/capture_atlas.gd -- /tmp/out
# Twelve dots a metre. The mainland is cut in four strips of 118.75 m; being
# wider, it is taken apart, six dots a metre: --resolution 4128x713 and the
# names terra0 terra1 terra2 terra3 after the folder. The mountain, six dots a
# metre too: --resolution 1680x1020 and the name monte. The eastern shore, five dots a metre:
# --resolution 2200x1800 and the names alba nevi palude largo arcipelago.
const VIEWS := {
	"terra0":Vector3(0,0,-225.625),"terra1":Vector3(0,0,-106.875),"terra2":Vector3(0,0,11.875),"terra3":Vector3(0,0,130.625),
	"isola":Vector3(0,0,-1250),"riva":Vector3(0,0,-1700),"secca":Vector3(0,0,-2000),"stiva":Vector3(0,0,-2300),"monte":Vector3(-470,0,37),"alba":Vector3(0,0,-2700),"nevi":Vector3(0,0,-3300),"palude":Vector3(0,0,-3900),"largo":Vector3(0,0,-5700),"arcipelago":Vector3(0,0,-6300),"cielo":Vector3(0,0,-500),
}
var g

func _initialize():
	run.call_deferred()

func run():
	var args := OS.get_cmdline_user_args()
	g = preload("res://world.tscn").instantiate()
	g.file = "user://capture-%s.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	g.land.road.rehearse(g,"mare")
	g.refresh()
	g.set_physics_process(false)
	g.set_process(false)
	g.hud.hide()
	for view in VIEWS:
		if args.size()>1 and view not in args.slice(1):
			continue
		await shoot(view,args[0])
	DirAccess.remove_absolute(g.file)
	quit()

func shoot(view: String,out: String):
	var land = g.land
	var middle: Vector3 = VIEWS[view]
	var far = {"alba":land.alba,"nevi":land.nevi,"palude":land.palude,"largo":land.largo,"arcipelago":land.arcipelago}.get(view)
	var wide := 688. if view.begins_with("terra") else (280. if view=="monte" else (440. if far else 230.))
	if far:
		far.prepare()
	# With the ground that comes up when the story of that place is over.
	var late = g.vite.called({"isola":"isola","riva":"mare","secca":"secca","cielo":"cielo","terra0":"citta"}.get(view,"-"))
	if late:
		late.rehearse(g)
		g.sea.ending = g.sea.ship.KEEP
		g.sea.refresh(g)
		late.prepare(g)
	g.hero.position = middle
	g.refresh()
	# What lies far away is asleep until the hero is there.
	for owner_ in [land.isle,land.sea]+([far] if far else []):
		owner_.inside = owner_==far or owner_.inside
		owner_.show(g)
	for stand in [[land.isle.scene,"isola"],[land.sea.scene,"riva"],[land.sea.town.scene,"secca"],[land.sea.ship.scene,"stiva"]]:
		stand[0].stage.visible = stand[1]==view
	if late:
		late.tools.stage.show()
	# The terraces without the clouds: art/atlas.py paints others.
	land.road.tower.stage.visible = view=="cielo"
	land.road.tower.closed.visible = false
	land.road.town.crags.visible = false
	for part in land.road.tower.stage.get_children():
		if part is MeshInstance3D:
			part.visible = false
	# The whole region at once: every sector loaded, nothing hidden by distance.
	for index in land.scenery.groups:
		if absf((index+.5)*16.-middle.z)<wide and not land.scenery.active.has(index):
			land.scenery.load_sector(land,index)
	for index in land.scenery.active:
		land.scenery.active[index].visible = true
	# The carpet of grass that follows the eye would be a square on the map.
	for carpet in land.open.grass:
		carpet.hide()
	if far:
		if view=="alba":
			for part in far.scene.beams:
				part.hide()
		for part in far.scene.grass:
			part.hide()
	for sheet in [land.open.monte.clouds,land.open.monte.ranges,land.open.monte.flakes]:
		sheet.hide()
	for batch in land.scenery.meadows:
		batch.visible = true
	for node: GeometryInstance3D in land.find_children("*","GeometryInstance3D",true,false):
		node.visibility_range_end = 0.
		node.visibility_range_begin = 0.
		if node is Label3D or node is SpriteBase3D:
			node.hide()
	# People, enemies and mist do not belong on a map.
	for actor in land.find_children("*","Node3D",true,false):
		if actor.has_method("pose"):
			actor.hide()
	for node: MeshInstance3D in land.find_children("*","MeshInstance3D",true,false):
		if node.mesh is QuadMesh:
			node.hide()
	for node: MultiMeshInstance3D in land.find_children("*","MultiMeshInstance3D",true,false):
		if node.multimesh.mesh is QuadMesh:
			node.hide()
	land.atmosphere.background_mode = Environment.BG_CLEAR_COLOR
	root.transparent_bg = true
	RenderingServer.set_default_clear_color(Color(0,0,0,0))
	land.atmosphere.ambient_light_color = Color.WHITE
	land.moon.light_color = Color("fff0dc")
	land.atmosphere.fog_enabled = false
	land.atmosphere.ambient_light_energy = .5 if view in ["riva","secca","nevi"] else (3. if view=="isola" else 1.2)
	if view=="arcipelago":
		# From so high the haze would cover the water.
		far.scene.water.set_shader_parameter("low",Color("2c6a70"))
	var pale := view in ["riva","secca","nevi"]
	land.moon.light_energy = .55 if pale else 1.7
	land.moon.rotation_degrees = Vector3(-24 if view=="nevi" else -42,142,0)
	land.moon.directional_shadow_max_distance = 420.
	var eye := Camera3D.new()
	g.add_child(eye)
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.keep_aspect = Camera3D.KEEP_WIDTH
	eye.size = wide
	eye.near = 1.
	eye.far = 170. if far else 220.
	eye.position = middle+Vector3.UP*160.
	eye.rotation = Vector3(-PI*.5,0,0)
	eye.make_current()
	for i in 5:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png"%[out,view])
	eye.free()
