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
	# For those who go looking for it: two levels above, and not in the usual run.
	"rossa":[Foe.PREY,Foe.PREY,Foe.PREY],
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
	g.path.renown = 0
	g.path.feats = 0
	g.path.grow_to(level)
	g.path.choose(id)
	g.path.spec = Vocations.page(id).specs.keys()[0] if level>2 else ""
	g.path.branches = [0,0,0]
	var tier := 0
	while g.path.available()>0:
		var i: int = [0,0,0,2,0,2,0,2,2,2,1,1,1,1,1][tier]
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
		var foe = v.summon(g,(v.RED if group=="rossa" else 10700)+i,list[i],T.CAMP+Vector2(-1+i*2.4,-3.5))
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

# One rule at a time: what a mistake costs and what a right answer gives.
func rules() -> Array:
	var v = g.viva
	var bad := []
	fight("guerriero","vidone",5,true,1)
	# The pitch of that fight may still burn: only what follows counts.
	for one in v.pools:
		one[2].queue_free()
	v.pools.clear()
	for key in g.foes.keys():
		g.land.road.remove(g,key)
	var at: Vector3 = v.scene.at(T.CAMP)
	var say := func(ok: bool,text: String):
		if not ok:
			bad.append(text)
	# The shield: weak blows die on it and are answered, a burst breaks it.
	var blade = v.summon(g,10701,Foe.BLADE,T.CAMP+Vector2(0,-3))
	blade.raise()
	say.call(blade.cover>0. and blade.ward(g,{"duel":"heavy"},0)<.3,"lo scudo non ferma niente")
	blade.ward(g,{"duel":"heavy"},0)
	say.call(blade.reply,"chi insiste sullo scudo non riceve risposta")
	blade.lower()
	blade.rested = 0.
	blade.raise()
	say.call(blade.ward(g,{"duel":"heavy"},2)>1. and blade.root>2. and blade.cover<=0.,"due crepe non spezzano lo scudo")
	# The singer behind the blade, and what it does if nobody stops it.
	blade.root = 0.
	var singer = v.summon(g,10702,Foe.SINGER,T.CAMP+Vector2(0,-6))
	say.call(singer.ward(g,{},0)<.6,"la lama non protegge la voce")
	g.remaining[10701] = 20
	singer.finish(g)
	say.call(g.remaining[10701]>20,"il canto finito non cura nessuno")
	# The one in command, alone.
	var head = v.summon(g,10703,Foe.HEAD,T.CAMP+Vector2(3,-4))
	head.alert = true
	head.measure(g)
	say.call(not head.alone and blade.ward(g,{},0)<1.,"il caporale non protegge i suoi")
	for key in [10701,10702]:
		g.land.road.remove(g,key)
	head.measure(g)
	say.call(head.alone and head.ward(g,{},0)>1.2,"il caporale solo non è più esposto")
	g.land.road.remove(g,10703)
	# The officer: his three blows, the hammer left empty, the second half.
	var boss = v.summon(g,10700,Foe.OFFICER,T.CAMP+Vector2(0,-3))
	boss.alert = true
	var pages := []
	for i in 3:
		boss.weigh(at)
		pages.append([boss.page,boss.fan,boss.inner>0.,boss.duration])
	say.call(pages[0][1] and pages[2][2] and pages.all(func(p): return p[3]>=.8),"i tre colpi non si annunciano: %s"%[pages])
	say.call(boss.contains(boss.actor.position+Vector3(5,0,0)) and not boss.contains(boss.actor.position+Vector3(1,0,0)),"dentro il giro di catena non si è al sicuro")
	boss.page = 1
	boss.root = 0.
	boss.weigh(at)
	g.hero.position = v.scene.at(T.CAMP+Vector2(9,6))
	for i in 60:
		boss.tick(g,STEP)
		if boss.root>.5:
			break
	say.call(boss.root>2. and boss.ward(g,{},0)>1.5,"il maglio a vuoto non apre una finestra (%.1f)"%boss.root)
	say.call(boss.song[0]!="" and not boss.second,"manca la sentenza da interrompere")
	boss.root = 0.
	g.remaining[10700] = boss.vital/2-1
	boss.turnover(g)
	say.call(boss.second and v.pools.size()==2 and g.foes.has(10008) and v.burning(v.pools[0][0]),"manca la seconda fase")
	# Nobody reads the keys: far and unseen, a guard stays where it is.
	return bad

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
	bad += rules()
	for b in bad:
		print("  - ",b)
	print("PASS valbruma_scontro" if bad.is_empty() else "FAILED valbruma_scontro %d"%bad.size())
	quit(0 if bad.is_empty() else 1)
