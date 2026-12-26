extends SceneTree

const Party = preload("res://party.gd")
const Valley = preload("res://valley.gd")

func _initialize():
	var server = Party.new()
	server.save_file = "user://sigils-%s.cfg"%Time.get_ticks_usec()
	server.fight = Party.Fight.new(server)
	server.world = {"land":Valley.new()}
	var p = {"job":0,"wins":0,"relic":false,"oath":false,"pos":Valley.MIRA,
		"hp":100,"dash":0.0,"echo":0.0,"strike":0.0,"rush":0.0,"jump":0.0,"roll":0.0,"face":Vector3.FORWARD}
	Party.Sigils.restore(p,server.profile,"1")
	server.players[1] = p
	server.learn(1,"1")
	server.inputs[1] = {"dir":Vector3.ZERO,"ttl":0.0}
	for key in Party.Sigils.KEYS:
		server.apply(1,key)
		assert(p.sigil==0)
	server.profile.set_value("1","sigil",3)
	Party.Sigils.restore(p,server.profile,"1")
	assert(p.sigil==0)
	p.wins = 1
	server.apply(1,KEY_1)
	assert(p.sigil==1)
	server.fight.wounded(1,30.,false)
	var kept: int = p.hp
	p.hp = 100
	p.sigil = 0
	server.fight.wounded(1,30.,false)
	assert(kept>p.hp and p.hp<100)
	p.sigil = 1
	p.hp = 80
	p.pos = Valley.CRYPT
	server.beat = .05
	server.simulate(.1)
	assert(p.hp==61)
	p.relic = true
	server.apply(1,KEY_2)
	assert(p.sigil==1)
	p.pos = Valley.MIRA
	server.apply(1,KEY_2)
	server.apply(1,KEY_K)
	assert(p.sigil==2 and p.echo==3)
	p.pos = Valley.PORT
	server.apply(1,KEY_E)
	p.pos = Valley.BEACONS[0]
	server.apply(1,KEY_E)
	assert(not p.ferry)
	server.event.delivered[2] = -1
	for i in [1,2]:
		p.pos = Valley.PORT
		server.apply(1,KEY_E)
		p.pos = Valley.BEACONS[i]
		server.apply(1,KEY_E)
	assert(p.ferry and server.profile.get_value("2","ferry",false))
	assert(not server.profile.get_value("3","ferry",false))
	p.pos = Valley.MIRA
	server.apply(1,KEY_3)
	server.inputs[1] = {"dir":Vector3.FORWARD,"ttl":1.0}
	server.simulate(.1)
	assert(is_equal_approx(p.pos.distance_to(Valley.MIRA),.621))
	assert(server.profile.get_value("1","sigil")==3)
	server.apply(1,KEY_C)
	server.apply(1,KEY_SPACE)
	var base: Vector3 = p.pos
	server.simulate(.1)
	assert(p.run and p.jump>0 and p.pos.distance_to(base)>.90)
	server.apply(1,KEY_L)
	assert(p.roll>0 and p.rush>0 and p.jump==0)
	server.simulate(.55)
	assert(p.roll==0 and p.rush==0)
	DirAccess.remove_absolute(server.save_file)
	server.world.land.lights.free()
	server.world.land.free()
	server.free()
	print("PASS sigils")
	quit()
