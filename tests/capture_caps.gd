extends SceneTree

# The pictures of the headgear of the classes, for the last rows of
# assets/characters/finds_icons.webp:
# godot --script res://tests/capture_caps.gd -- <new sheet.png>
const Garb = preload("res://garb.gd")
const Calling = preload("res://calling.gd")
const Loot = preload("res://loot.gd")
const SIDE := 512

func _initialize(): run.call_deferred()

func run():
	var old: Image = load("res://assets/characters/finds_icons.webp").get_image()
	old.decompress()
	old.clear_mipmaps()
	old.convert(Image.FORMAT_RGBA8)
	var sheet := Image.create_empty(640,ceili(Loot.FINDS.size()/5.)*128,false,Image.FORMAT_RGBA8)
	sheet.blit_rect(old,Rect2i(0,0,640,1024),Vector2i.ZERO)
	var view := SubViewport.new()
	view.size = Vector2i(SIDE,SIDE)
	view.transparent_bg = true
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var eye := Camera3D.new()
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	view.add_child(eye)
	for spot in [[Vector3(-35,-40,0),1.5],[Vector3(-20,130,0),.9],[Vector3(-10,20,0),.5]]:
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = spot[0]
		sun.light_energy = spot[1]
		view.add_child(sun)
	for id in Garb.CAPS:
		var piece: String = Garb.CAPS[id]
		var job: int = Loot.CAPS.find_key(id)
		var seat := Node3D.new()
		view.add_child(seat)
		if piece.begins_with("Hd"):
			var mesh := MeshInstance3D.new()
			mesh.mesh = Garb.thing(piece,job)
			seat.add_child(mesh)
		else:
			Calling.put(seat,piece,Color(Calling.LIGHT[job]))
		var box: AABB = seat.get_child(0).get_aabb()
		eye.size = box.size.length()*.92
		var from := Vector3(.45,.28,1.).normalized()
		eye.look_at_from_position(box.get_center()+from*3.,box.get_center())
		for i in 4:
			await RenderingServer.frame_post_draw
		var picture := view.get_texture().get_image()
		picture.convert(Image.FORMAT_RGBA8)
		var used := picture.get_used_rect()
		var side := maxi(used.size.x,used.size.y)
		var square := Image.create_empty(side,side,false,Image.FORMAT_RGBA8)
		square.blit_rect(picture,used,(Vector2i(side,side)-used.size)/2)
		square.resize(104,104,Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(square,Rect2i(0,0,104,104),Vector2i(id%5*128+12,id/5*128+12))
		seat.free()
	sheet.save_png(OS.get_cmdline_user_args()[0])
	quit()
