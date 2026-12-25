extends SceneTree

# Blades reach the body, wounds stay on it, every ending takes off what it
# says, and nothing piles up.
const Husk = preload("res://husk.gd")

func _initialize():
	run.call_deferred()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://gore-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.land.road.rehearse(g)
	g.close()
	g.loot.worn[0] = 2
	var key := 1500
	var ends := {"Head":"Head","Arm":"upperarm_r","Arml":"upperarm_l","Leg":"calf_r","Belly":"","Half":"spine_01","Echo":"Head"}
	for end_ in ends:
		for z in g.foes.keys():
			g.foes[z].actor.free()
		g.foes.clear()
		g.remaining.clear()
		key += 1
		g.hero.position = Vector3(0,0,-60)
		var foe = g.land.road.add(g,key,Husk.HUSK,Vector3(0,0,-62.7))
		foe.wait = 99.
		g.remaining[key] = 200
		g.refresh()
		g.view()
		await process_frame
		var look = foe.actor.look
		g.gore.order = [end_ if end_!="Echo" else "Head"]
		g.strike = 0.
		g.echo = 0.
		if end_=="Head":
			# A first blow that does not kill: step in, cut, reel.
			g.attack(false)
			for i in 12:
				g.reach_left = maxf(0.,g.reach_left)
				g._physics_process(1./60.)
			assert(g.hero.position.z< -60.5)
			assert(look.get_meta("cuts").size()==1 and look.get_meta("blood").get_shader_parameter("at")[0].w>0.)
			assert(g.hero.look.bloody>0. and look.lost.is_empty() and look.sway.length()>0.)
			g.strike = 0.
			foe.wait = 99.
		g.remaining[key] = 5
		var before: int = g.gore.bodies.size()
		# Echo bodies burst or are torn apart, one after the other.
		if end_=="Echo":
			g.gore.turn = 0
		g.attack(end_=="Echo")
		if end_!="Echo":
			assert(g.hero.look.ending==end_)
			assert(g.hero.look.move=={"Head":"Reap","Belly":"Thrust"}.get(end_,""))
		for i in 40:
			g._physics_process(1./60.)
		assert(not g.foes.has(key) and look.get_parent()==g.land)
		assert(g.gore.bodies.size()==mini(before+1,g.gore.BODIES))
		if ends[end_]:
			assert(look.lost.has(ends[end_]))
			assert(look.skeleton.get_bone_pose_scale(look.skeleton.find_bone(ends[end_])).x<.01)
		else:
			assert(look.has_meta("belly"))
		if end_=="Echo":
			assert(look.lost.size()==3)
			assert(g.gore.loose.size()>=10)
	# Parts come to rest on the ground, and old remains leave.
	for i in 240:
		g.gore.tick(g,1./60.)
	for part in g.gore.loose:
		assert(part.still and part.node.position.y> -.05)
	for i in 8:
		var foe = g.land.road.add(g,1600+i,Husk.HUSK,g.hero.position+Vector3(2,0,0))
		g.gore.hit(g,foe.actor,Vector3.RIGHT,true,true,true)
		g.impact.defeat(foe.actor)
		g.foes.erase(1600+i)
		g.gore.tick(g,1./60.)
	assert(g.gore.bodies.size()<=g.gore.BODIES and g.gore.loose.size()<=g.gore.PIECES+8)
	# The hero is soiled, prints follow the pools, and all of it goes away.
	assert(g.hero.look.gory>.03 and g.hero.look.soiled)
	g.gore.soles = 1.
	g.gore.pools.clear()
	var print_: int = g.gore.next
	for i in 20:
		g.hero.position.x += .1
		g.gore.walk(g,1./60.)
	assert(g.gore.next!=print_ and g.gore.soles<1.)
	g.gore.clear()
	g.hero.look.soil(-1.)
	assert(not g.hero.look.soiled and Engine.time_scale==1.)
	# Ghosts and the bell do not bleed.
	var ghost = g.land.road.add(g,2001,Husk.SHADE,g.hero.position+Vector3(3,0,0))
	var bell = g.land.road.add(g,1700,Husk.VOICE,g.hero.position+Vector3(4,0,0))
	assert(not g.gore.bleeds(ghost.actor) and not g.gore.bleeds(bell.actor))
	g.heft.contact(g,ghost.actor,true,false,Color.WHITE,false)
	assert(not ghost.actor.look.has_meta("cuts"))
	g.heft.wound(g,g.hero.position+Vector3.BACK)
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(1.6).timeout
	print("PASS gore")
	quit()
