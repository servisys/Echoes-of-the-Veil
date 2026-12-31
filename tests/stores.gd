extends SceneTree

# What the page brings later (stores.json, stores.gd): every file is there, no
# preload() holds it in the main pack, the installed game never waits, and a
# horse stands in for an animal that is still on its way.
const Stores = preload("res://stores.gd")

func _initialize():
	run.call_deferred()

func run():
	assert(Stores.lists.size()>=10)
	var used := {}
	for name in Stores.lists:
		assert(Stores.ready(name))
		for file in Stores.lists[name]:
			assert(ResourceLoader.exists("res://"+file),file)
			assert(not used.has(file),file)
			used[file] = true
	for folder in ["res://","res://classes/","res://trades/"]:
		for script in DirAccess.get_files_at(folder):
			if script.get_extension() in ["gd","tscn","tres"]:
				var text := FileAccess.get_file_as_string(folder+script)
				for file in used:
					assert(not text.contains("preload(\"res://"+file) and not (script.get_extension()!="gd" and text.contains(file)),script+": "+file)
	var called := [0]
	Stores.want("bear",func(): called[0] += 1)
	assert(called[0]==1 and Stores.waiting.is_empty())
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://stores-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var r = g.ride
	g.land.road.rehearse(g,"mare")
	g.path.grow_to(25)
	r.owned = 1<<32
	r.mine = 32
	assert(r.Steed.KINDS[8].file=="bear")
	var kept: Array = Stores.lists.bear
	Stores.lists.bear = ["assets/characters/not_here.glb"]
	r.fetch(g)
	assert(r.steed.spec.file=="horse" and r.mine==32)
	Stores.lists.bear = kept
	r.fetch(g)
	assert(r.steed.spec.file=="bear")
	print("PASS stores")
	quit()
