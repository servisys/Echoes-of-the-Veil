extends RefCounted

const Bag = preload("res://satchel.gd")
const Gear = preload("res://relics.gd")
const Field = preload("res://loot.gd")
const Wardrobe = preload("res://wardrobe.gd")
const Folio = preload("res://folio.gd")
const Pages = preload("res://pages.gd")
const Calls = preload("res://calling_pages.gd")

static func text(value: String,size:=20,color:="d2c9b8") -> Label:
	var l := Label.new()
	l.text = value
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size",roundi(size*Folio.Emblem.big))
	l.add_theme_color_override("font_color",Color(color))
	return l

# 0 hero and bag, 2 merchants, 3 talents, 5 pact, 6 journal, 7 options,
# 8 bonds, 10 class and paths, 11 disciplines and evolutions. 1 and 4 are older addresses of the bag.
static func open(g,tab:=0,merchant:=-1):
	if g.party:
		return
	if tab==9:
		g.atlas.open(g)
		return
	if tab in [1,4]:
		tab = 0
	if not g.panel:
		Wardrobe.chosen = -1
		Wardrobe.place = -1
		Wardrobe.aim = -1
	g.satchel.settle(g)
	g.satchel.apply(g)
	var main: VBoxContainer = Folio.shell(g,tab)
	match tab:
		0: Wardrobe.build(g,main)
		2:
			if merchant in [0,1] and g.satchel.nearby(g)==merchant:
				Pages.shop(g,main,merchant)
			else:
				Pages.market(g,main)
		3: Pages.talents(g,main)
		5: Pages.pact(g,main)
		6: Pages.journal(g,main)
		10: Calls.vocation(g,main)
		11: Calls.veil(g,main)
		7: Pages.options(g,main)
		8: Pages.bonds(g,main)

static func invest(g,branch: int,tier: int):
	if g.descent.level or not g.satchel.safe(g):
		return
	var old: Array = g.path.branches.duplicate()
	var drills: Array = g.path.ranks.duplicate()
	if branch==-1:
		g.path.branches = [0,0,0]
		g.path.ranks = [0,0,0]
	elif not g.path.learn(branch,tier):
		return
	if not g.save():
		g.path.branches = old
		g.path.ranks = drills
	open(g,3)

static func portrait(g,parent,frame: Vector2,bare:=false,tall:=false):
	var container := TextureRect.new()
	container.name = "Portrait"
	container.custom_minimum_size = frame
	container.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	if tall:
		container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var viewport := SubViewport.new()
	viewport.size = Vector2i(frame)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	# The interface is laid out on 648 lines and enlarged to the screen; a 3D
	# picture has to be drawn with the lines the screen really has, or every
	# pixel becomes a small square. Phones stop earlier, to spare memory.
	var pocket := OS.has_feature("web_ios") or OS.has_feature("web_android") or OS.has_feature("mobile")
	viewport.msaa_3d = Viewport.MSAA_2X if pocket else Viewport.MSAA_4X
	var focused := func():
		if container.is_inside_tree() and container.size.x>=1. and container.size.y>=1.:
			var grain := clampf(container.get_viewport_transform().get_scale().y,1.,1.6 if pocket else 4.)
			viewport.size = Vector2i((container.size*grain).ceil())
	container.resized.connect(focused)
	container.tree_entered.connect(func(): container.get_tree().root.size_changed.connect(focused))
	container.tree_exiting.connect(func(): container.get_tree().root.size_changed.disconnect(focused))
	container.texture = viewport.get_texture()
	container.material = preload("res://plate.gd").veneer()
	# A pool of warm light in a dark niche, behind the figure.
	var niche := TextureRect.new()
	var fade := Gradient.new()
	fade.set_color(0,Color("4a3a33"))
	fade.set_color(1,Color("0d0a0d"))
	var halo := GradientTexture2D.new()
	halo.gradient = fade
	halo.fill = GradientTexture2D.FILL_RADIAL
	halo.fill_from = Vector2(.5,.42)
	halo.fill_to = Vector2(1.02,.95)
	niche.texture = halo
	niche.show_behind_parent = true
	niche.material = CanvasItemMaterial.new()
	niche.mouse_filter = Control.MOUSE_FILTER_IGNORE
	niche.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	container.add_child(niche)
	container.add_child(viewport)
	parent.add_child(container)
	var scene := Node3D.new()
	viewport.add_child(scene)
	var actor = preload("res://wanderer.gd").new().build(scene,Vector3.ZERO,"79232a","879ba0")
	actor.look = preload("res://champion.gd").attach(actor,"hero")
	actor.look.bare = bare
	actor.look.outfit(g)
	preload("res://wanderer.gd").dress_class(actor,g.path.job)
	var fabric = actor.get_node("Cloak").material_override
	fabric.set_shader_parameter("mantle",g.path.worn[1])
	fabric.set_shader_parameter("seal",g.path.worn[0])
	actor.rotation.y = .3
	actor.name = "Preview"
	actor.set_process(true)
	container.mouse_default_cursor_shape = Control.CURSOR_DRAG
	container.gui_input.connect(func(event):
		# Primary touch also generates mouse motion. Apply the gesture once.
		if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			actor.rotation.y -= event.relative.x*TAU/container.size.x
			container.accept_event())
	preload("res://kit_visual.gd").dress(actor,g.satchel.weapon,g.satchel.boots,g.satchel.charm)
	var environment := WorldEnvironment.new()
	var settings := Environment.new()
	settings.background_mode = Environment.BG_CLEAR_COLOR
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color("a5afba")
	settings.ambient_light_energy = .65
	environment.environment = settings
	scene.add_child(environment)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35,-35,0)
	light.light_color = Color("e8d5b4")
	light.light_energy = 1.6
	scene.add_child(light)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-1.35,2.45,-1.65)
	fill.omni_range = 7.
	fill.light_energy = 3.2
	fill.light_color = Color("bcc9d0")
	scene.add_child(fill)
	var camera := Camera3D.new()
	scene.add_child(camera)
	# Include the rotating brim, antlers and halo, leaving space for idle sway.
	var armour := actor.get_node("Armour") as MeshInstance3D
	var height := maxf(2.26,armour.get_aabb().end.y*armour.scale.y)
	var focus := Vector3.UP*height*.5
	camera.position = focus+Vector3(0,.18,-height*1.78)
	camera.look_at(focus)
	camera.fov = 35
	if tall:
		# The figure from foot to crown fills the height of the glass.
		var top := maxf(1.95,armour.get_aabb().end.y*armour.scale.y)+.08
		focus = Vector3.UP*(top*.5-.03)
		camera.position = focus+Vector3(0,.1,-top*1.7)
		camera.look_at(focus)

# The camera of a portrait on the face, or back on the whole figure.
static func approach(container: Control,near:=true):
	var actor: Node3D = container.find_child("Preview",true,false)
	var camera: Camera3D = actor.get_viewport().get_camera_3d() if actor.is_inside_tree() else null
	if not camera:
		return
	if not camera.has_meta("far"):
		camera.set_meta("far",[camera.transform,camera.fov])
	if not near:
		camera.transform = camera.get_meta("far")[0]
		camera.fov = camera.get_meta("far")[1]
		return
	var bones: Skeleton3D = actor.look.skeleton
	var head: Vector3 = (bones.global_transform*bones.get_bone_global_pose(bones.find_bone("Head"))).origin
	var size: float = actor.look.stature
	camera.position = head+Vector3(0.,.10*size,-1.6*size)
	camera.look_at(head+Vector3(0.,.062*size,0.))
	camera.fov = 14.5

static func equipped(g) -> Array:
	return Wardrobe.equipped(g)

static func accepts(g,item,slot: int) -> bool:
	return Wardrobe.accepts(g,item,slot)

const QUALITY := [0,1,1,1,2,2,2,2,2,3,4,0]
const QUALITY_COLOR := Field.COLORS

static func rank(id: int) -> int:
	if id>=100:
		return Field.FINDS[id-100][2]
	return Bag.RINGS[id-12][3] if id>=12 else QUALITY[id]
