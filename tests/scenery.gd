extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var land := preload("res://valley.gd").new()
	root.add_child(land)
	var scenery = land.scenery
	assert(scenery.total>1000 and scenery.active.is_empty())
	assert(land.primitives[1].rings==0)
	assert(not scenery.meadows.is_empty())
	assert(scenery.far_grass.surface_get_array_len(0)<scenery.near_grass.surface_get_array_len(0)/2)
	var close_seen := false
	var far_seen := false
	assert(land.get_node("AbbeyBell").get_aabb().position.y>3.9)
	assert(not land.peaks.is_empty())
	for peak in land.peaks:
		assert(peak.mesh is ArrayMesh and peak.material_override is ShaderMaterial)
	var blockers = land.blockers.duplicate()
	var camera_bounds = land.buildings.duplicate()
	var lamps = land.lamps.duplicate()
	var instances_at_start := 0
	scenery.follow(land,16.0)
	for sector in scenery.active.values():
		for batch in sector.get_children():
			instances_at_start += batch.multimesh.instance_count
	print("Start instances %d/%d, sectors %d/%d, primitives %d"%[instances_at_start,scenery.total,scenery.active.size(),scenery.groups.size(),land.primitives.size()])
	assert(instances_at_start<scenery.total)
	var gate = weakref(scenery.active[0])
	var seen := {}
	# The sea without water, the island of the Six, then the valley up to the tower.
	for z in range(-1840,-1560)+range(-1290,-1210)+range(-530,193):
		scenery.follow(land,z)
		for batch in scenery.meadows:
			var gap = absf(z-scenery.meadows[batch])
			assert(batch.visible if gap<=27 else not batch.visible)
			var mesh = batch.multimesh.mesh
			if mesh==scenery.near_grass:
				assert(gap<=15 or not batch.visible)
				close_seen = true
			elif mesh==scenery.far_grass:
				assert(gap>=13)
				far_seen = true
		for index in scenery.groups:
			var distance: float = absf(z-(index+0.5)*scenery.WIDTH)-scenery.WIDTH/2.0
			if distance<=scenery.FAR:
				assert(scenery.active.has(index))
				seen[index] = true
			if distance>scenery.EVICT+1:
				assert(not scenery.active.has(index))
	assert(close_seen and far_seen)
	assert(not gate.get_ref() and seen.size()==scenery.groups.size())
	for z in [10,-90,111,37,-35,16]:
		scenery.follow(land,z)
		assert(land.blockers==blockers and land.buildings==camera_bounds and land.lamps==lamps)
		assert(land.walkable(Vector3(7,0,25),Vector3(7,0,26)).z==25)
	assert(scenery.active.has(0))
	var first = scenery.active[0].get_instance_id()
	scenery.follow(land,scenery.PRELOAD+scenery.WIDTH)
	scenery.follow(land,scenery.PRELOAD+scenery.WIDTH+3)
	assert(first==scenery.active[0].get_instance_id())
	land.free()
	print("PASS scenery")
	quit()
