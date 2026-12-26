extends SceneTree

const Party = preload("res://party.gd")
const Valley = preload("res://valley.gd")

func _initialize():
	var server = Party.new()
	server.session = Party.PrivateSession.new()
	server.fight = Party.Fight.new(server)
	server.session.profiles = {1:82,2:33,3:9,4:7}
	server.save_file = "user://identity-%d.cfg"%Time.get_ticks_usec()
	server.guilds.charters = {0:{"members":[82,33],"glory":0}}
	var p = {"job":2,"oath":true,"wins":5,"relic":true,"ferry":false,"sigil":1,"pos":Valley.PORT}
	server.players[1] = p
	server.learn(1,"82")
	server.persist(1)
	server.profile_award({1:0,2:0},1)
	assert(server.guilds.charters[0].glory==1)
	assert(server.public_charters()[0].members==[1,2])
	server.apply(1,KEY_E)
	p.pos = Valley.BEACONS[0]
	server.apply(1,KEY_E)
	assert(server.event.delivered=={82:0})
	server.session.profiles[1] = 94
	var next = {"job":3,"wins":0,"oath":false,"relic":false,"ferry":false,"sigil":0,"pos":Valley.PORT}
	server.players[1] = next
	server.learn(1,"94")
	assert(server.public_charters()[0].members==[0,2])
	server.profile_award({1:0,2:0},1)
	assert(server.guilds.charters[0].glory==1)
	server.event.delivered[33] = 0
	for i in [1,2]:
		next.pos = Valley.PORT
		server.apply(1,KEY_E)
		next.pos = Valley.BEACONS[i]
		server.apply(1,KEY_E)
	var saved := ConfigFile.new()
	assert(saved.load(server.save_file)==OK)
	assert(saved.get_value("82","wins")==5 and saved.get_value("82","sigil")==1)
	assert(saved.get_value("94","wins")==0 and saved.get_value("94","job")==3)
	assert(saved.get_value("82","ferry") and saved.get_value("33","ferry"))
	assert(saved.get_value("social","charters")[0].glory==3)
	assert(not saved.has_section("1"))
	server.session.profiles[3] = 82
	assert(server.public_charters()[0].members==[3,2])
	DirAccess.remove_absolute(server.save_file)
	server.free()
	print("PASS profiles")
	quit()
