extends SceneTree

# Lays the icons of iPhone and iPad on a full ground, without an alpha channel:
# godot --headless --script ios-icons.gd -- FOLDER, see ios.sh.
func _initialize():
	var folder: String = OS.get_cmdline_user_args()[0]
	var done := 0
	for file in DirAccess.get_files_at(folder):
		if file.get_extension()!="png":
			continue
		var picture := Image.load_from_file(folder+"/"+file)
		picture.convert(Image.FORMAT_RGBA8)
		var ground := Image.create_empty(picture.get_width(),picture.get_height(),false,Image.FORMAT_RGBA8)
		ground.fill(Color("101522"))
		ground.blend_rect(picture,Rect2i(Vector2i.ZERO,picture.get_size()),Vector2i.ZERO)
		ground.convert(Image.FORMAT_RGB8)
		if ground.save_png(folder+"/"+file)!=OK:
			quit(1)
			return
		done += 1
	print("PASS icons %d"%done)
	quit(0 if done else 1)
