extends SceneTree

# Does it pay to understand a fight, in every living land made of data? The same hero meets the same enemies
# twice: once pressing whatever is ready, standing still, once reading what the
# screen says (the advice of the game and the marks on the ground).
# "-- --table" prints the measures; "--only=class", "--group=name", "--seeds=n".
const Guide = preload("res://combat_guide.gd")
const Vocations = preload("res://vocations.gd")
const Foe = preload("res://valbruma_foe.gd")
const STEP := 1./30.
# Who to face: numbers of the table ROLL of the land.
const GROUPS := {
	"borgo":{"capo":[0],"presidio":[1,2,3],"lupi":[100,101]},
	"mare":{"capo":[0],"presidio":[1,2,3],"scafi":[120,121]},
	"secca":{"capo":[0],"presidio":[1,2,3],"pozze":[120,121]},
	"fondo":{"capo":[0],"presidio":[1,2,3],"scavati":[120,121]},
	"citta":{"capo":[0],"presidio":[1,2,3],"cera":[120,121]},
	"cielo":{"capo":[0],"presidio":[1,2,3],"vuoti":[120,121]},
	"isola":{"capo":[0],"presidio":[1,2,3],"fondo":[120,121]},
	"delta":{"capo":[0],"presidio":[1,2,3],"canneto":[100,101]},
	"colli":{"capo":[0],"presidio":[1,2,3],"filari":[130,131]},
	"pineta":{"capo":[0],"presidio":[1,2,3],"resina":[130,131]},
	"campi":{"capo":[0],"presidio":[1,2,3],"stoppie":[120,121]},
	"selva":{"capo":[0],"presidio":[1,2,3],"radici":[140,141]},
	"piana":{"capo":[0],"presidio":[1,2,3],"campo":[120,121,122]},
	"cenere":{"capo":[0],"fornaciai":[1,2,3],"sepolti":[120,121],"branco":[100,101]},
	"monte":{"capo":[0],"presidio":[1,2,3],"branco":[130,131]},
	"nevi":{"capo":[0],"presidio":[1,2,3],"canne":[160,161]},
	"alba":{"capo":[0],"presidio":[1,2,3],"lupi":[150,151]},
	"palude":{"capo":[0],"presidio":[1,2,3],"giunchi":[120,121,122]},
	"arcipelago":{"capo":[0],"presidio":[1,2,3],"facce":[140,141,142]},
	"largo":{"capo":[0],"presidio":[1,2,3],"navi":[140,141,142]},
	"sale":{"capo":[0],"presidio":[1,2,3],"branco":[100,101]},
}
var g
var life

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
	g.CharacterSheet.Trade.Talents.plant(g.path)
	g.refresh()
	g.craft.c.clear(true)
	g.craft.c.rng.seed = 7+dice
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
	var v = life
	v.next_event = 9999.
	v.clock.hour = 12.
	for one in v.ROLL:
		v.clock.rests[v.first+one[0]] = 9999.
	for c in g.lands.CAMPS.size()+g.lands.LAIRS.size():
		for i in 9:
			g.lands.rests[g.lands.base(c)+i] = 9999.
	var middle: Vector2 = v.FORT.at
	g.hero.position = v.at(middle+Vector2(-1,4))
	v.rain = 0.
	v.queue.clear()
	for one in v.pools:
		one[2].queue_free()
	v.pools.clear()
	v.camp = v.HELD
	v.flags.clear()
	var tale := group.trim_prefix("storia:") if group.begins_with("storia:") else ""
	var list: Array = GROUPS[life.id][group] if not tale else []
	if tale:
		# Who leads a great story, in the place and with the company it has there.
		var s: Dictionary = v.tales.TALES[tale].steps.filter(func(x): return x.has("boss"))[0]
		middle = s.get("from",s.at)
		g.hero.position = v.at(middle+Vector2(-1,7.5))
		v.tales.stage[tale] = v.tales.TALES[tale].steps.find(s)+1
		list = s.fight[-1]
		v.tales.fresh()
		v.tales.wave[tale] = s.fight.size()
		v.tales.bring(g,tale,list,middle)
	for i in 0 if tale else list.size():
		var one: Array = v.ROLL.filter(func(o): return o[0]==list[i])[0]
		var foe = v.summon(g,v.first+(0 if i==0 and group=="capo" else 700+i),one[1],middle+Vector2(-1+i*2.4,-3.5),{"name":one[6],"body":one[7] if one.size()>7 else -1})
		foe.alert = true
	var clock := 0.
	var lost := 0
	var falls := 0
	var had: int = g.health
	var keys := [KEY_J,KEY_K,KEY_V,KEY_5,KEY_6,KEY_7,KEY_H]
	while clock<150. and falls==0:
		if not g.foes.keys().any(func(k): return k>=life.first and k<life.first+1000):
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
				way = here-v.pools.filter(func(o): return here.distance_to(o[0])<2.4)[0][0]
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
		if key>=life.first and key<life.first+1000:
			left += g.remaining[key]/float(g.foes[key].vital)/list.size()
	return {"time":clock,"won":falls==0 and clock<150.,"lost":lost,"left":left}

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://contrade-scontro-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	var id_ := option("land","cenere")
	g.land.road.rehearse(g,id_+"viva")
	g.refresh()
	g.duel.welcomed = true
	g.file = ""
	life = g.vite.called(id_)
	var table := "--table" in OS.get_cmdline_user_args()
	var bad := []
	var times := int(option("seeds","2"))
	var all_: Array = GROUPS[id_].keys()
	for t in life.tales.TALES:
		if life.tales.TALES[t].has("level"):
			all_.append("storia:"+t)
	for group in option("group",",".join(all_)).split(","):
		var sum := {true:[0,0.,0],false:[0,0.,0]}
		var who := option("only","guerriero,mago,ladro,chierico").split(",")
		for id in who:
			for smart in [false,true]:
				for n in times:
					var lv: int = life.tales.TALES[group.trim_prefix("storia:")].level if group.begins_with("storia:") else 0
					var r := fight(id,group,lv if lv else int(option("level",str(g.land.road.READY.get(id_+"viva",g.land.road.READY.get(id_,8))))),smart,n+1)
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
		if (group=="capo" or group.begins_with("storia:")) and sum[false][0]>=sum[true][0] and sum[false][2]<sum[true][2]*1.5:
			bad.append(group+": capire non conviene abbastanza")
	for b in bad:
		print("  - ",b)
	print("PASS contrade_scontro" if bad.is_empty() else "FAILED contrade_scontro %d"%bad.size())
	quit(0 if bad.is_empty() else 1)
