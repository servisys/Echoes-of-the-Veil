extends SceneTree

func _initialize():
	run.call_deferred()

func start(file):
	var g = preload("res://world.tscn").instantiate()
	g.file = file
	root.add_child(g)
	g.set_physics_process(false)
	return g

# Gloves, trousers, an earring on each side, and saves from before them.
func places(file: String):
	var old := ConfigFile.new()
	old.load(file)
	old.set_value("loot","owned",[1,0,0,0,0,0,0,1,0,0,0,1,0,0,0])
	old.set_value("loot","worn",[0,7,11])
	old.erase_section_key("loot","more")
	old.erase_section_key("satchel","ring2")
	old.set_value("hero","position",Vector3(0,0,7))
	old.save(file)
	var g = start(file)
	var loot = g.loot
	assert(loot.worn==[0,7,11,-1,-1,-1,-1] and g.satchel.ring2==-1)
	# What the enemies leave goes on by itself while a place is free.
	for id in [15,19,23,25,26]:
		loot.gain(g,id)
	assert(loot.worn==[0,7,11,15,19,23,25] and loot.owned[26]==1)
	assert(loot.bonus(g,"difesa")==2+3+1+1 and loot.bonus(g,"critico")==4)
	# An earring never hangs twice: moved to the other ear, it trades places.
	assert(loot.wear(g,23,6) and loot.worn.slice(5)==[25,23])
	assert(loot.wear(g,26,6) and loot.worn.slice(5)==[25,26])
	assert(not loot.wear(g,26,3) and not loot.wear(g,15,6))
	assert(loot.wear(g,15) and loot.worn[3]==-1 and loot.wear(g,15) and loot.worn[3]==15)
	# The bag sends a thing to the place touched last.
	g.CharacterSheet.open(g)
	g.panel.find_child("DropSlot10",true,false).pressed.emit()
	g.panel.find_child("Find23",true,false).pressed.emit()
	g.panel.find_child("Act",true,false).pressed.emit()
	assert(loot.worn.slice(5)==[23,26])
	g.close()
	var kept: Array = loot.worn.duplicate()
	assert(g.save())
	var data: ConfigFile = g.snapshot()
	assert(data.get_value("loot","worn")==[0,7,11] and data.get_value("loot","more")==[15,19,23,26])
	# The same through the file that travels to another device.
	var Heroes = preload("res://heroes.gd")
	Heroes.christen(data,"Oda")
	var back = Heroes.inspect(Heroes.encode(data),g.snapshot())
	assert(back and back.get_value("loot","more")==[15,19,23,26])
	old.set_value("who","name","Oda")
	assert(Heroes.inspect(Heroes.encode(old),data)!=null)
	assert(Heroes.portrait(back).loot.worn==kept)
	g.free()
	g = start(file)
	assert(g.loot.worn==kept)
	g.free()

# Many things from each kind of enemy, counted by quality.
func chances(g):
	var loot = g.loot
	seed(7)
	for rank in loot.ODDS.size():
		var sum := 0
		var seen := [0,0,0,0,0]
		for i in 20000:
			seen[loot.grade(rank)] += 1
		for level in 5:
			sum += loot.ODDS[rank][level]
			assert(absf(seen[level]/20.-loot.ODDS[rank][level])<16.)
			assert(loot.ODDS[rank][level]>0 or not seen[level])
		assert(sum==1000)
	# Epic and legendary things wait for the raids.
	for rank in loot.ODDS.size():
		for i in 300:
			assert(loot.FINDS[loot.choose(rank)][2]<=2)
	# Few things fall: common enemies almost never, chosen ones one time in three.
	for case in [[loot.COMMON,loot.CHANCE,70.],[loot.CHOSEN,loot.SOME,350.]]:
		var fallen := 0
		for i in 1000:
			loot.ground.map(func(item): item.node.free())
			loot.ground.clear()
			loot.spoils(g,case[0],Vector3(0,0,4),0,case[1])
			fallen += loot.ground.size()
		assert(absf(fallen-case[2])<50.)
	# A family carries its own kinds more often than the others.
	var apt := 0
	for i in 2000:
		apt += int(loot.FINDS[loot.choose(loot.COMMON,[0])][1]==0)
	assert(apt>1100 and apt<1700)
	# Every boss has four different rare things, each with its own odds.
	var road = g.land.road
	var pools: Array = loot.VALLEY.values()+loot.DEPTHS.values()+road.POOLS.values()
	assert(loot.SHARES.reduce(func(a,b): return a+b)==100)
	for pool in pools:
		assert(pool.size()==4)
		for id in pool:
			assert(loot.FINDS[id][2]==2 and pool.count(id)==1)
	for id in loot.FINDS.size():
		assert(loot.FINDS[id][2]!=2 or pools.any(func(pool): return id in pool))
	for f in g.foes.keys():
		g.foes[f].actor.queue_free()
	g.foes.clear()
	g.descent.level = 0
	road.fallen = road.Husk.VOICE
	var left := {}
	loot.ground.map(func(item): item.node.free())
	loot.ground.clear()
	for i in 1000:
		road.spoils(g,Vector3(0,0,4),loot.BOSS,1.,40)
		assert(loot.ground.size()==2)
		var id: int = loot.ground[1].id
		left[id] = left.get(id,0)+1
		loot.ground.map(func(item): item.node.free())
		loot.ground.clear()
	for i in 4:
		assert(absf(left[road.POOLS[road.Husk.VOICE][i]]/10.-loot.SHARES[i])<6.)
	road.fallen = -1
	# Armour stops part of a blow, never most of it, and plain clothes at
	# their best stay behind a legend.
	loot.owned.fill(loot.PEAK)
	assert(loot.amounts(10).difesa==4 and loot.amounts(14).difesa==5 and loot.amounts(5).colpo==17)
	# A thing left by somebody stronger is a better one, except in what is a
	# share of a whole. A better copy lifts the one already owned.
	assert(loot.measure(2,1,10)==loot.FINDS[2][3] and loot.measure(2,1,40)=={"colpo":12,"critico":15} and loot.measure(10,1,40).difesa==2)
	loot.power.fill(0)
	assert("Migliorato" in loot.gain(g,5,40) and loot.power[5]==40 and loot.amounts(5).colpo==27)
	assert("massimo" in loot.gain(g,5,20) and loot.power[5]==40)
	loot.power.fill(0)
	loot.owned.fill(1)

func run():
	var file := "user://loot-%d.cfg"%Time.get_ticks_usec()
	var g = start(file)
	var loot = g.loot
	assert(loot.count()==0 and loot.bonus(g,"colpo")==0)
	g.stage = 1
	g.remaining = g.wave()
	g.spawn()
	# A guardian always leaves a thing and some coins.
	var foe = g.foes[-5].actor
	g.hero.position = foe.position+Vector3(0,0,2.2)
	g.remaining[-5] = 1
	g.attack(false)
	for i in 9:
		g.impact.advance(g,.02)
	assert(not g.foes.has(-5))
	assert(g.heft.trauma>.8 and g.hero.look.pause>0.)
	assert(loot.ground.size()==2 and loot.ground[1].id>=0 and loot.FINDS[loot.ground[1].id][2]<=2)
	loot.ground[1].id = 7
	g.save()
	var place: Vector3 = loot.ground[1].at
	for item in loot.ground:
		assert(item.at.distance_to(foe.position)<2.)
	# Unclaimed spoils survive a reload.
	g.free()
	g = start(file)
	loot = g.loot
	assert(loot.ground.size()==2 and loot.ground[1].at==place and loot.ground[1].lv>=1)
	g.hero.position = place+Vector3(0,0,6)
	for i in 80:
		loot.tick(g,.016)
	assert(loot.ground.size()==2)
	g.hero.position = place
	var before: int = g.path.damage(false,1)
	loot.tick(g,.016)
	assert(loot.owned[7]==1 and loot.worn==[-1,7,-1,-1,-1,-1,-1])
	assert(loot.bonus(g,"colpo")==3 and loot.bonus(g,"difesa")==2)
	assert(g.path.damage(false,1)==before)
	g.view()
	assert(not g.hero.look.pieces.Helm.visible and g.hero.look.extras.size()==1)
	# A copy tempers the item, up to the fifth. Then it is worth coins.
	assert("Tempra 2" in loot.gain(g,7) and loot.bonus(g,"colpo")==4)
	loot.owned[7] = loot.PEAK
	var purse: int = g.satchel.coins
	loot.gain(g,7)
	assert(loot.owned[7]==loot.PEAK and g.satchel.coins==purse+loot.WORTH[2])
	# A found weapon and a merchant's weapon exclude each other.
	for f in g.foes.values():
		f.actor.position = Vector3(0,0,-200)
	g.impact.clear()
	g.satchel.owned[1] = true
	g.satchel.wear(g,1)
	assert(g.path.weapon==1)
	loot.gain(g,5)
	assert(loot.worn[0]==-1)
	g.CharacterSheet.open(g,4)
	var tile = g.panel.find_child("Find5",true,false)
	assert(tile.up)
	tile.pressed.emit()
	g.panel.find_child("Act",true,false).pressed.emit()
	assert(loot.worn[0]==5 and g.path.weapon==0)
	assert(g.panel.find_child("Act",true,false).text=="Riponi")
	assert(g.panel.find_child("DropSlot0",true,false).tooltip_text=="Spina del Re")
	g.close()
	g.view()
	assert(not g.hero.look.weapon.visible and g.hero.look.extras.size()==2)
	g.free()
	g = start(file)
	assert(g.loot.worn==[5,7,-1,-1,-1,-1,-1] and g.path.weapon==0)
	g.satchel.wear(g,1)
	assert(g.loot.worn[0]==-1 and g.path.weapon==1)
	# Every item can be worn and drops only from its own quality.
	for id in g.loot.FINDS.size():
		g.loot.gain(g,id)
		g.loot.worn.fill(-1)
		g.loot.worn[g.loot.FINDS[id][1]] = id
		g.view()
		assert(g.loot.describe(id)!="")
	chances(g)
	g.free()
	places(file)
	# Damaged saves fall back to safe values. Arena spoils come along.
	var data := ConfigFile.new()
	data.load(file)
	data.set_value("loot","owned",[9,"x",-4])
	data.set_value("loot","worn",[7,0,99])
	data.set_value("loot","ground",[[13,0,Vector3.ZERO,1],[99,0,Vector3.ZERO,0],"?",[2,0,Vector3(NAN,0,0),0]])
	data.save(file)
	g = start(file)
	assert(g.loot.owned[0]==5 and g.loot.owned[1]==0 and g.loot.owned[2]==0)
	assert(g.loot.owned[13]==1 and g.loot.worn==[-1,-1,13,-1,-1,-1,-1] and g.loot.ground.is_empty())
	g.free()
	DirAccess.remove_absolute(file)
	await create_timer(1.3).timeout
	print("PASS loot")
	quit()
