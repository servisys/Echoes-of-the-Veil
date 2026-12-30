extends SceneTree

# The rules of the classes alone, without a world: every class, path and
# evolution is played by following its own advice. With "-- --table" it also
# prints the measures kept in docs/CLASSES.md.
const Craft = preload("res://craft.gd")
const Vocations = preload("res://vocations.gd")
const Evolutions = preload("res://evolutions.gd")
const Disciplines = preload("res://disciplines.gd")
const Names = preload("res://emblem_names.gd")
const Arena = preload("res://tests/dummy_arena.gd")
var failures := 0
var arenas := []

func check(ok: bool,what: String):
	if not ok:
		failures += 1
		print("FAIL ",what)

func fight(id: String,path: String,level: int,many: int,seconds: float,evolution:="",hp:=1e7,seed_:=7,lore:={}) -> Arena:
	var a := Arena.new()
	a.craft = Craft.new()
	a.craft.rng.seed = seed_
	for i in many:
		a.add(Vector3(i*2.2-many,0,-9.-i),hp,many==1)
	a.craft.setup(a,id,path,level,evolution,lore)
	a.play(seconds)
	arenas.append(a)
	return a

func _init():
	var table := "--table" in OS.get_cmdline_user_args()
	check(Vocations.ALL.size()==21,"twenty-one classes")
	check(Evolutions.ALL.size()==15,"fifteen evolutions")
	var names := {}
	var specs := 0
	for id in Vocations.ALL:
		var p := Vocations.page(id)
		check(p.id==id and not names.has(p.name),"identity of "+id)
		names[p.name] = true
		check(p.specs.size()==3,"three paths for "+id)
		check(Vocations.GROUPS.has(p.group),"group of "+id)
		for text in ["line","story","strong","weak","bond","gear"]:
			check(p[text].length()>12,text+" of "+id)
		var plans: Array = [p.arts[0],p.arts[1]]
		var icons: Array = [p.icon,p.pool.icon]
		for s in p.specs:
			specs += 1
			check(not names.has(s+"/"+p.specs[s].name),"name of "+s)
			plans.append(p.specs[s].art)
			icons.append(p.specs[s].icon)
		for plan in plans:
			check(plan.cap.length()<=12 and plan.text.length()>20 and plan.when.length()>8,"texts of "+plan.title)
			icons.append(plan.icon)
		for icon in icons:
			check(icon in Names.NAMES,"symbol %s of %s"%[icon,id])
		var ways := {"":fight(id,"",7,3,40.).seen}
		for s in p.specs:
			ways[s] = fight(id,s,7,3,40.).seen
		for x in ways:
			for y in ways:
				if x<y:
					var apart: Array = ways[x].keys().filter(func(e): return not ways[y].has(e))+ways[y].keys().filter(func(e): return not ways[x].has(e))
					check(not apart.is_empty(),"%s: «%s» and «%s» fight in the same way"%[id,x,y])
		for s in p.specs:
			var one := fight(id,s,7,1,60.)
			var three := fight(id,s,7,3,60.)
			check(one.dealt>0. and three.dealt>0.,"wounds by "+s)
			check(one.wasted<90,"advice of %s/%s wastes %d"%[id,s,one.wasted])
			var press: Array = [0,0,0,0]
			for slot in 3:
				var a := fight(id,s,7,3,1.)
				a.pack.values().map(func(f): f.root = 3.)
				a.craft.pool = a.craft.cap
				if id=="tessitore":
					a.craft.trade.souls = ["ira","fame","quiete"]
				if id=="burattinaio":
					for k in a.pack: a.craft.trade.tie(a.craft,k)
				if id=="emomante":
					for k in a.pack: a.craft.dot(k,"emorragia",.2,5,1.,"sangue")
				if id in ["architetto"]:
					a.craft.trade.parts = ["artigli","costole","ali"]
					a.craft.trade.build(a.craft)
				a.craft.trade.set("rune",1)
				a.craft.trade.set("last",0)
				a.craft.wait = [0.,0.,0.,0.,0.,0.]
				a.craft.queue.clear()
				for f in a.pack.values(): f.pos = a.pos+a.face*2.+Vector3(f.pos.x*.2,0,0)
				a.life_ = 80.
				var serial: int = a.craft.serial
				check(a.craft.use(slot),"%s/%s art %d"%[id,s,slot])
				var state: int = a.craft.buffs.size()+a.craft.zones.size()+a.craft.minions.size()+a.craft.queue.size()
				check(a.craft.serial>serial or state>0,"%s/%s art %d leaves a trace"%[id,s,slot])
			if table:
				var best := 0.
				var j := 0
				var sum := 0.
				for i in one.trace.size():
					sum += one.trace[i][1]
					while one.trace[i][0]-one.trace[j][0]>5.:
						sum -= one.trace[j][1]
						j += 1
					best = maxf(best,sum)
				print("%s|%s|%d|%d|%d|%d|%d|%d|%d"%[p.name,p.specs[s].name,one.dealt/60./20.*100.,three.dealt/60./20.*100.,best/5./20.*100.,three.hurt/maxf(1.,three.raw)*100. if three.raw>0. else -1.,three.raw,three.cured-three.paid,three.held])
	check(specs==63,"sixty-three paths, not %d"%specs)
	# A level never takes anything away, and low levels work too.
	for id in Vocations.ALL:
		for level in [1,2,4]:
			var a := fight(id,"",level,2,12.)
			check(a.dealt>0.,"%s at level %d"%[id,level])
			check(not a.craft.use(2) and not a.craft.use(3),"no path yet for "+id)
	for id in Evolutions.ALL:
		var p := Evolutions.page(id)
		check(p.id==id and p.icon in Names.NAMES and p.art.icon in Names.NAMES,"page of "+id)
		check(p.gift.length()>15 and p.price.length()>15 and p.needs.size()>=2 and p.whisper.length()>30,"gift, price and conditions of "+id)
		for trade in ["guerriero","emomante","tessitore","bardo"]:
			var s: String = Vocations.page(trade).specs.keys()[0]
			var a := fight(trade,s,7,3,30.,id,900.)
			check(a.dealt>0.,"%s with %s"%[trade,id])
		var a := fight("barbaro","berserker",7,3,2.,id)
		a.craft.wait[3] = 0.
		a.life_ = 60.
		if id=="echi": a.craft.rise.kept = [0,1]
		for f in a.pack.values(): f.pos = a.pos+a.face*2.
		var serial: int = a.craft.serial
		check(a.craft.use(3),"art of "+id)
		check(a.craft.serial>serial or a.craft.buffs.size()>0 or a.craft.zones.size()>0,"trace of "+id)
	for id in Disciplines.ALL:
		var a := fight("mago","piromante",7,3,40.,"",300.,7,{id:3})
		check(a.dealt>0.,"discipline "+id)
	for a in arenas:
		a.craft.queue.clear()
		a.craft.rules.clear()
		a.craft.a = null
	if failures:
		print("FAILED craft ",failures)
	else:
		print("PASS craft")
	quit(1 if failures else 0)
