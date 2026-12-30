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
					var data := ConfigFile.new()
					path.store(data)
					var restored := Path.new()
					restored.restore(data,4)
					assert(restored.job==job and restored.curse==curse and restored.origin==origin)
					assert(restored.title()==path.title() and restored.hybrid==hybrid)
					assert(restored.owned==path.owned and restored.worn==[0,2])
					var melee := (28 if job==0 else 20)+(5 if origin==5 else (3 if origin==10 else 0))+12+(12 if curse==2 else 0)-(6 if hybrid else 0)
					var echo := 42+(6 if origin==4 else (3 if origin==9 else 0))+(18 if job==1 else 0)+(10 if hybrid else 0)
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
	# Points of the older branches come back once, to be spent in the trees of
	# the class; level, fame and finds stay.
	old.set_value("path","renown",5)
	old.set_value("progress","branches",[0,2,0])
	migrated.restore(old,2)
	assert(migrated.level()==3 and migrated.available()==2 and migrated.renewed)
	assert(not migrated.learn(1,2) and migrated.learn(1,0) and migrated.learn(1,1))
	assert(not migrated.learn(0,0) and migrated.damage(true,2)==42)
	migrated.store(old)
	var copy := Path.new()
	copy.restore(old,2)
	assert(copy.talents=={"1.0":1,"1.1":1} and copy.available()==0 and not copy.renewed)
	# More than the level allows is not believed.
	old.set_value("calling","talents",{"0.0":9,"1.7":1,"2.1":-2,"x":3})
	old.set_value("path","renown",999)
	copy.restore(old,2)
	assert(copy.talents=={"0.0":3} and copy.level()==33 and copy.available()==copy.level()-4)
	print("PASS paths ",count)
	quit()
