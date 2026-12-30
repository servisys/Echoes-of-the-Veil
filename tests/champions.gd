extends SceneTree

# Levels up to twelve, the level of each land, the longer branches of talents,
# strigi, copies of wax and champions.
const Foe = preload("res://branco.gd")
const Ranks = preload("res://ranks.gd")
const Vocations = preload("res://vocations.gd")
const STEP := 1./30.
var g

func _initialize():
	run.call_deferred()

func near_(a: float,b: float) -> bool:
	return absf(a-b)<.02*maxf(1.,absf(b))

# The world runs; the hero stands where the test puts them and cannot die.
func pass_time(seconds: float,until:=Callable(),guard:=0.) -> bool:
	for i in ceili(seconds/STEP):
		g.health = 100
		g.guard = guard
		g._physics_process(STEP)
		if until.is_valid() and until.call():
			return true
	return not until.is_valid()

func clean():
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	g.battle_bar.clear()

func put(key: int,sort: int,off: Vector3):
	var foe = g.lands.add(g,key,sort,g.hero.position+off)
	foe.alert = true
	return foe

func wound(key: int,power: int,how:="heavy"):
	var foe = g.foes[key]
	g.resolve_contact({"echo":how=="echo","charged":true,"payload":g.payload(power,false,0,false,how=="heavy",how)},key,foe.actor.position.distance_to(g.hero.position))

func run():
	seed(11)
	g = preload("res://world.tscn").instantiate()
	g.file = "user://champions-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.duel.begin(g,null)
	g.land.road.rehearse(g,"campioni")
	g.duel.lessons = 4
	g.duel.welcomed = true
	g.path.choose("guerriero")
	g.refresh()
	g.close()
	var p = g.path
	var l = g.lands
	# Forty levels, each longer than the one before; what was learnt counts.
	assert(p.THRESHOLDS.size()==p.TOP and p.TOP==40)
	for i in range(2,p.TOP):
		assert(p.THRESHOLDS[i]-p.THRESHOLDS[i-1]>p.THRESHOLDS[i-1]-p.THRESHOLDS[i-2])
	for row in [[0,0,1],[2,0,2],[1,50,2],[38,0,8],[0,13364,19],[0,13365,20],[9999,0,40],[0,999999,40]]:
		p.renown = row[0]
		p.feats = row[1]
		assert(p.level()==row[2],str(row))
	assert(p.available()==15)
	# Characters from before keep at least their level, and nobody loses a talent.
	for row in [[0,1],[2,2],[5,3],[10,4],[17,5],[26,6],[38,7],[54,8],[72,9],[94,10],[120,11],[150,12],[430,12]]:
		var old := ConfigFile.new()
		old.set_value("path","renown",row[0])
		var grown = g.Path.new()
		grown.restore(old,3)
		assert(grown.level()>=row[1] and grown.level()<=row[1]+16,str([row,grown.level()]))
		var again := ConfigFile.new()
		grown.store(again)
		var twice = g.Path.new()
		twice.restore(again,3)
		assert(twice.level()==grown.level() and twice.feats==grown.feats)
	p.renown = 0
	p.feats = 0
	p.grow_to(16)
	assert(p.level()==16 and p.available()==15)
	for tier in 5:
		assert(p.learn(0,tier) and p.learn(2,tier))
	assert(not p.learn(0,5) and p.available()==5)
	var data := ConfigFile.new()
	p.store(data)
	var copy = g.Path.new()
	copy.restore(data,3)
	assert(copy.branches==[5,0,5] and copy.level()==16)
	# The level of a land keeps between its two ends.
	for row in [[1,"valle",1],[40,"valle",10],[7,"valle",7],[1,"cenere",9],[40,"sale",24],[40,"monte",21],[40,"palude",40],[1,"raid",20],[40,"raid",40]]:
		p.feats = 0
		p.grow_to(row[0])
		assert(Ranks.level(g,row[1])==row[2],str(row))
	for land in Ranks.RANGES:
		assert(Ranks.RANGES[land][1]<=p.TOP and Ranks.RANGES[land][0]<Ranks.RANGES[land][1])
	assert(l.zone(Vector3(-60,0,10))=="valle" and l.zone(Vector3(260,0,10))=="alta" and l.zone(Vector3(-400,0,0))=="monte" and l.zone(Vector3(60,0,-100))=="cenere" and l.zone(Vector3(60,0,150))=="sale")
	# Every new camp stands on ground one can tread, and no key is used twice.
	var keys := {}
	for c in l.CAMPS.size()+l.LAIRS.size():
		assert(not keys.has(l.base(c)) and l.base(c)+9<=l.LAST and l.camp_of(l.base(c)+3)==c)
		keys[l.base(c)] = true
	for k in [l.WAVES+10,l.UNREST,7700,7720,7800,7810]:
		assert(l.camp_of(k)==-1 or not keys.has(k/10*10))
	for lair in l.LAIRS:
		var spot: Vector3 = g.land.terra.on(lair[0].x,lair[0].y)
		assert(g.land.walkable(spot,spot).slide(Vector3.UP).distance_to(spot.slide(Vector3.UP))<1.5,str(lair[0]))
	# A stronger enemy wounds more, a weaker one less.
	p.feats = 0
	p.grow_to(7)
	p.branches = [0,0,0]
	assert(near_(Ranks.edge(g,9),1.07) and near_(Ranks.edge(g,4),.895) and near_(Ranks.edge(g,40),1.5))
	g.hero.position = g.land.terra.on(60,-118)
	# Nobody else comes to watch.
	for c in l.CAMPS.size()+l.LAIRS.size():
		for i in 10:
			l.rests[l.base(c)+i] = 9999.
	clean()
	# Up to the seventh level nothing changes; at the last every blow is worth half as much again.
	var plain = put(7990,Foe.FALLEN,Vector3(0,0,-2))
	assert(plain.rank==9 and Ranks.deal(g,plain,{},100)==100)
	# What it teaches: ten points between equals, nothing from far below.
	var taught: int = Ranks.lesson(g,plain)
	assert(taught>=6 and taught<=14)
	p.grow_to(11)
	assert(Ranks.lesson(g,plain)<taught and Ranks.lesson(g,plain)>0)
	p.grow_to(17)
	assert(Ranks.lesson(g,plain)==0)
	plain.set_meta("raised",true)
	p.feats = 0
	assert(Ranks.lesson(g,plain)==0)
	plain.remove_meta("raised")
	p.grow_to(40)
	assert(Ranks.deal(g,plain,{},100)>=149)
	p.branches = [5,5,5]
	plain.burst = 3
	g.duel.energy = 10.
	assert(Ranks.deal(g,plain,{},100)>=205 and g.duel.energy>=28.)
	assert(near_(Ranks.take(g,100.),81.))
	# The last breath, once.
	g.health = 0
	assert(g.last_breath() and g.health==30 and not g.last_breath())
	p.branches = [0,0,0]
	clean()
	# The strige: half a wound in the air, a dive along a line, then the ground.
	var bird = put(7990,Foe.STRIGE,Vector3(0,0,-7))
	pass_time(.3)
	assert(bird.aloft and bird.bird.position.y>.5 and Ranks.guarded(g,bird,0)==.5)
	assert(pass_time(9.,func(): return bird.wind>0. and bird.chant==""))
	assert(bird.contains(g.hero.position) and bird.cue().begins_with("Picchiata"))
	var side := Vector3(bird.cut.y,0,-bird.cut.x)
	g.hero.position = g.land.walkable(g.hero.position,g.hero.position+side*4.)
	assert(not bird.contains(g.hero.position))
	assert(pass_time(4.,func(): return bird.root>2.))
	assert(not bird.aloft and Ranks.guarded(g,bird,0)==1.)
	pass_time(.6)
	assert(bird.bird.position.y<.35)
	# If it finds the hero it drinks and rises again.
	clean()
	bird = put(7990,Foe.STRIGE,Vector3(0,0,-7))
	g.remaining[7990] = 40
	assert(pass_time(14.,func(): return g.remaining[7990]>40))
	pass_time(1.5)
	assert(bird.root<=0.)
	# A copy of wax divides at half, once; the halves do not.
	clean()
	var wax = put(7970,Foe.WAX,Vector3(0,0,-2))
	g.remaining[7970] = wax.vital/2+1
	wound(7970,30,"auto")
	pass_time(.1)
	assert(g.foes.size()==2 and wax.whole)
	g.remaining[7975] = 2
	pass_time(.1)
	assert(g.foes.size()==2)
	# Burst with its cracks, or struck while still, it stays one.
	for how in ["echo","heavy"]:
		clean()
		wax = put(7970,Foe.WAX,Vector3(0,0,-2))
		g.remaining[7970] = wax.vital/2+1
		wax.cracks = 3 if how=="echo" else 0
		wax.root = 0. if how=="echo" else 2.
		wound(7970,8,how)
		pass_time(.1)
		assert(g.foes.size()<=1,how)
	# Gifts of the champions.
	clean()
	var chief = put(7990,Foe.FALLEN,Vector3(0,0,-3))
	var before: int = chief.vital
	Ranks.crown(g,chief,[Ranks.ARMOUR,Ranks.SHIELDED])
	assert(chief.vital>before*2 and chief.title.ends_with("campione"))
	assert(near_(Ranks.guarded(g,chief,0),.45))
	chief.cracks = 3
	pass_time(.1)
	assert(Ranks.guarded(g,chief,0)==1.)
	put(7991,Foe.FALLEN,Vector3(2,0,-3))
	assert(near_(Ranks.guarded(g,chief,0),.35))
	clean()
	chief = put(7990,Foe.FALLEN,Vector3(0,0,-3))
	Ranks.crown(g,chief,[Ranks.CALLER,Ranks.FURY])
	g.remaining[7990] = chief.vital/2-1
	pass_time(.2)
	assert(g.foes.size()==3 and chief.hurry)
	pass_time(.5)
	assert(g.foes.size()==3)
	clean()
	# The six with a name: where they should be, worth more the first time.
	for n in l.NAMED.size():
		clean()
		l.rests.clear()
		var spot: Vector2 = l.LAIRS[n][0]
		var goal: Vector3 = g.land.terra.on(spot.x,spot.y)
		g.hero.position = g.land.walkable(goal,goal+Vector3(20,0,0))
		for i in 12:
			l.settle_camps(g)
		var key: int = l.base(l.PLAIN+n)
		assert(g.foes.has(key) and g.foes[key].title==l.NAMED[n][0] and g.foes[key].gifts==l.NAMED[n][1],l.NAMED[n][0])
		var fame: int = p.renown
		var foe = g.foes[key]
		g.foes.erase(key)
		g.remaining.erase(key)
		g.land.road.fell(g,key,foe)
		foe.actor.queue_free()
		assert(p.renown==fame+3 and l.beaten&(1<<n))
	assert(l.beaten==63)
	var kept := ConfigFile.new()
	l.store(kept)
	l.beaten = 0
	l.restore(kept)
	assert(l.beaten==63 and l.entries(g).any(func(e): return e.id=="Champions" and e.on))
	# Now and then a camp has a champion without a name, and only there.
	clean()
	var many := 0
	for i in 400:
		l.drawn.clear()
		var one = Foe.new(g.land,7010,Foe.WOLF,g.hero.position,1,1.)
		g.foes[7010] = one
		l.anoint(g,1,one)
		many += int(not one.gifts.is_empty())
		g.land.road.remove(g,7010)
	assert(many>25 and many<95,str(many))
	g.free()
	print("PASS champions")
	quit()
