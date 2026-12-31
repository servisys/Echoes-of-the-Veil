extends "res://tests/war_fights.gd"

# Are the classes different to play, once names, colours and effects are taken
# away? A careful bot fights with each; only what can be felt in the hands is
# written down: how often one presses, how long one stands casting or walks, how
# far away, who does the damage, what one pays, how one answers to the enemy.
#   -- --all --rows=0,2 --seeds=1,2,3     every fight becomes a line of numbers
#   -- --specs     the three ways of living of each class instead
# scripts/identity.py reads the lines of all the parts and compares them.
var m := {}
var spy
var keys := []
var life := {}
var place := Vector3.INF

class Spy extends "res://classes/base.gd":
	var by := {"arts":0.,"company":0.,"time":0.}
	var paid := 0.
	func wounded(c,_k,n,_tag):
		if c.dotting: by.time += n
		elif c.by and c.company(c.by): by.company += n
		else: by.arts += n

const NAMES := ["azioni","fuori_pausa","lancio","cammina","distanza","arma","compagnia","tempo","pagata","evitata","creature","segni","risposta","ripete","tasti","risorsa","scatto","bersagli","alle_spalle","attesa","sale_scende"]

func watch(f,way):
	var d = g.duel
	if not d.fighting:
		return
	var c = g.craft.c
	if not spy in c.rules:
		c.rules.append(spy)
	m.steps += 1.
	if not d.casting.is_empty():
		m.cast += 1.
	elif d.gcd<=0. and d.advised==0:
		m.idle += 1.
	if g.stick!=Vector2.ZERO:
		m.walk += 1.
	if f and is_instance_valid(f.actor):
		m.gap += f.actor.position.distance_to(g.hero.position)
		var to: Vector3 = (g.hero.position-f.actor.position).normalized()
		m.behind += float((-f.actor.basis.z.normalized()).dot(to)<-.1)
	if place!=Vector3.INF and place.distance_to(g.hero.position)>2.:
		m.jumps += 1.
	place = g.hero.position
	m.minions += c.minions.size()
	m.zones += c.zones.size()
	var part: float = d.amount(g)/maxf(1.,d.brim(g))
	m.res += part
	if absf(part-m.last)>.12:
		m.swings += 1.
		m.last = part
	for k in g.remaining:
		if life.has(k) and g.remaining[k]<life[k]:
			m.lost += life[k]-g.remaining[k]
			m.hit[k] = m.hit.get(k,0.)+life[k]-g.remaining[k]
	life = g.remaining.duplicate()

func pressed(key):
	var d = g.duel
	if not d.fighting:
		return
	keys.append(key)
	if d.gcd<=0. or d.pause_of(g,key)<=0. if d.rowed(g,key) else true:
		m.off += float(d.rowed(g,key) and d.pause_of(g,key)<=0.)
	if g.foes.values().any(func(f): return d.engaged(g,f) and (f.wind>0. and f.wind<1.2 or f.swing>0.)):
		m.answer += 1.

func line(id: String,row: int,seed_: String,spec: String):
	m = {"steps":0.,"cast":0.,"idle":0.,"walk":0.,"gap":0.,"behind":0.,"jumps":0.,"minions":0.,"zones":0.,"res":0.,"last":0.,"swings":0.,"lost":0.,"hit":{},"off":0.,"answer":0.}
	spy = Spy.new()
	keys = []
	life = {}
	place = Vector3.INF
	var bled: float = g.craft.c.deeds.get("sacrificio",0.) if g.craft.c else 0.
	var r := fight(id,int(option("level","12")),row,"attento")
	var n: float = maxf(1.,m.steps)
	var min_: float = n*STEP/60.
	var made := maxf(1.,keys.size())
	var same := 0.
	var kinds := {}
	for i in keys.size():
		kinds[keys[i]] = kinds.get(keys[i],0)+1
		if i and keys[i]==keys[i-1]:
			same += 1.
	var spread := 0.
	for k in kinds:
		spread -= kinds[k]/made*log(kinds[k]/made)
	var total: float = spy.by.arts+spy.by.company+spy.by.time
	var auto := maxf(0.,1.-total*g.duel.Kits.TUNE[id][0]*.9/maxf(1.,m.lost))
	var top := 0.
	for k in m.hit:
		top = maxf(top,m.hit[k])
	var paid: float = g.craft.c.deeds.get("sacrificio",0.)-bled
	var v := [made/min_/40.,m.off/made*2.,m.cast/n*1.5,m.walk/n*1.5,m.gap/n/14.,auto,spy.by.company/maxf(1.,total)*1.5,spy.by.time/maxf(1.,total)*1.5,paid/min_/60.,1.-r.hurt/min_/200.,m.minions/n/4.,m.zones/n/3.,m.answer/made,same/made*1.5,spread/2.3,m.res/n,m.jumps/min_/6.,1.-top/maxf(1.,m.lost),m.behind/n*1.5,m.idle/n*2.,m.swings/min_/40.]
	print("ID|%s|%s|%d|%s|%s|%.1f|%s"%[id,spec,row,seed_,"1" if r.won else "0",r.time," ".join(v.map(func(x): return "%.3f"%clampf(x,0.,1.5)))])

func run():
	g = preload("res://world.tscn").instantiate()
	g.file = "user://identity-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	g.land.road.rehearse(g,"tattica")
	g.file = ""
	g.welcome()
	yard = g.duel.yard
	var ids: Array = Array(option("only","guerriero,negromante,cartografo").split(",")) if not flag("all") else Vocations.ALL.keys()
	var part := option("part")
	if part:
		ids = ids.filter(func(id): return ids.find(id)%int(part.get_slice("/",1))==int(part.get_slice("/",0))-1)
	for id in ids:
		for s in option("seeds","1,2").split(","):
			for i in (3 if flag("specs") else 1):
				forced["spec"] = str(i)
				forced["seed"] = s
				for row in option("rows","0,2").split(","):
					line(id,int(row),s,str(i))
	g.free()
	print("PASS identity")
	quit()
