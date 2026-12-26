extends SceneTree

# The classes in a group, on the host alone and without a network: each class
# and path against the Sentinel, what a member may not ask, the vow, care
# between members and what is kept. tests/party.sh plays the same over sockets.
const Party = preload("res://party.gd")
const Vocations = preload("res://vocations.gd")
const Bot = preload("res://tests/party_bot.gd")
const Evolutions = preload("res://evolutions.gd")

func _initialize():
	run.call_deferred()

func run():
	var g = preload("res://world.tscn").instantiate()
	g.file = "user://party-classes-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	var p = Party.new()
	g.add_child(p)
	p.world = g
	p.server = true
	p.fight = Party.Fight.new(p)
	p.save_file = "user://party-classes-%d-group.cfg"%Time.get_ticks_usec()
	Bot.member(p,1)
	Bot.member(p,2)
	p.apply(1,KEY_J)
	assert(p.boss==Party.LIFE and p.arenas.is_empty())
	# Asked for from afar, without the level or with a name that is not there.
	assert(not p.become(1,"spec","bastione") and not p.become(1,"vocation","drago") and not p.become(1,"wins","9"))
	p.players[1].pos = p.Valley.START+Vector3(0,0,9)
	assert(not p.become(1,"vocation","mago"))
	p.players[1].pos = p.Valley.MIRA
	assert(p.become(1,"vocation","chierico") and p.players[1].job==4 and not p.become(1,"spec",Vocations.page("chierico").specs.keys()[0]))
	assert(p.become(2,"vocation","guerriero"))
	assert(not p.become(1,"rise","lama") and p.players[1].rise=="" and p.players[1].vow=="")
	# ---------------------------------------- every path wounds the Sentinel
	var slow := {}
	var quiet := []
	for id in Vocations.ALL:
		for spec in Vocations.page(id).specs:
			p.players[1].wins = 6
			p.players[1].pos = p.Valley.MIRA
			if p.players[1].vocation!=id:
				assert(p.become(1,"vocation",id))
			assert(p.become(1,"spec",spec),"%s %s"%[id,spec])
			p.players[1].oath = false
			var used := {}
			var falls: int = p.fight.serial
			var time := Bot.fight(p,[1],150.,used)
			assert(p.boss<=0,"%s %s %d left"%[id,spec,p.boss])
			# And each of its arts leaves the hand when asked.
			Bot.ready(p,[1])
			p.boss = 90000
			var left := [KEY_5,KEY_6,KEY_8].filter(func(key): return p.Arena.KEYS.find(key) not in used)
			for i in 30*20:
				if left.is_empty():
					break
				Bot.play(p,1,{},true,left)
				p.players[1].hp = clampi(p.players[1].hp,40,70)
				p.simulate(Bot.DT)
			if left:
				quiet.append([id,spec,left.map(func(k): return k-KEY_0)])
			assert(var_to_bytes(p.players[1].art).size()<6000,"%s %d"%[id,var_to_bytes(p.players[1].art).size()])
			print("  %-12s %-14s %5.1f s"%[id,spec,time])
			slow[time] = "%s/%s"%[id,spec]
	assert(quiet.is_empty(),"held back %s"%[quiet])
	var order := slow.keys()
	order.sort()
	assert(order[0]>20. and order[-1]<100.)
	print("quickest %s %.0f s  slowest %s %.0f s"%[slow[order[0]],order[0],slow[order[-1]],order[-1]])
	# --------------------------------------------- a healer mends the other
	p.players[1].pos = p.Valley.MIRA
	p.become(1,"vocation","chierico")
	p.players[1].wins = 6
	p.become(1,"spec",Vocations.page("chierico").specs.keys()[0])
	p.players[2].pos = p.Valley.MIRA+Vector3(1,0,0)
	p.players[2].hp = 30
	p.players[1].hp = 100
	for i in 300:
		p.players[1].pos = p.Valley.MIRA
		if i%30==0:
			p.apply(1,[KEY_5,KEY_6,KEY_8][i/30%3])
		p.simulate(1./30)
	assert(p.players[2].hp>30,str(p.players[2].hp))
	# --------------------- the Sentinel cannot be held for ever
	Bot.ready(p,[1])
	p.boss = 900000
	var free := 0
	for i in 30*30:
		p.players[1].hp = 100
		p.players[1].pos = p.fight.foe.at+Vector3(0,0,2)
		p.arenas[1].halt(1,3.)
		p.simulate(1./30)
		free += int(p.fight.foe.root<=0.)
	assert(free>30*12,str(free))
	# -------------------------------------------------------------- the vow
	var me = p.players[1]
	me.pos = p.Valley.MIRA
	me.wins = 4
	me.oath = true
	me.relic = true
	for need in Evolutions.page("teurgo").needs:
		if need[0]=="deed":
			p.deeds[1][need[1]] = 0.
	assert(not p.become(1,"rise","teurgo"))
	p.deeds[1]["cura"] = 900.
	assert(p.become(1,"rise","teurgo") and me.vow=="teurgo" and me.rise=="")
	p.boss = 10
	p.respawn = 0.
	assert(p.wound(1,20.) and p.boss==0 and me.rise=="teurgo" and "teurgo" in me.risen and me.wins==5)
	p.simulate(1./30)
	assert(me.art.rise=="teurgo")
	# Another member may earn the same one.
	assert(p.owed(p.players[2],p.deeds[2],"teurgo").size()>0)
	p.players[2].merge({"wins":4,"oath":true,"relic":true},true)
	p.deeds[2]["cura"] = 900.
	p.players[2].pos = p.Valley.MIRA
	assert(p.become(2,"rise","teurgo") and p.players[2].vow=="teurgo")
	# ----------------------------------------------------------- what is kept
	p.persist(1)
	var kept := ConfigFile.new()
	assert(kept.load(p.save_file)==OK)
	p.profile = kept
	var before: Dictionary = me.duplicate(true)
	p.arenas[1].release()
	p.arenas.erase(1)
	Bot.member(p,1)
	p.players[1].wins = before.wins
	p.learn(1,"1")
	for key in ["vocation","spec","rise","risen"]:
		assert(p.players[1][key]==before[key],key)
	# A damaged file gives nothing away.
	kept.set_value("1","spec","drago")
	kept.set_value("1","risen",["drago",7,"lama"])
	kept.set_value("1","rise","morte")
	kept.set_value("1","deeds",{"cura":"tanta","uso":INF})
	p.learn(1,"1")
	assert(p.players[1].spec=="" and p.players[1].risen==["lama"] and p.players[1].rise=="")
	for seat in p.arenas:
		p.arenas[seat].release()
	p.arenas.clear()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_file))
	g.free()
	print("PASS party_classes")
	quit()
