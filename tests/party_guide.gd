extends SceneTree

const Guide = preload("res://party_guide.gd")

func _initialize():
	run.call_deferred()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://party-guide-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	var p = g.Party.new()
	g.party = p
	g.add_child(p)
	p.world = g
	var v = g.land
	var q = g.quest
	p.players = {3:{"pos":v.CRYPT,"job":1},1:{"pos":v.CRYPT,"job":0}}
	for phase in 3:
		p.phase = phase
		for seat in [1,3]:
			p.slot = seat
			g.hero.position = v.CRYPT
			Guide.describe(p,false)
			assert(g.next_point()==v.CRYPT+v.PAIRS[phase][int(seat==3)])
		p.players[1].pos = v.CRYPT+v.PAIRS[phase][1]
		assert(Guide.plate(p)==v.CRYPT+v.PAIRS[phase][0])
		p.players[1].pos = v.CRYPT
	p.phase = 3
	Guide.describe(p,false)
	assert(q.keys==[KEY_E])
	var c = p.chorus
	p.players[1].pos = c.Village.WELL
	p.players[3].pos = c.site()
	g.hero.position = c.site()
	c.call_well(c.Village.WELL,1)
	Guide.describe(p,false)
	assert(q.keys==[KEY_K] and q.destination==c.site())
	p.slot = 1
	g.hero.position = c.Village.WELL
	Guide.describe(p,false)
	assert(q.keys.is_empty() and q.destination==c.Village.WELL)
	c.advance(9)
	Guide.describe(p,false)
	assert(q.keys==[KEY_E])
	p.slot = 3
	g.hero.position = c.site()
	Guide.describe(p,false)
	assert(q.keys.is_empty() and "Attendi" in q.instruction)
	c.reset()
	g.hero.position = v.PORT
	p.players[3].pos = v.PORT
	p.event.lit = 1
	Guide.describe(p,true)
	assert(q.destination==v.BEACONS[1])
	p.event.lit = 3
	Guide.describe(p,true)
	assert(q.destination==v.BEACONS[2])
	Guide.describe(p,false)
	assert(q.keys==[KEY_E] and q.destination==v.PORT)
	g.party = null
	g.free()
	print("PASS party_guide")
	quit()
