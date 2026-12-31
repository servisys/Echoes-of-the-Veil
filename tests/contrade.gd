extends SceneTree

# Every living land made of data (contrade.gd LANDS), looked at from outside:
# whatever the tables name can be reached on foot, the paths of a village hold
# together, no key is used twice, every condition means something, and every
# picture of the land is there. "-- --land=cenere" for one only.
var g
var bad := []

func _initialize():
	run.call_deferred()

func say(text: String):
	bad.append(text)
	print("  - ",text)

# The closest place that would do, to write in the table instead.
func better(life,p: Vector2) -> Vector2:
	for r in range(1,24):
		for i in 16:
			var q := (p+Vector2.RIGHT.rotated(i*TAU/16.)*r*.4).snappedf(.2)
			var a: Vector3 = life.at(q)
			var b: Vector3 = g.land.walkable(a,a)
			if life.within(a) and Vector2(a.x-b.x,a.z-b.z).length()<.05 and [Vector2(1,0),Vector2(0,1),Vector2(-1,0),Vector2(0,-1)].all(func(w): return absf(life.at(q+w).y-a.y)<.9):
				return q
	return Vector2.INF

func spot(life,p: Vector2,what: String,room:=.12):
	var a: Vector3 = life.at(p)
	var b: Vector3 = g.land.walkable(a,a)
	var gap := Vector2(a.x-b.x,a.z-b.z).length()
	if gap>room:
		say("%s: %s %s è dentro qualcosa (%.1f m) • meglio %s"%[life.id,what,p,gap,better(life,p)])
	if not life.within(a):
		say("%s: %s %s è fuori dalla regione"%[life.id,what,p])
	var steep := 0.
	for q in [Vector2(1,0),Vector2(0,1),Vector2(-1,0),Vector2(0,-1)]:
		steep = maxf(steep,absf(life.at(p+q).y-a.y))
	if steep>1.1:
		say("%s: %s %s è su un pendio (%.1f) • meglio %s"%[life.id,what,p,steep,better(life,p)])

func conditions(life,one,where: String):
	if one is Dictionary:
		for key in one:
			if key in ["if","skip"]:
				life.holds(one[key])
			if key not in ["mark","clear"]:
				conditions(life,one[key],where)
	elif one is Array:
		if one.size()==2 and one[0] is String and one[1] is String and where=="testi":
			life.holds(one[0])
		for part in one:
			conditions(life,part,where)

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://contrade-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.land.road.rehearse(g,"cenereviva")
	g.refresh()
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--land="):
			only = a.get_slice("=",1)
	var taken := {}
	for life in g.vite.lands:
		if only and life.id!=only:
			continue
		if life.has_method("grown"):
			life.rehearse(g)
			life.prepare(g)
		elif life.C:
			# Beyond the roads the ground is made by who travels there.
			life.realm(g).prepare()
			life.arrive(g)
		var t = life.folk.words
		var keys := {}
		for one in life.ROLL:
			if keys.has(one[0]):
				say("%s: numero %d usato due volte"%[life.id,one[0]])
			keys[one[0]] = true
			life.holds(one[4])
			spot(life,one[2],"nemico %d"%one[0],.4)
			for p in one[5]:
				spot(life,p,"giro %d"%one[0],.6)
		if taken.has(life.first):
			say(life.id+": stessi numeri di "+taken[life.first])
		taken[life.first] = life.id
		for p in life.FORT.stores:
			var free := false
			for i in 8:
				var q: Vector2 = p+Vector2.RIGHT.rotated(i*PI*.25)*2.
				free = free or g.land.walkable(life.at(q),life.at(q)).distance_to(life.at(q))<.3
			if not free:
				say("%s: la scorta %s non si raggiunge"%[life.id,p])
		for one in life.HIDDEN:
			spot(life,one[1],one[0],.6)
			for chest in (life.realm(g).scene if life.has_method("realm") else g.land.open).chests:
				if chest[2].distance_to(life.at(one[1]))<4.5:
					say("%s: %s è addosso a un forziere"%[life.id,one[0]])
		for p in life.HERBS:
			spot(life,p,"erba",.6)
		for id in life.EVENTS:
			var e: Dictionary = life.EVENTS[id]
			life.holds(e.get("if",""))
			for p in e.get("at",[]):
				spot(life,p,"evento "+id,.6)
			if e.kind=="lost" and not t.FOLK.has(e.who):
				say(life.id+": chi si perde non esiste")
			if e.has("prop") and not life.scene.props.has(e.prop):
				say(life.id+": manca l’oggetto "+e.prop)
		spot(life,life.hearth,"focolare")
		for id in t.SPOTS:
			spot(life,t.SPOTS[id][0],"posto «%s»"%id)
		for p in t.CORNERS:
			spot(life,p,"angolo")
		for id in t.FOLK:
			for row in t.FOLK[id][6]:
				if not t.SPOTS.has(row[1]):
					say("%s: %s va in un posto che non esiste, %s"%[life.id,id,row[1]])
			if not t.HELLO.has(id):
				say("%s: %s non sa salutare"%[life.id,id])
			life.holds(t.THERE.get(id,""))
		for one in t.CALLED:
			life.holds(one[1])
			if not t.SPOTS.has(one[2]):
				say("%s: chiamati in un posto che non esiste, %s"%[life.id,one[2]])
		for one in t.BARKS:
			life.holds(one[1])
		for one in life.folk.news_:
			life.holds(one[0])
		for id in t.MEET:
			if t.SPOTS[t.MEET[id]][2]:
				say("%s: %s aspetta al chiuso"%[life.id,id])
		# The paths: whoever lives here can walk between all the places of a day.
		life.folk.weave(100000)
		for id in t.FOLK:
			var day: Array = t.FOLK[id][6]
			for row in day:
				var from: Vector2 = t.SPOTS[day[0][1]][0]
				var to: Vector2 = t.SPOTS[row[1]][0]
				if from.distance_to(to)<60.:
					var net = life.folk.net
					var way: PackedInt64Array = net.get_id_path(net.get_closest_point(life.at(from)),net.get_closest_point(life.at(to)))
					if way.is_empty():
						say("%s: %s non arriva da %s a %s"%[life.id,id,day[0][1],row[1]])
		# Nobody stands inside anybody else, at any hour.
		for hour in 24:
			life.clock.hour = hour+.5
			for id in t.FOLK:
				life.folk.plan(g,id,life.folk.state[id],Vector2(9999,0))
			for id in t.FOLK:
				for other in t.FOLK:
					var a: Dictionary = life.folk.state[id]
					var b: Dictionary = life.folk.state[other]
					if id<other and a.on and b.on and not a.in and not b.in and a.at.distance_to(b.at)<1.:
						say("%s: %s e %s uno dentro l’altro alle %d"%[life.id,id,other,hour])
		var tales: Dictionary = life.tales.TALES
		for id in tales:
			var tale: Dictionary = tales[id]
			if tale.icon not in preload("res://emblem_names.gd").NAMES:
				say("%s: %s ha un simbolo che non c’è, %s"%[life.id,id,tale.icon])
			if tale.giver and not t.FOLK.has(tale.giver):
				say("%s: %s la dà nessuno"%[life.id,id])
			for s in tale.steps:
				for one in s.get("seek",[])+s.get("puzzle",[]):
					spot(life,one[0],"missione "+id,.9)
				for kind in ["race","stand","follow"]:
					if s.has(kind):
						spot(life,s[kind][0],"missione "+id,.9)
				for p in s.get("gates",[])+s.get("path",[]):
					spot(life,p,"missione %s, strada"%id,.9)
				for one in s.get("ways",[]):
					spot(life,one[0],"missione "+id,.9)
					life.holds(one[2])
				for word in ["read","quiet"]:
					if s.has(word):
						spot(life,s[word][0],"missione "+id,.9)
				for word in ["at","from","out"]:
					if s.has(word):
						spot(life,s[word],"missione %s, %s"%[id,word],.6)
				if s.get("seek",[1,2,3]).size()!=3:
					say(life.id+": "+id+" vuole tre cose da guardare")
		conditions(life,tales,"testi")
	g.free()
	for i in 3:
		await process_frame
	print("PASS contrade" if bad.is_empty() else "FAILED contrade %d"%bad.size())
	quit(0 if bad.is_empty() else 1)
