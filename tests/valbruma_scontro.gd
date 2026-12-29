extends SceneTree

# Does it pay to understand a fight? The same hero meets the same enemies
# twice: once pressing whatever is ready, standing still, once reading what the
# screen says (the advice of the game and the marks on the ground).
# "-- --table" prints the measures; "--only=class", "--group=name", "--seeds=n".
const Guide = preload("res://combat_guide.gd")
const Vocations = preload("res://vocations.gd")
const T = preload("res://valbruma_terra.gd")
const Foe = preload("res://valbruma_foe.gd")
const STEP := 1./30.
const GROUPS := {
	"lupi":[Foe.PREY,Foe.PREY],
	"dogana":[Foe.HEAD,Foe.BLADE,Foe.SINGER],
	"vidone":[Foe.OFFICER],
	"voce":[Foe.ECHO],
}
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
	elif key in [KEY_8,KEY_9]:
		g.battle_bar.activate(key)
	elif key:
		g.action(key)

func fight(id: String,group: String,level: int,smart: bool,dice: int) -> Dictionary:
	var d = g.duel
	seed(dice*977+hash(group))
	g.close()
	g.cancel_motion()
	# After a defeat the spirit chooses to begin again.
	g.passage.interact(g,true)
	g.cancel_motion()
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	g.battle_bar.clear()
	g.path.renown = [0,2,5,10,17,26,38,54,72,94,120,150][level-1]
	g.path.choose(id)
	g.path.spec = Vocations.page(id).specs.keys()[0] if level>2 else ""
	g.path.branches = [0,0,0]
	var tier := 0
	while g.path.available()>0:
		var i: int = [0,0,0,2,0,2,0,2,2,2,1][tier]
		g.path.learn(i,g.path.branches[i])
		tier += 1
	g.refresh()
	g.craft.c.clear(true)
	g.craft.c.rng.seed = 7+dice
	g.arts.wounds.clear()
	g.health = 100
	g.echo = 0.
	g.parry_wait = 0.
	g.breath_wait = 0.
	d.energy = d.FULL
	d.gcd = 0.
	d.shell = 0.
	d.lessons = 4
	for key in [KEY_J,KEY_K,KEY_V,KEY_L,KEY_H,KEY_5,KEY_6,KEY_7]:
		d.seen[d.Lore.shown(g,key)] = true
	var v = g.viva
	v.next_event = 9999.
	v.clock.hour = 12.
	for one in v.ROLL:
		v.clock.rests[one[0]] = 9999.
	for c in range(5,11):
		for i in 9:
			g.lands.rests[7000+c*10+i] = 9999.
	g.hero.position = v.scene.at(T.CAMP+Vector2(-1,4))
	for one in v.pools:
		one[2].queue_free()
	v.pools.clear()
	v.camp = v.HELD
	v.flags.clear()
	var list: Array = GROUPS[group]
	for i in list.size():
		var foe = v.summon(g,10700+i,list[i],T.CAMP+Vector2(-1+i*2.4,-3.5))
		foe.alert = true
	var clock := 0.
	var lost := 0
	var falls := 0
	var had: int = g.health
	var keys := [KEY_J,KEY_K,KEY_V,KEY_5,KEY_6,KEY_7,KEY_H]
	while clock<150. and falls==0:
		if not g.foes.keys().any(func(k): return k>=10000 and k<11000):
			break
		var here: Vector3 = g.hero.position
		var f = g.battle_bar.current()
		if smart:
			# The singer first, then who has no shield up.
			var best := INF
			for foe in g.foes.values():
				var worth: float = foe.actor.position.distance_to(here)+(6. if foe.get("cover")!=null and foe.cover>0. else 0.)-(5. if foe.get("breed")==Foe.SINGER else 0.)
				if worth<best:
					best = worth
					f = foe
			g.battle_bar.selected = f.actor.get_instance_id()
		elif not f:
			for foe in g.foes.values():
				if not f or foe.actor.position.distance_to(here)<f.actor.position.distance_to(here):
					f = foe
			g.battle_bar.selected = f.actor.get_instance_id()
		var way := Vector3.ZERO
		var late: bool = smart and Guide.exposed(g,here) and (v.burning(here) or g.foes.values().any(func(x): return x.wind>0. and x.contains(here) and x.wind<x.duration*.72))
		if late:
			way = Guide.exit_vector(g)
			if way==Vector3.ZERO and v.burning(here):
				way = here-v.pools[0][0]
		elif f and f.actor.position.distance_to(here)>d.reach(g,f)-.3:
			way = f.actor.position-here
			if smart and Guide.exposed(g,here+way.normalized()*.5):
				way = Vector3.ZERO
		g.stick = Vector2(way.x,way.z).normalized().rotated(g.yaw) if way else Vector2.ZERO
		if d.casting.is_empty() and d.gcd<=0.:
			if smart:
				if d.advised:
					press(d.advised)
			elif int(clock*30.)%6==0:
				press(keys[randi()%keys.size()])
		g._physics_process(STEP)
		clock += STEP
		if g.panel:
			g.close()
		if g.health<had:
			lost += had-g.health
		had = g.health
		if g.passage.walking or g.hero.position.distance_to(here)>30. or g.spirit:
			falls += 1
	g.stick = Vector2.ZERO
	var left := 0.
	for key in g.foes:
		if key>=10700 and key<10710:
			left += g.remaining[key]/float(g.foes[key].vital)/list.size()
	return {"time":clock,"won":falls==0 and clock<150.,"lost":lost,"left":left}

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://valbruma-scontro-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.land.road.rehearse(g,"valbruma")
	g.duel.welcomed = true
	g.file = ""
	var table := "--table" in OS.get_cmdline_user_args()
	var bad := []
	var times := int(option("seeds","2"))
	for group in option("group","lupi,dogana,vidone,voce").split(","):
		var sum := {true:[0,0.,0],false:[0,0.,0]}
		var who := option("only","guerriero,mago,ladro,chierico").split(",")
		for id in who:
			for smart in [true] if "--reading" in OS.get_cmdline_user_args() else [false,true]:
				for n in times:
					var r := fight(id,group,int(option("level","5")),smart,n+1)
					sum[smart][0] += int(r.won)
					sum[smart][1] += r.time
					sum[smart][2] += r.lost
					if table:
						print("%-8s %-10s %-6s %s %5.1f s  vita persa %3d  resta %3d%%"%[group,id,"legge" if smart else "a caso","vinto" if r.won else "PERSO",r.time,r.lost,int(r.left*100.)])
					await process_frame
		var all: int = who.size()*times
		print("%s: chi legge vince %d su %d, %.0f s, vita persa %d; a caso %d su %d, %.0f s, %d"%[group,sum[true][0],all,sum[true][1]/all,sum[true][2]/all,sum[false][0],all,sum[false][1]/all,sum[false][2]/all])
		if sum[true][0]<all*.75:
			bad.append(group+": chi legge deve poter vincere")
		if sum[false][0]>=sum[true][0] and sum[false][2]<sum[true][2]*1.5:
			bad.append(group+": capire non conviene abbastanza")
	for b in bad:
		print("  - ",b)
	print("PASS valbruma_scontro" if bad.is_empty() else "FAILED valbruma_scontro %d"%bad.size())
	quit(0 if bad.is_empty() else 1)
