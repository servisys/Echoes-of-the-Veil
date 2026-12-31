extends SceneTree

# The full renderer and the light of the rays: offered only on Windows, asked
# for with a new start, taken back when a start does not come to its end; and
# our shaders told to keep their colours there.
const Full = preload("res://full.gd")
const Native = preload("res://native.gd")

func _initialize():
	run.call_deferred()

func run():
	var kept := FileAccess.get_file_as_bytes(Full.FILE) if FileAccess.file_exists(Full.FILE) else PackedByteArray()
	DirAccess.remove_absolute(Full.FILE)
	var calls := []
	Full.opened_again = func(args): calls.append(args)
	assert(not Full.offered() and not Full.wanted() and not Full.switch())
	Native.trial = "android"
	Full.choose(true)
	assert(not Full.offered() and not Full.switch() and calls.is_empty())
	Native.trial = "windows"
	Full.choose(false)
	assert(Full.offered() and not Full.switch() and calls.is_empty())
	# Asked for: this start gives way to one with the other renderer.
	Full.choose(true)
	assert(Full.switch() and calls==[Full.ASKED])
	# That one never came to its end: back to the simple renderer, and why.
	assert(not Full.switch() and calls.size()==1 and not Full.wanted())
	assert(Full.excuse()!="" and Full.excuse()=="")
	# A start that went well can be repeated.
	Full.choose(true)
	assert(Full.switch())
	Full.trusted()
	assert(Full.switch() and calls.size()==3)
	# Closed by its owner before the end: once is nothing, twice in a row is a
	# picture that perhaps nobody sees. The rays go on, then go back.
	Full.feigned = true
	Full.trusted()
	Full.choose(true)
	assert(Full.switch())
	Full.left()
	assert(Full.switch() and Full.wanted())
	Full.left()
	assert(not Full.switch() and not Full.wanted() and Full.excuse()!="")
	Full.choose(true)
	assert(Full.switch())
	Full.left()
	assert(Full.switch())
	Full.trusted()
	Full.left()
	assert(Full.switch())
	Full.left()
	assert(Full.switch() and Full.wanted())
	Full.trusted()
	Full.feigned = false
	calls.resize(3)
	# The button in the options.
	Full.choose(false)
	if not FileAccess.file_exists(Native.ADULT):
		FileAccess.open(Native.ADULT,FileAccess.WRITE).store_string("1")
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://full-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	await process_frame
	assert(not g.has_node("Rays"))
	g.CharacterSheet.open(g,7)
	assert(g.panel.find_child("Rays",true,false))
	await Full.turn(g,true)
	assert(Full.wanted() and calls.size()==4 and calls[3]==[])
	DirAccess.remove_absolute(g.file)
	g.free()
	# Every shader of ours: nothing marked as a colour, one last step, the same braces.
	var seen := 0
	for file in ResourceLoader.list_directory("res://"):
		if file.ends_with(".gdshader"):
			assert(FileAccess.file_exists("res://"+file),file)
			var code: String = load("res://"+file).code
			var there := Full.turned(code)
			if not code.contains("shader_type spatial") and not code.contains("shader_type sky"):
				assert(there==code)
				continue
			seen += 1
			assert(not there.contains("source_color") and not there.contains("#include"),file)
			assert(there.count("{")==there.count("}"),file)
			assert(there.contains("ALBEDO=to_light") or there.contains("COLOR=to_light") or there.contains("vec3(1.45)"),file)
	assert(seen>40)
	Native.trial = ""
	Full.opened_again = Callable()
	DirAccess.remove_absolute(Full.FILE)
	if kept:
		FileAccess.open(Full.FILE,FileAccess.WRITE).store_buffer(kept)
	print("PASS full: ",seen," shaders")
	quit()
