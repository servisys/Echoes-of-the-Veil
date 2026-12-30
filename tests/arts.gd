extends SceneTree

# Each class has two arts and each origin one. All of them must do something
# to the enemy or to the hero, and leave nothing behind.
var g

func _initialize():
	run.call_deferred()

func step(seconds: float,seen: Callable=func(): return false) -> bool:
	for i in int(seconds/.033):
		g._physics_process(.033)
		if seen.call():
			return true
	return false

func arena(job: int,origin: int):
	g.arts.clear(g)
	g.path.job = job
	g.path.origin = origin
	g.battle_bar.cooldown = 0.
	g.arts.second = 0.
	g.arts.blood = 0.
	g.battle_bar.clear()
	g.health = 60
	g.guard = 0.
	g.echo = 3.
	g.riposte = 0.
	g.hero.position = Vector3(0,0,-3)
	for key in g.foes:
		g.foes[key].root = 60.
		g.foes[key].wind = 0.
		g.remaining[key] = 900
		g.foes[key].actor.position = Vector3(0,0,-10) if key==-5 else Vector3(-1.6,0,-11)
	g.view()

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://arts-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.interact()
	for key in g.foes.keys():
		if key not in [-5,-16]:
			g.foes.erase(key)
	var names := {}
	for plan in g.arts.CLASS+[g.arts.ORIGIN]:
		for art in plan:
			assert(art.size()==7 and not names.has(art[0]) and art[2] in preload("res://emblem_names.gd").NAMES)
			names[art[0]] = true
	assert(names.size()==12+g.path.ORIGINS.size())
	# The second art of every class wounds, near or far.
	for job in 6:
		arena(job,0)
		g.battle_bar.activate(5)
		assert(g.arts.second>0. and g.battle_bar.cooldown==0.)
		assert(step(9.,func(): return g.remaining[-5]<900))
		if job==0:
			assert(g.hero.position.distance_to(g.foes[-5].actor.position)<2.4)
		if job in [1,4]:
			step(.1)
			assert(g.remaining[-16]<900)
		if job==2:
			var after: int = g.remaining[-5]
			step(1.5)
			assert(g.remaining[-5]<after)
		var spent: float = g.arts.second
		g.battle_bar.activate(5)
		assert(g.arts.second==spent)
		if job in [3,5]:
			assert(not g.arts.ally.is_empty())
			step(15.)
			assert(g.arts.ally.is_empty())
	# Nobody within reach: nothing is spent.
	arena(1,0)
	g.hero.position = Vector3(0,0,20)
	g.battle_bar.activate(5)
	assert(g.arts.second==0.)
	# The thief ends up on the far side of the enemy.
	arena(2,0)
	g.hero.position = Vector3(0,0,-3)
	g.battle_bar.activate(4)
	assert(g.riposte==3. and g.counter_target==g.foes[-5].actor.get_instance_id())
	assert(g.hero.position.z<-10.)
	# Human: everything is ready again.
	arena(0,0)
	g.battle_bar.cooldown = 9.
	g.arts.second = 9.
	g.battle_bar.activate(6)
	assert(g.health==90 and g.echo==0. and g.battle_bar.cooldown==0. and g.arts.second==0. and g.arts.blood==40.)
	# Elf: untouched and faster.
	arena(0,1)
	g.battle_bar.activate(6)
	assert(g.guard==3. and g.arts.speed()>1.)
	step(3.2)
	assert(g.arts.speed()==1.)
	# Dwarf: less than half.
	arena(0,2)
	g.battle_bar.activate(6)
	assert(g.arts.ward(20)==8)
	step(7.2)
	assert(g.arts.ward(20)==20)
	# Beast: enemies stand still, blows are heavier.
	arena(0,3)
	for key in g.foes:
		g.foes[key].root = 0.
	g.battle_bar.activate(6)
	assert(g.foes[-5].root>=1.6 and g.arts.fury(g)==9)
	# Threshold: fire around, and one death refused.
	arena(0,4)
	g.hero.position = Vector3(0,0,-8)
	g.battle_bar.activate(6)
	assert(step(1.,func(): return g.remaining[-5]<900))
	g.health = 0
	assert(g.arts.spare(g) and g.health==40)
	step(1.)
	assert(not g.arts.spare(g))
	# Orc: whoever is near is hurt and stands still, whoever is far is not.
	arena(0,5)
	g.hero.position = Vector3(0,0,-8)
	for key in g.foes:
		g.foes[key].root = 0.
	g.foes[-16].actor.position = Vector3(0,0,-20)
	g.battle_bar.activate(6)
	assert(g.remaining[-5]<900 and g.remaining[-16]==900 and g.foes[-5].root>=1.5 and g.arts.blood==30.)
	# Goblin: nothing is thrown at nobody, then it burns for a while.
	arena(0,6)
	g.hero.position = Vector3(0,0,20)
	g.battle_bar.activate(6)
	assert(g.arts.blood==0. and g.arts.power<0)
	arena(0,6)
	g.battle_bar.activate(6)
	var burnt: int = g.remaining[-5]
	assert(burnt<900 and g.arts.blood==24.)
	step(2.)
	assert(g.remaining[-5]<burnt)
	# Hill folk: a little at a time, fifty in all.
	arena(0,7)
	g.health = 20
	g.hero.position = Vector3(0,0,20)
	g.battle_bar.activate(6)
	step(8.4)
	assert(g.health in range(65,76) and g.arts.power<0,str(g.health))
	# Iron orc: faster, and a third of each wound stays outside.
	arena(0,8)
	g.battle_bar.activate(6)
	assert(g.arts.ward(30)==20 and g.arts.speed()>1. and g.arts.blood==34.)
	step(8.2)
	assert(g.arts.ward(30)==30 and g.arts.speed()==1.)
	# Half elf: both halves help.
	arena(0,9)
	g.battle_bar.activate(6)
	assert(g.health==80 and g.echo==0. and g.arts.speed()>1.)
	step(4.2)
	assert(g.arts.speed()==1.)
	# Half orc: the worse it goes, the harder the blow.
	arena(0,10)
	g.battle_bar.activate(6)
	g.health = 100
	var whole: int = g.arts.fury(g)
	g.health = 10
	assert(whole>0 and g.arts.fury(g)>whole)
	step(8.2)
	assert(g.arts.fury(g)==0)
	# Troll: a boulder for somebody only, and wounds that close by themselves.
	arena(0,11)
	g.hero.position = Vector3(0,0,20)
	g.battle_bar.activate(6)
	assert(g.arts.blood==0. and g.arts.power<0)
	arena(0,11)
	for key in g.foes:
		g.foes[key].root = 0.
	g.battle_bar.activate(6)
	assert(g.remaining[-5]<900 and g.foes[-5].root>=1.9 and g.arts.blood==26. and g.arts.power<0)
	for origin in [10,11]:
		arena(0,origin)
		g.hero.position = Vector3(0,0,20)
		g.health = 20
		g.arts.mend = 0.
		for i in 91:
			g.arts.tick(g,.1)
		assert(g.health==(23 if origin==11 else 20),str(g.health))
	g.arts.clear(g)
	assert(g.arts.bolts.is_empty() and g.arts.lights.is_empty() and g.arts.wounds.is_empty())
	# Every class wears gear of its own, with or without a helm.
	var worn := {}
	for job in 6:
		for helm in [-1,7]:
			g.path.job = job
			g.loot.worn[1] = helm
			g.view()
			var look = g.hero.look
			assert(look.calling[0]==job and look.badges.size()>=1)
			worn[look.pieces.Hero.mesh] = job
	assert(worn.size()>=6)
	for job in 6:
		assert(job in worn.values())
	await create_timer(.5).timeout
	DirAccess.remove_absolute(g.file)
	g.free()
	await create_timer(.25).timeout
	print("PASS arts")
	quit()
