extends SceneTree

# Godot gives the pieces of every imported model random numbers, new at each
# build: two builds of the same model differ, and an installed game would take
# it again at each update (docs/ARCHITECTURE.md, "Updates in pieces"). Here they
# become 1, 2, 3… The game never looks at them.
# usage: godot --headless --path <project copy> --script <this file>

func _initialize():
	var done := 0
	var place := "res://.godot/imported/"
	for file in DirAccess.get_files_at(place):
		if file.ends_with(".scn"):
			var raw := FileAccess.get_file_as_bytes(place+file)
			var calm := steady(raw)
			assert(not calm.is_empty(),file)
			var f := FileAccess.open(place+file,FileAccess.WRITE)
			f.store_buffer(calm)
			f.close()
			assert(load(place+file) is PackedScene,file)
			done += 1
	print("PASS steady %d"%done)
	quit(0 if done else 1)

static func steady(raw: PackedByteArray) -> PackedByteArray:
	if raw.slice(0,4).get_string_from_ascii()=="RSRC":
		return counted(raw)
	# RSCC: kind of compression, size of a block, whole size, size of each block.
	assert(raw.slice(0,4).get_string_from_ascii()=="RSCC" and raw.decode_u32(4)==FileAccess.COMPRESSION_ZSTD)
	var block := raw.decode_u32(8)
	var whole := raw.decode_u32(12)
	var blocks := whole/block+1
	var plain := PackedByteArray()
	var at := 16+blocks*4
	for i in blocks:
		var long := raw.decode_u32(16+i*4)
		plain.append_array(raw.slice(at,at+long).decompress(block if i<blocks-1 else whole%block,FileAccess.COMPRESSION_ZSTD))
		at += long
	assert(plain.size()==whole)
	plain = counted(plain)
	var head := raw.slice(0,16+blocks*4)
	var body := PackedByteArray()
	for i in blocks:
		var part := plain.slice(i*block,mini((i+1)*block,whole)).compress(FileAccess.COMPRESSION_ZSTD)
		head.encode_u32(16+i*4,part.size())
		body.append_array(part)
	head.append_array(body)
	head.append_array("RSCC".to_ascii_buffer())
	return head

static func counted(plain: PackedByteArray) -> PackedByteArray:
	var mark := "node_ids".to_ascii_buffer()
	var from := 0
	while true:
		from = plain.find(mark[0],from)
		if from<0:
			return plain
		# The name, its closing zero, 32 for a list of numbers, how many.
		if plain.slice(from,from+8)==mark and plain[from+8]==0 and plain.decode_u32(from+9)==32:
			for i in plain.decode_u32(from+13):
				plain.encode_s32(from+17+i*4,i+1)
		from += 1
	return plain
