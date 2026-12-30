extends SceneTree

# godot --headless --path . -s art/visage_pack.gd -- visage.json
# Turns the output of visage.py into assets/characters/visage.res.
func bytes(text: String) -> PackedByteArray:
	return Marshalls.base64_to_raw(text)

func points(text: String) -> PackedVector3Array:
	var f := bytes(text).to_float32_array()
	var list := PackedVector3Array()
	list.resize(f.size()/3)
	for i in list.size():
		list[i] = Vector3(f[i*3],f[i*3+1],f[i*3+2])
	return list

func _initialize():
	for file in OS.get_cmdline_user_args():
		pack(JSON.parse_string(FileAccess.get_file_as_string(file)))
	quit()

func pack(page: Dictionary):
	# Only the heads of some origins, or only the hair: they join what is there.
	var some: bool = page.get("some",false) or page.styles.is_empty() or page.heads.is_empty()
	var store: Resource = ResourceLoader.load("res://assets/characters/visage.res","",ResourceLoader.CACHE_MODE_IGNORE) if some else Resource.new()
	for group in ["heads","styles"]:
		var shelf: Dictionary = store.get_meta(group) if some else {}
		for id in page[group]:
			var row: Dictionary = page[group][id]
			var arrays := []
			arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX] = points(row.v)
			arrays[Mesh.ARRAY_NORMAL] = points(row.n)
			var f := bytes(row.uv).to_float32_array()
			var uv := PackedVector2Array()
			for i in f.size()/2:
				uv.append(Vector2(f[i*2],f[i*2+1]))
			arrays[Mesh.ARRAY_TEX_UV] = uv
			arrays[Mesh.ARRAY_INDEX] = bytes(row.i).to_int32_array()
			if row.has("c"):
				var b := bytes(row.c)
				var colours := PackedColorArray()
				for i in b.size()/4:
					colours.append(Color(b[i*4]/127.,b[i*4+1]/127.,b[i*4+2]/127.,b[i*4+3]/127.))
				arrays[Mesh.ARRAY_COLOR] = colours
			var shapes := {}
			for shape in row.shapes:
				var d := bytes(row.shapes[shape][1])
				var moves := PackedVector3Array()
				for i in d.size()/6:
					moves.append(Vector3(d.decode_s16(i*6),d.decode_s16(i*6+2),d.decode_s16(i*6+4))*.00001)
				shapes[shape] = [bytes(row.shapes[shape][0]).to_int32_array(),moves]
			shelf[id] = {"arrays":arrays,"shapes":shapes}
			# A neck bends: four bones for each point.
			if row.has("joints"):
				shelf[id].joints = PackedStringArray(row.joints)
				arrays[Mesh.ARRAY_BONES] = bytes(row.b).to_int32_array()
				arrays[Mesh.ARRAY_WEIGHTS] = bytes(row.w).to_float32_array()
			# Where each point of a sculpted head is on a human one.
			if row.has("twin"):
				shelf[id].twin = points(row.twin)
		if group=="styles":
			# Hair made of ribbons, before the locks were modelled.
			for old in shelf.keys():
				if old.is_valid_int() or old.begins_with("beard"):
					shelf.erase(old)
		store.set_meta(group,shelf)
	assert(ResourceSaver.save(store,"res://assets/characters/visage.res",ResourceSaver.FLAG_COMPRESS)==OK)
	print("packed ",FileAccess.open("res://assets/characters/visage.res",FileAccess.READ).get_length())
