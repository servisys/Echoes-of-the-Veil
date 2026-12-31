extends SceneTree

# Every path of every class against the Giurato of the slow fight, played as
# the advice on the screen says. Each must win in a reasonable time, use its
# own arts and never be told to press something that does nothing.
# Alone it fights with one path for each class; "-- --all" takes the sixty-three,
# "--part=1/4" a share of them, "--table" prints the measures, "--rise" fights with the evolutions, "--only=id" one class.
# "--level=40" fights as a character of that level with all its talents, ranks and
# spells, "--bare" the same without them: the difference is what they are worth.
const Guide = preload("res://combat_guide.gd")
const Vocations = preload("res://vocations.gd")
const Evolutions = preload("res://evolutions.gd")
const STEP := 1./30.
class Grown extends "res://path.gd":
	var forced := 1
	func level() -> int: return forced
	func progress() -> String: return "Liv. %d"%forced

var g
var table := false

func _initialize():
	run.call_deferred()

func option(name: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--"+name):
			return a.get_slice("=",1)
	return ""

func press(key: int):
	if key in [KEY_5,KEY_6,KEY_7]:
		g.battle_bar.activate(4+key-KEY_5)
	elif key in [KEY_8,KEY_9,KEY_5+5,KEY_5+6]:
		g.battle_bar.activate(key)
	elif key:
		g.action(key)

# Plays the last pack of the trial. Returns seconds, falls, uses and duds.
func fight(id: String,spec: String,rise:="") -> Dictionary:
	var d = g.duel
	seed(hash(id+spec+rise))
	g.close()
	g.path.renown = 30
	g.path.choose(id)
	g.path.spec = spec
	g.path.risen = Evolutions.ALL.keys()
	g.path.evolve(rise)
	grow()
	g.refresh()
	g.craft.c.clear(true)
	g.craft.c.rng.seed = 7
	bare()
	g.arts.wounds.clear()
	g.arts.ally = {}
	d.restart(g,3)
	d.lessons = 4
	d.falls = 0
	d.clock = 0.
	for step in [[KEY_J,KEY_K,KEY_V,KEY_L,KEY_H,KEY_5,KEY_6,KEY_7]]:
		for key in step:
			d.seen[d.Lore.shown(g,key)] = true
	var used := {}
	var duds := {}
	var clock := 0.
	var lowest := 100
	var stuck := 0.
	while clock<130. and d.falls==0 and d.beaten.size()<4:
		if option("level"):
			# Enemies as tough as those of that level, or a fight would be over
			# before anything of what is measured comes into play.
			for foe in g.foes.values():
				if not foe.has_meta("heavy"):
					foe.set_meta("heavy",true)
					var more: float = g.Ranks.veteran(g.path.level())
					foe.vital = int(foe.vital*more)
					g.remaining[foe.key] = int(g.remaining[foe.key]*more)
		var f = g.battle_bar.current()
		var here: Vector3 = g.hero.position
		var way := Vector3.ZERO
		if not d.fighting:
			way = d.target(g)-here
		elif Guide.exposed(g,here):
			way = Guide.exit_vector(g)
		elif f and f.actor.position.distance_to(here)>d.reach(g,f)-.3:
			way = f.actor.position-here
			if Guide.exposed(g,here+way.normalized()*.5):
				way = Vector3.ZERO
		g.stick = Vector2(way.x,way.z).normalized().rotated(g.yaw) if way else Vector2.ZERO
		if d.fighting and d.casting.is_empty() and d.advised and d.gcd<=0.:
			for key in [KEY_5,KEY_6,KEY_7]:
				d.seen[d.Lore.shown(g,key)] = true
			var key: int = d.advised
			var name: String = d.label(g,key)
			var before := [d.energy,d.gcd,g.parry_wait,g.dash,g.satchel.wait,g.arts.wait(g,key-KEY_5) if key in d.Lore.CRAFTS else 0.]
			var own: bool = key in d.Lore.CRAFTS
			press(key)
			if own and before==[d.energy,d.gcd,g.parry_wait,g.dash,g.satchel.wait,g.arts.wait(g,key-KEY_5)] and g.strike<=0. and g.roll<=0.:
				duds[name] = duds.get(name,0)+1
			else:
				used[name] = used.get(name,0)+1
		g._physics_process(STEP)
		clock += STEP
		lowest = mini(lowest,g.health)
		if '--trace' in OS.get_cmdline_user_args() and int(clock*30)%30==0 and f:
			print('%.0f cr%d root%.1f en%.0f echo%.1f pw%.1f adv%d %s hp%d gap%.1f life%.0f sing%s post%.1f al%s st%.2f %s %s'%[clock,f.cracks,f.root,d.energy,g.echo,g.parry_wait,d.advised,d.reason,g.health,f.actor.position.distance_to(here),d.life(g,f),f.singing(),f.actor.position.distance_to(f.post),f.alert,g.strike,here,f.post])
	g.stick = Vector2.ZERO
	return {"time":d.clock,"won":d.beaten.size()==4,"left":g.health,"lowest":lowest,"used":used,"duds":duds}

func bare():
	if "--bare" in OS.get_cmdline_user_args():
		var book = g.craft.book
		for list in [book.sum,book.vs,book.whens,book.guards,book.moments]:
			list.clear()

func grow():
	if not option("level"):
		return
	var Talents = g.CharacterSheet.Trade.Talents
	g.path.forget()
	g.path.skills = {}
	if not "--bare" in OS.get_cmdline_user_args():
		Talents.plant(g.path)
		for slot in Talents.SKILLS:
			if Talents.highest(slot,g.path.level()):
				g.path.skills[slot] = Talents.highest(slot,g.path.level())
		var key: int = Talents.trade(g.path.vocation).KEY
		while g.path.raise(key) or g.path.raise(2):
			pass

func run():
	table = "--table" in OS.get_cmdline_user_args()
	# The fight of before the tactical one, still there by choice: see war.gd.
	load("res://duel.gd").style = "classico"
	g = preload("res://world.tscn").instantiate()
	g.file = "user://duel-classes-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.land.road.rehearse(g,"scontro")
	g.file = ""
	g.welcome()
	if option("level"):
		var grown := Grown.new()
		for word in ["origin","job","curse","renown","vocation","spec","owned","worn"]:
			grown.set(word,g.path.get(word))
		grown.forced = int(option("level"))
		g.path = grown
	var list := []
	for id in Vocations.ALL:
		if "--rise" in OS.get_cmdline_user_args():
			break
		for spec in Vocations.page(id).specs:
			list.append([id,spec,""])
	if not ("--all" in OS.get_cmdline_user_args() or option("only") or list.is_empty()):
		list = range(21).map(func(n): return list[n*3+n%3])
	if list.is_empty():
		var i := 0
		for rise in Evolutions.ALL:
			for n in 2:
				var id: String = Vocations.ALL.keys()[(i*5+n*7)%21]
				list.append([id,Vocations.page(id).specs.keys()[i%3],rise])
			i += 1
	var only := option("only")
	if only:
		list = list.filter(func(row): return row[0]==only or row[2]==only)
	var part := option("part")
	if part:
		list = list.filter(func(row): return list.find(row)%int(part.get_slice("/",1))==int(part.get_slice("/",0))-1)
	var bad := []
	for row in list:
		var r := fight(row[0],row[1],row[2])
		if table:
			print("%-12s %-13s %-12s %s %5.1f s  vita %3d min %3d  %s%s"%[row[0],row[1],row[2],"vinto" if r.won else "PERSO",r.time,r.left,r.lowest,str(r.used).replace("\"",""),"  A VUOTO "+str(r.duds) if r.duds else ""])
		var own := 0
		for key in g.duel.Lore.CRAFTS:
			var spec: Array = g.arts.spec(g,key-KEY_5)
			own += int(not spec.is_empty() and r.used.has(spec[1]))
		var many := 0
		for n in r.duds.values():
			many += n
		if not r.won or r.time<25. or r.time>130. or own<2 or many>4:
			bad.append([row,r])
	for b in bad:
		print("FAIL ",b)
	# Not an assert: it would leave the game open.
	if bad:
		push_error("%d fights out of measure"%bad.size())
	g.free()
	if bad.is_empty():
		print("PASS duel_classes")
	quit()
