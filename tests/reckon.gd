extends SceneTree

# How far everything done once leads, land after land from the easiest, with
# and without the lesser points of the lands outgrown (ranks.gd, share). A
# count on the data, not a game: enemies are taken once each, choices at the
# reward of the step, what the older lands give as counted by hand below.
const OLD := {"valle":95,"strada":60,"alta":25,"isola":28,"cenere":30,"arcipelago":30,"monte":25,"sale":30,"mare":48,"largo":30,"lago":38,"nevi":38,"palude":38}
# Camps of before, by land.
const CAMPS := {"valle":60,"strada":15,"alta":60,"cenere":35,"monte":30,"sale":40,"mare":25,"lago":40,"nevi":40,"palude":40,"largo":30,"arcipelago":30}

func _initialize():
	run.call_deferred()

func gains(one) -> int:
	var sum := 0
	if one is Dictionary:
		for key in one:
			if key is String and key=="end" and one[key] is Array and one[key].size()>1:
				sum += one[key][1]
			elif key is String and key=="choices":
				sum += one[key].reduce(func(a,c): return maxi(a,gains(c)),0)
			elif key is String and key=="fame" and one[key] is int:
				sum += one[key]
			else:
				sum += gains(one[key])
	elif one is Array:
		for x in one:
			sum += gains(x)
	return sum

func run():
	var g = load("res://world.tscn").instantiate()
	g.file = "user://reckon.cfg"
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var R = load("res://ranks.gd")
	var T: Array = g.path.THRESHOLDS
	var chunks := []
	for z in OLD:
		chunks.append([z,OLD[z]*50.,CAMPS.get(z,0),0,z])
	for life in g.vite.lands:
		var fame := 0
		var own := 0
		for id in life.tales.TALES:
			var one: Dictionary = life.tales.TALES[id]
			if one.has("trade"):
				own += gains(one)/21
			elif one.has("level"):
				chunks.append([life.zone,gains(one)*50.,3,one.level,id])
			else:
				fame += gains(one)
		# The chief, who has a name, the finds and the first defence.
		fame += own+3+3+3+1+gains(life.HIDDEN)
		chunks.append([life.zone,fame*50.,life.ROLL.size(),0,life.id])
	chunks.append(["valle",60*50.,25,0,"valbruma"])
	var reached := 0
	for grey in [false,true]:
		var xp := 0.
		var left := chunks.duplicate()
		var log_ := []
		while left:
			var lv: int = T.bsearch(int(xp),false)
			var can := left.filter(func(c): return c[3]<=lv)
			if can.is_empty():
				can = left
			can.sort_custom(func(a,b): return maxi(a[3],R.band(a[0])[1])<maxi(b[3],R.band(b[0])[1]))
			var c: Array = can[0]
			left.erase(c)
			var of: Array = R.band(c[0])
			var got := 0.
			# In ten slices, since the level grows meanwhile.
			for i in 10:
				lv = mini(40,T.bsearch(int(xp),false))
				var p: float = R.part(lv,of) if grey else 1.
				var e: float = clampf(1.-float(lv-of[1])/R.GREY,0.,1.)
				var add: float = c[1]*p/10.+c[2]*9.*e/10.
				xp += add
				got += add
			if c[3]:
				lv = clampi(T.bsearch(int(xp),false),c[3],mini(c[3]+R.SPREAD,39))
				xp += (T[lv]-T[lv-1])*R.TALE
			log_.append("%s %d"%[c[4],mini(40,T.bsearch(int(xp),false))])
		print("grigie " if grey else "piene ",int(xp)," livello ",T.bsearch(int(xp),false),"  ",", ".join(log_))
		reached = mini(40,T.bsearch(int(xp),false))
	print("PASS reckon" if reached==40 else "FAILED reckon %d"%reached)
	quit(0 if reached==40 else 1)
