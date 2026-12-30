extends SceneTree

const Path = preload("res://path.gd")

func _initialize():
	var count := 0
	for origin in Path.ORIGINS.size():
		for job in Path.CLASSES.size():
			for curse in Path.CURSES.size():
				for hybrid in [false,true]:
					var path := Path.new()
					path.job = job
					path.origin = origin
					path.curse = curse
					path.hybrid = hybrid
					path.renown = 18
					path.owned = [true,true,true,true]
					path.wear(0)
					path.wear(2)
					for i in 4:
						path.train(0)
						path.train(1)
					assert(path.points()==0 and path.ranks==[3,3,0])
					var data := ConfigFile.new()
					path.store(data)
					var restored := Path.new()
					restored.restore(data,4)
					assert(restored.job==job and restored.curse==curse and restored.origin==origin)
					assert(restored.title()==path.title() and restored.hybrid==hybrid)
					assert(restored.owned==path.owned and restored.worn==[0,2])
					assert(restored.points()==0)
					var melee := (28 if job==0 else 20)+(5 if origin==5 else 0)+12+9+(12 if curse==2 else 0)-(6 if hybrid else 0)
					var echo := 42+15+(6 if origin==4 else 0)+(18 if job==1 else 0)+(10 if hybrid else 0)
					assert(restored.damage(false,3)==melee)
					assert(restored.damage(true,3)==echo)
					assert(restored.damage(true,4)==echo+33)
					restored.mastery = 2
					assert(restored.damage(false,3)==melee+[0,0,0,6,0,7][job])
					assert(restored.damage(true,3)==echo+[0,15,0,0,14,0][job])
					restored.mastery = 3
					assert(restored.damage(false,3)==melee and restored.damage(true,3)==echo)
					count += 1
	var old := ConfigFile.new()
	old.set_value("hero","equipped",true)
	old.set_value("path","curse",2)
	var migrated := Path.new()
	migrated.restore(old,2)
	assert(migrated.owned[0] and migrated.worn[0]==0 and migrated.curse==2)
	assert(migrated.level()==1 and not migrated.learn(0,0))
	old.set_value("path","renown",5)
	migrated.restore(old,2)
	assert(migrated.level()==3 and migrated.available()==2)
	assert(not migrated.learn(1,1) and migrated.learn(1,0) and migrated.learn(1,1))
	assert(not migrated.learn(0,0) and migrated.damage(true,2)==48)
	migrated.store(old)
	var copy := Path.new()
	copy.restore(old,2)
	assert(copy.branches==[0,2,0] and copy.available()==0)
	old.set_value("progress","branches",[9,3,-2])
	old.set_value("path","renown",999)
	copy.restore(old,2)
	assert(copy.level()==12 and copy.branches==[5,3,0] and copy.available()==3)
	print("PASS paths ",count)
	quit()
