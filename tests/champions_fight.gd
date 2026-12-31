extends SceneTree

# How long the new enemies last, and what they cost, for a player who follows
# the advice on the screen and steps out of the marked ground.
# "-- --table" prints the measures, "--only=class", "--group=name" and "--level=n" choose.
const Guide = preload("res://combat_guide.gd")
const Vocations = preload("res://vocations.gd")
const Foe = preload("res://branco.gd")
const Ranks = preload("res://ranks.gd")
const STEP := 1./30.
const GROUPS := {
	"lupi":[Foe.WOLF,Foe.WOLF,Foe.WOLF],"caduti":[Foe.FALLEN,Foe.FALLEN,Foe.FALLEN],
	"strigi":[Foe.STRIGE,Foe.STRIGE],"cera":[Foe.WAX,Foe.WAX,Foe.WAX],
	"campione":[Foe.FALLEN,Foe.FALLEN],
	"morsonero":0,"decimatore":1,"calco":2,"brace":3,"civetta":4,"barcaiolo":5}
var g

func _initialize():
	run.call_deferred()

func option(name: String,usual:="") -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"+name+"="):
			return a.get_slice("=",1)
	return usual

func press(key: int):
	if key in [KEY_5,KEY_6,KEY_7]:
		g.battle_bar.activate(4+key-KEY_5)
	elif key in [KEY_8,KEY_9,KEY_5+5,KEY_5+6]:
		g.battle_bar.activate(key)
	elif key:
		g.action(key)

func fight(id: String,group: String,level: int) -> Dictionary:
	var d = g.duel
	var l = g.lands
	seed(hash(id+group+option("seed")))
	g.close()
	g.cancel_motion()
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	g.battle_bar.clear()
	# Nobody else comes: the road forgets its pauses after a defeat.
	for c in g.land.road.CAMPS.size():
		for i in 10:
			g.land.road.rests[1000+c*10+i] = 9999.
	g.path.renown = 0
	g.path.feats = 0
	g.path.grow_to(level)
	g.path.choose(id)
	g.path.spec = Vocations.page(id).specs.keys()[0] if level>2 else ""
	# As a character of that level is: talents, growth and the ranks a master sells.
	var Talents = g.CharacterSheet.Trade.Talents
	g.path.forget()
	g.path.skills = {}
	# "--without=talents,ranks,scores" leaves something out, to see what it is worth.
	var without := option("without").split(",")
	if not "talents" in without:
		Talents.plant(g.path)
	for slot in Talents.SKILLS:
		if Talents.highest(slot,level) and not "ranks" in without:
			g.path.skills[slot] = Talents.highest(slot,level)
	while not "scores" in without and (g.path.raise(Talents.trade(id).KEY) or g.path.raise(2)):
		pass
	g.refresh()
	g.craft.c.clear(true)
	g.craft.c.rng.seed = 7
	g.arts.wounds.clear()
	g.health = 100
	g.echo = 0.
	g.parry_wait = 0.
	d.energy = d.FULL
	d.gcd = 0.
	d.shell = 0.
	d.lessons = 4
	for key in [KEY_J,KEY_K,KEY_V,KEY_L,KEY_H,KEY_5,KEY_6,KEY_7]:
		d.seen[d.Lore.shown(g,key)] = true
	g.hero.position = g.land.terra.on(60,-118)
	var list = GROUPS[group]
	var first := 7990
	if list is int:
		first = l.base(l.PLAIN+list)
		list = l.LAIRS[list][1]
	for i in list.size():
		var foe = l.add(g,first+i,list[i],g.hero.position+Vector3(i*2.4-2.4,0,-9))
		if foe.rank<level:
			# Past the levels of this land: the same enemy in a harder one.
			foe.vital = int(foe.vital*Ranks.force(level)/Ranks.force(foe.rank))
			foe.harm = Foe.WOUND[list[i]]
			Ranks.weigh_in(g,foe,level)
			g.remaining[first+i] = foe.vital
		if i==0 and first!=7990:
			l.anoint(g,first/10-782+l.PLAIN,foe)
		elif i==0 and group=="campione":
			Ranks.crown(g,foe,[Ranks.ARMOUR])
		foe.alert = true
	var clock := 0.
	var lost := 0
	var falls := 0
	var had: int = g.health
	while clock<240. and falls==0:
		# Who lives around and never joined the fight does not count.
		if not standing(first):
			break
		var here: Vector3 = g.hero.position
		var f = g.battle_bar.current()
		if not f:
			for foe in g.foes.values():
				if not foe.alert and (foe.key<first or foe.key>=first+10):
					continue
				if not f or foe.actor.position.distance_to(here)<f.actor.position.distance_to(here):
					f = foe
			g.battle_bar.selected = f.actor.get_instance_id()
		var way := Vector3.ZERO
		# A person needs a moment to see the mark on the ground.
		var late: bool = Guide.exposed(g,here) and g.foes.values().any(func(x): return x.wind>0. and x.contains(here) and x.wind<x.duration*.72)
		if late:
			way = Guide.exit_vector(g)
		elif f and f.actor.position.distance_to(here)>d.reach(g,f)-.3:
			way = f.actor.position-here
			if Guide.exposed(g,here+way.normalized()*.5):
				way = Vector3.ZERO
		g.stick = Vector2(way.x,way.z).normalized().rotated(g.yaw) if way else Vector2.ZERO
		if d.casting.is_empty() and d.advised and d.gcd<=0.:
			press(d.advised)
		g._physics_process(STEP)
		clock += STEP
		if '--trace' in OS.get_cmdline_user_args() and int(clock*30.)%120==0:
			print('%.0f hp%d adv%d %s sel=%s '%[clock,g.health,d.advised,d.reason,f.title if f else ''],g.foes.values().map(func(x): return [x.title,x.key,g.remaining[x.key],x.vital,snappedf(x.actor.position.distance_to(here),.1),x.alert,x.held.keys(),x.gifts,x.aloft]))
		if g.panel:
			g.close()
		if g.health<had:
			lost += had-g.health
		had = g.health
		if g.passage.walking or g.hero.position.distance_to(here)>30.:
			falls += 1
	g.stick = Vector2.ZERO
	return {"time":clock,"won":not standing(first) and falls==0,"left":g.health,"lost":lost,"foes":g.foes.size()}

func standing(first: int) -> bool:
	return g.foes.values().any(func(x): return x.alert or x.key>=first and x.key<first+10)

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://champions-fight-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.duel.begin(g,null)
	g.land.road.rehearse(g,"campioni")
	g.duel.welcomed = true
	g.file = ""
	for c in g.lands.CAMPS.size()+g.lands.LAIRS.size():
		for i in 10:
			g.lands.rests[g.lands.base(c)+i] = 9999.
	var table := "--table" in OS.get_cmdline_user_args()
	var bad := []
	var who := option("only","guerriero,mago,ranger,chierico").split(",")
	for group in option("group","strigi,cera,calco,civetta").split(","):
		for id in who:
			# Those with a name are met at the lowest level of their land.
			var lair = GROUPS[group]
			var low := 12
			if lair is int:
				var at: Vector2 = g.lands.LAIRS[lair][0]
				low = Ranks.RANGES[g.lands.zone(Vector3(at.x,0,at.y))][0]
			var level := int(option("level",str(low)))
			var r := fight(id,group,level)
			if table:
				print("%-11s %-10s liv %2d  %s %5.1f s  vita %3d  persa %3d"%[group,id,level,"vinto" if r.won else "PERSO",r.time,r.left,r.lost])
			if not r.won or r.time<6. or r.time>240.:
				bad.append([group,id,r])
	for b in bad:
		print("FAIL ",b)
	# Not an assert: it would leave the game open.
	if bad:
		push_error("%d fights out of measure"%bad.size())
	g.free()
	if not bad:
		print("PASS champions_fight")
	quit()
