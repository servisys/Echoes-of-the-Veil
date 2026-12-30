extends SceneTree

# The masters of the settlements: each stands where one can walk to, teaches
# only the family of the class, asks for crowns and a level, and what is learnt
# is worth more in a fight, has a key of its own and survives a save.
const STEP := 1./30.
var g

func _initialize():
	run.call_deferred()

func press(slot: String) -> bool:
	return g.CharacterSheet.Folio.use(g,"Learn_"+slot)

func run():
	seed(5)
	g = preload("res://world.tscn").instantiate()
	g.file = "user://masters-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var m = g.masters
	var p = g.path
	# The road beyond the abbey is open once its bell has been answered.
	g.land.north_limit = -195.
	g.land.south_limit = 181.
	var used := {}
	for school in m.SCHOOLS:
		assert(school[2].size()==4)
		for row in school[2]:
			assert(not used.has(row[2]))
			used[row[2]] = true
			g.hero.position = m.at(g,row)
			for way in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
				var spot: Vector3 = m.at(g,row)
				assert(g.land.walkable(spot,spot+way).slide(Vector3.UP).distance_to((spot+way).slide(Vector3.UP))<.1,"%s: %s"%[row[2],way])
			for other in school[2]:
				assert(other==row or other[0].distance_to(row[0])>2.)
			# Nobody stands where another word is wanted from the same key.
			for chest in g.land.CHESTS:
				assert(Vector2(chest.x,chest.z).distance_to(row[0])>m.REACH+2.5)
			for site in g.satchel.SITES:
				assert(Vector2(site.x,site.z).distance_to(row[0])>3.)
	# Beside a neighbour of a living village the key does what the screen says.
	p.choose("mago")
	var met := 0
	for hour in [0.,4.,8.,12.,16.,20.]:
		g.vite.sleep(g,hour)
		for school in m.SCHOOLS:
			for row in school[2]:
				var spot: Vector3 = m.at(g,row)
				g.hero.position = spot
				for i in 40:
					g.vite.tick(g,.5)
				assert(m.verb(g)=="Impara" and g.vite.verb(g)=="",row[2])
				for turn in 8:
					g.hero.position = spot+Vector3.RIGHT.rotated(Vector3.UP,turn*PI/4.)*2.
					assert(not (m.verb(g) and g.vite.verb(g)),row[2])
					met += 1 if g.vite.verb(g) else 0
	assert(met>0)
	p.renown = 0
	g.refresh()
	g.hero.position = m.at(g,m.SCHOOLS[0][2][0])
	g.interact()
	assert(g.panel and g.panel.find_child("Master",true,false) and not press("open"))
	# The right master, but too early.
	g.hero.position = m.at(g,m.SCHOOLS[0][2][2])
	g.interact()
	assert(g.panel.find_child("Learn_open",true,false) and not press("open"))
	p.renown = 20
	g.refresh()
	g.satchel.coins = 70
	g.close()
	g.interact()
	assert(p.level()==6 and press("open") and p.rank("open")==2 and g.satchel.coins==10)
	assert(not press("burst") and p.rank("burst")==1)
	# A new spell: a key, a price in energy, an effect.
	p.grow_to(12)
	g.satchel.coins = 500
	g.close()
	g.interact()
	assert(press("new0") and p.rank("new0")==1)
	assert(not press("new1"))
	assert(g.satchel.coins==380)
	var again = g.Path.new()
	var data := ConfigFile.new()
	p.store(data)
	again.restore(data,0)
	assert(again.rank("new0")==1 and again.rank("open")==2)
	g.close()
	g.refresh()
	assert(g.craft.offers(5) and not g.craft.offers(6) and g.arts.spec(g,5)[1]==g.CharacterSheet.Trade.Talents.Spells.plan("mago",0).title)
	# A higher rank wounds more.
	g.duel.begin(g,null)
	g.duel.lessons = 4
	g.duel.welcomed = true
	g.hero.position = g.land.terra.on(60,-118)
	var foe = g.lands.add(g,7990,g.lands.Foe.FALLEN if g.lands.get("Foe") else 0,g.hero.position+Vector3(0,0,-4))
	var Dice = g.Dice
	p.skills = {}
	g.refresh()
	var one: float = Dice.deal(g,foe,{"duel":"echo"},1)
	p.skills = {"burst":6}
	assert(is_equal_approx(Dice.deal(g,foe,{"duel":"echo"},1)/one,1.35))
	# Every spell of every class can be cast, and does something.
	for id in g.CharacterSheet.Trade.Vocations.ALL:
		p.choose(id)
		p.skills = {"new0":1,"new1":1}
		p.grow_to(40)
		g.refresh()
		g.craft.sync(g)
		for i in 2:
			g.close()
			g.health = 60
			g.duel.energy = 100.
			g.duel.gcd = 0.
			g.craft.c.pool = g.craft.c.cap
			g.battle_bar.selected = foe.actor.get_instance_id()
			g.remaining[7990] = 9000
			foe.root = 0.
			var before: Array = [g.health,g.remaining[7990],g.craft.c.shield,g.craft.c.buffs.size(),g.craft.c.zones.size(),g.craft.c.minions.size(),foe.root,g.craft.c.dots.size(),g.hero.position]
			g.battle_bar.activate(KEY_5+5+i)
			if g.arts.wait(g,5+i)<=0. or g.arts.wounds.size()>40:
				push_error("%s %d not cast"%[id,i])
			for n in 70:
				g.health = maxi(g.health,40)
				g._physics_process(STEP)
			var after: Array = [g.health,g.remaining.get(7990,0),g.craft.c.shield,g.craft.c.buffs.size(),g.craft.c.zones.size(),g.craft.c.minions.size(),foe.root,g.craft.c.dots.size(),g.hero.position]
			if before==after:
				push_error("%s %d did nothing"%[id,i])
	print("PASS masters")
	quit()
