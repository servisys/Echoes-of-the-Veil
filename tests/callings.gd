extends SceneTree

# The classes inside the real world: every path of every class strikes, uses
# its three arts through the same buttons as a player, wounds real enemies and
# leaves nothing behind. Then saves, paths and evolutions on the character.
const Path = preload("res://path.gd")
const Vocations = Path.Vocations
const Evolutions = Path.Evolutions
var g

func _initialize():
	run.call_deferred()

func step(seconds: float,each: Callable=func(): return false):
	for i in int(seconds/.04):
		g._physics_process(.04)
		if each.call():
			return

func arena(id: String,spec: String,rise:=""):
	g.cancel_motion()
	g.battle_bar.clear()
	g.battle_bar.cooldown = 0.
	g.arts.second = 0.
	g.path.renown = 38
	g.path.choose(id)
	assert(g.path.follow(spec) and g.path.vocation==id and g.path.spec==spec)
	g.path.risen = Evolutions.ALL.keys()
	assert(g.path.evolve(rise))
	g.craft.sync(g)
	g.craft.c.clear(true)
	g.craft.c.pool = 0.
	g.health = 80
	g.strike = 0.
	g.rest_left = 0.
	g.hero.position = Vector3(0,0,-6)
	g.facing = Vector3.FORWARD
	for key in g.foes:
		g.foes[key].root = 60.
		g.foes[key].wind = 0.
		g.remaining[key] = 4000
		g.foes[key].actor.position = Vector3(0,0,-8.2) if key==-5 else Vector3(-1.6,0,-9)

func total() -> int:
	return g.remaining[-5]+g.remaining[-16]

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://callings-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	g.interact()
	for key in g.foes.keys():
		if key not in [-5,-16]:
			g.foes[key].actor.queue_free()
			g.foes.erase(key)
			g.remaining.erase(key)
	assert(not g.craft.active,"nobody created yet: the rules sleep")
	step(.2)
	for id in Vocations.ALL:
		for spec in Vocations.page(id).specs:
			arena(id,spec)
			var c = g.craft.c
			var before := total()
			for slot in [0,1,3]:
				assert(g.arts.spec(g,slot).size()==7)
			var used := {}
			var i := [0]
			step(9.,func():
				i[0] += 1
				g.health = maxi(g.health,60)
				if i[0]%8==0:
					var n: int = c.advise()
					if n<0 or i[0]>100:
						n = [0,1,2][i[0]/8%3]
					if i[0]>100:
						g.hero.position = Vector3(0,0,-6)
						g.facing = Vector3.FORWARD
						c.pool = maxf(c.pool,c.cap*.5)
					var slot: int = {0:0,1:1,2:3}[n]
					var ready: float = g.arts.wait(g,slot)
					g.arts.use(g,slot)
					if g.arts.wait(g,slot)>ready or c.window[n]>0.:
						used[n] = true
				elif i[0]%8==4:
					g.attack(false)
				return used.size()==3 and i[0]>90)
			assert(used.size()==3,"%s/%s used %s"%[id,spec,used.keys()])
			assert(total()<before-60,"%s/%s wounds"%[id,spec])
			assert(g.health>0 and g.hero.position.is_finite())
			g.cancel_motion()
			assert(g.craft.view.bodies.is_empty() and g.craft.view.floors.is_empty() and g.craft.view.flying.is_empty(),"nothing left by "+spec)
	for id in Evolutions.ALL:
		arena("barbaro","berserker",id)
		g.path.deeds.clear()
		g.health = 60
		var before := total()
		if id=="echi":
			g.arts.use(g,0)
		step(.6)
		g.battle_bar.activate(KEY_9)
		assert(g.craft.c.wait[3]>0. or g.craft.c.window[3]>0.,"art of "+id)
		step(3.,func():
			if g.strike<=0.: g.attack(false)
			return false)
		assert(total()<before and g.path.title()==Evolutions.page(id).name)
		g.cancel_motion()
	# A save keeps all of it, and one from before the classes finds its own.
	g.path.lore = {"arcana":45.,"morte":3.}
	g.path.study = []
	assert(g.path.examine("arcana") and g.path.examine("morte"))
	var copy := Path.new()
	copy.restore(g.snapshot(),0)
	assert(copy.vocation=="barbaro" and copy.spec=="berserker" and copy.rise==g.path.rise and copy.risen.size()==15 and copy.study==["arcana","morte"] and copy.rank_of("arcana")==2)
	for job in 6:
		var old := ConfigFile.new()
		old.set_value("path","job",job)
		old.set_value("path","renown",12)
		old.set_value("path","hybrid",true)
		old.set_value("path","taught",true)
		copy = Path.new()
		copy.restore(old,4)
		assert(copy.vocation==Vocations.TRUNKS[job] and copy.job==job and copy.hybrid)
		assert(copy.rise==(Evolutions.HYBRID[job] if job<4 else "") and copy.title()==Path.HYBRIDS[job])
	g.free()
	print("PASS callings")
	quit()
