extends RefCounted

# What a hero can do besides blow, Echo, parry and dodge: two arts of the class
# and one of the origin. Everything here belongs to the solo game. Damage goes
# through world.resolve_contact, so bosses and rites keep their own rules.
const Foley = preload("res://foley.gd")
const Hearth = preload("res://hearth.gd")
const Husk = preload("res://husk.gd")
const Look = preload("res://champion.gd")
const Wolf = preload("res://wolf.gd")
enum {FIRST,SECOND,BLOOD}
enum {HUMAN,ELF,DWARF,BEAST,DEAD,ORC,GOBLIN,HILL,IRON,HALFELF,HALFORC,TROLL}
# caption, title, symbol, colour, reach of the target, seconds to come back, effect
const CLASS := [
	[["Fermezza","Fermezza","shield","ffb074",0.,12.,"Per 1,6 secondi nessun colpo ti ferisce, e chi ti sta addosso viene respinto."],
	 ["Carica","Carica dello scudo","run-fast","ff8a5a",12.,9.,"Ti lanci sul nemico fino a 12 metri: lo colpisci forte e lo stordisci."]],
	[["Gelo","Gelo","snowflake","98dcff",12.,12.,"Blocca il bersaglio per 2 secondi entro 12 metri. Eco torna 2 secondi prima."],
	 ["Fuoco","Globo di fuoco","flare","ff8a3a",18.,7.,"Scagli un globo che esplode fino a 18 metri e continua a bruciare."]],
	[["Agguato","Agguato","domino-mask","b58cff",10.,12.,"Sparisci e ricompari alle spalle del nemico. Per 3 secondi il prossimo colpo è una Risposta."],
	 ["Lame","Ventaglio di lame","knife","d5c2ff",9.,8.,"Lanci cinque pugnali davanti a te. Chi è colpito sanguina."]],
	[["Radici","Radici","tree","93d78b",6.,12.,"Radici dal terreno bloccano per 1,4 secondi chi è entro 6 metri."],
	 ["Lupo","Spirito del lupo","paw","9be8b0",16.,18.,"Un lupo spettrale combatte con te per 14 secondi."]],
	[["Grazia","Grazia","heart-plus","ffe08a",0.,12.,"Una luce ti restituisce 32 vita, anche in combattimento."],
	 ["Giudizio","Giudizio","white-balance-sunny","ffd45a",15.,10.,"Una colonna di luce cade sul nemico fino a 15 metri e lo stordisce."]],
	[["Sifone","Sifone","heart-pulse","cf92ff",10.,12.,"Strappi energia al nemico entro 10 metri. Recuperi 20 vita e 2 secondi di Eco."],
	 ["Ossa","Evoca ossa","skull-crossbones","8fffc0",16.,18.,"Un morto si alza e combatte per te 14 secondi. I suoi colpi ti curano."]]
]
const ORIGIN := [
	["Fiato","Secondo fiato","flash","ffd98a",0.,40.,"Recuperi 30 vita, ed Eco e le due abilità di classe tornano subito pronte."],
	["Luna","Passo lunare","star-crescent","a8c8ff",0.,30.,"Per 3 secondi diventi luce di luna: corri più veloce e nessun colpo ti tocca."],
	["Pietra","Pelle di pietra","anvil","e0b27a",0.,32.,"Per 7 secondi subisci meno della metà dei danni."],
	["Ululato","Ululato","paw","ff8a5a",0.,30.,"Il tuo grido paralizza i nemici entro 8 metri. Per 8 secondi colpisci più forte."],
	["Soglia","Fuochi della soglia","candle","5effd8",0.,36.,"Per 8 secondi fuochi freddi bruciano chi ti è vicino. Un colpo mortale ti lascia in piedi con 40 vita."],
	["Schianto","Schianto","axe-battle","d8c070",0.,30.,"Batti a terra con tutto il peso: chi è entro 4 metri è ferito, respinto e stordito."],
	["Pece","Bomba di pece","torch","ffb03a",14.,24.,"Lanci pece accesa fino a 14 metri: esplode, stordisce e continua a bruciare."],
	["Merenda","Seconda colazione","flower","ffd890",0.,34.,"C’è sempre qualcosa in tasca: in 8 secondi recuperi 50 vita, anche in combattimento."],
	["Marcia","Marcia di ferro","anvil","b8b4ac",0.,34.,"Per 8 secondi corri più veloce e subisci un terzo di danni in meno."],
	["Due vite","Sangue misto","feather","a8f0c0",0.,34.,"Recuperi 20 vita, Eco torna subito pronta e per 4 secondi corri più veloce."],
	["Rabbia","Rabbia antica","hammer","ff7a4a",0.,32.,"Per 8 secondi colpisci più forte, e tanto più quanto più sei ferito."],
	["Macigno","Macigno","bone","a8c0c8",14.,26.,"Strappi un masso da terra e lo scagli fino a 14 metri: ferisce e stordisce per 2 secondi."]
]
const LAST := [0.,3.,7.,8.,8.,0.,0.,8.,8.,4.,8.,0.]
const RUSH := 24.
const COMPANY := 14.
const MEND := 3.
var mend := 0.
# Seconds before the second art and the art of the origin come back.
var second := 0.
var blood := 0.
# Art of the origin at work.
var power := -1
var left := 0.
var beat := 0.
var coat: ShaderMaterial
# A leap towards an enemy: metres left, direction and whom it hits.
var leap := 0.
var way := Vector3.ZERO
var prey := 0
var bolts := []
var wounds := []
var ally := {}
var lights := []
var told := {}
# Which art the wounds of now come from, for the ranks and the talents.
var source := ""

func spec(g,slot: int) -> Array:
	if g.craft.owns(slot):
		return g.craft.plan(slot)
	if slot>BLOOD:
		return []
	var own: Array = g.duel.own_art(g,slot)
	return own if own else (ORIGIN[g.path.origin] if slot==BLOOD else CLASS[g.path.job][slot])

# What a page says of the arts of a class or of an origin.
static func tell(blood_: bool,i: int) -> String:
	var parts := []
	for plan in ([ORIGIN[i]] if blood_ else CLASS[i]):
		parts.append("%s: %s"%[plan[1],plan[6]])
	return "\n".join(parts)

func wait(g,slot: int) -> float:
	if g.craft.owns(slot):
		return g.craft.wait(slot)
	return [g.battle_bar.cooldown,second,blood][slot]

func full(g,slot: int) -> float:
	if g.craft.owns(slot):
		return g.craft.full(slot)
	var time: float = spec(g,slot)[5]
	return maxf(time*.4,time-g.craft.book.spared("art%d"%slot)) if g.craft.active and slot<2 else time

# What an art gives back, greater with its rank and with the care of the hero.
func grown(g,slot: int,n: float) -> float:
	return n*g.craft.book.grade(g.path,"art%d"%slot)*(1.+g.craft.book.share("care")) if g.craft.active else n

func rest(g,slot: int):
	match slot:
		FIRST: g.battle_bar.cooldown = full(g,slot)
		SECOND: second = full(g,slot)
		BLOOD: blood = full(g,slot)

# The key pressed. Nothing is spent when there is nobody to hit.
func use(g,slot: int):
	if g.ride.busy(g):
		return
	if wait(g,slot)>0. or g.roll>0. or leap>0. or g.path.job<0:
		return
	if g.duel.on and g.duel.barred(g,KEY_5+slot):
		return
	if spec(g,slot).is_empty():
		return
	var apt: String = g.duel.Lore.moment(g,KEY_5+slot) if g.duel.on else ""
	var plan := spec(g,slot)
	var owned: bool = g.craft.owns(slot)
	source = "" if owned or slot==BLOOD else "art%d"%slot
	var done: bool = g.craft.use(slot) if owned else [first,other,origin][slot].call(g,plan)
	source = ""
	if not done:
		return
	if not owned:
		rest(g,slot)
		g.craft.after(slot)
	else:
		g.impact.play(g.land,2+g.path.job)
	if g.duel.on:
		g.duel.craft(g,KEY_5+slot,apt)
	if leap<=0.:
		g.hero.look.play("Cast",.06,3.)
		g.hero.look.action = .55
	# The effect is explained the first times only.
	if g.duel.on:
		return
	told[plan[0]] = told.get(plan[0],0)+1
	if told[plan[0]]<=2:
		g.say(plan[1]+" • "+plan[6])

# --------------------------------------------------------------- the enemy

func key_of(g,f) -> int:
	var key = g.foes.find_key(f)
	return key if key!=null else 0

# The enemy in the ring, or the nearest one within reach, which takes the ring.
func aim(g,reach: float):
	var bar = g.battle_bar
	var chosen = bar.current()
	if chosen and g.near(chosen.actor.position,reach):
		return chosen
	var best = null
	var gap := reach
	for f in g.foes.values():
		var d: float = f.actor.position.distance_to(g.hero.position)
		if bar.valid(f) and d<=gap:
			best = f
			gap = d
	if best:
		bar.selected = best.actor.get_instance_id()
	else:
		g.say("Nessun nemico entro %d metri"%reach)
	return best

func around(g,at: Vector3,reach: float) -> Array:
	var keys := []
	for key in g.foes:
		var f = g.foes[key]
		if g.battle_bar.valid(f) and f.actor.position.distance_to(at)<=reach:
			keys.append(key)
	return keys

func face(g,f):
	var to: Vector3 = (f.actor.position-g.hero.position).slide(Vector3.UP)
	if to.length()>.05:
		g.align = false
		g.facing = to.normalized()
		g.turn_to(g.hero.position+g.facing)

func force(g) -> float:
	var base: float = g.path.damage(false,g.stage)+g.loot.bonus(g,"colpo")
	return base+maxf(0.,g.loot.bonus(g,"eco")*.5)+fury(g)

func fury(g) -> int:
	if power==HALFORC:
		return 6+int(clampf(100.-g.health,0.,100.)*.1)
	return 9 if power==BEAST else 0

# One wound. A wound from afar must not stop the hero in their stride.
func hit(g,key: int,amount: float,stun:=0.,far:=true,tag:="ferro"):
	var f = g.foes.get(key)
	if f==null or not is_instance_valid(f.actor):
		return
	var look = g.hero.look
	look.move = ""
	look.ending = ""
	var held: float = look.pause
	var wave := {"echo":false,"charged":true,"payload":{"ring":-1,"charm":0,"counter":false,"counter_bonus":0,"power":maxi(1,int(amount)),"vampire":false,"curse":0,
		"job":g.path.job,"pair":-1,"root":false,"secret":false,"hybrid":false,"charged":false,"finisher":false,"art":tag}}
	g.resolve_contact(wave,key,f.actor.position.distance_to(g.hero.position))
	if far:
		look.pause = held
	if stun>0. and g.foes.has(key):
		g.duel.daze(g,f,stun)

func bleed(key: int,amount: float,times: int,every: float,tint: Color,id:="lama"):
	wounds.append({"id":id,"key":key,"amount":amount,"times":times,"every":every,"wait":every,"tint":tint,"src":"open" if id=="rot" else "art1"})

# ----------------------------------------------------------------- light

func light(parent: Node3D,at: Vector3,size: Vector2,tint: Color,ray: bool,time: float):
	var glow: MeshInstance3D = preload("res://passage.gd").light(parent,at,size,tint,ray)
	lights.append({"node":glow,"left":time,"time":time,"size":glow.scale})

# The ground opens as under an Echo.
func ground(g,at: Vector3,radius: float,tint: Color):
	var floor_: MeshInstance3D = g.impact.ground(g.land,at,radius,tint,tint.lerp(Color.WHITE,.35))
	g.impact.cool(floor_,.1)

func bloom(g,at: Vector3,tint: Color,size:=1.):
	g.impact.sigils.burst(g.land,at,g.path.job,tint,size,false)
	g.impact.sparks(g.land,at,tint)

# ------------------------------------------------------------- the class

func first(g,plan: Array) -> bool:
	var tint := Color(plan[3])
	match g.path.job:
		0:
			g.guard = maxf(g.guard,1.6*g.craft.book.grade(g.path,"art0") if g.craft.active else 1.6)
			for key in around(g,g.hero.position,3.2):
				g.foes[key].stagger()
				g.heft.shove(g.foes[key].actor,g.hero.position.direction_to(g.foes[key].actor.position),.5)
			ground(g,g.hero.position,3.2,tint)
			Foley.play(g.land,"parry",-1.,.7)
			shine(g,tint)
		1:
			var f = aim(g,plan[4])
			if not f:
				return false
			face(g,f)
			f.root = maxf(f.root,2.)
			g.echo = maxf(0.,g.echo-2.)
			ground(g,f.actor.position,1.9,tint)
			bloom(g,f.actor.position,tint,1.5)
			g.heft.flash(f.actor,Color(tint,.4),1.4)
		2:
			g.riposte = 3.
			g.dash = 0.
			var f = aim(g,plan[4])
			g.counter_target = f.actor.get_instance_id() if f else 0
			g.heft.release(g.land,g.hero.position,tint,1.)
			if f:
				behind(g,f)
				g.heft.release(g.land,g.hero.position,tint,1.)
			Foley.play(g.land,"cloth",2.,.6)
		3:
			var caught := around(g,g.hero.position,plan[4])
			if caught.is_empty():
				g.say("Avvicinati entro 6 metri")
				return false
			ground(g,g.hero.position,plan[4],tint)
			for key in caught:
				var f = g.foes[key]
				f.root = maxf(f.root,1.4)
				bloom(g,f.actor.position,tint,1.35)
		4:
			if g.duel.on:
				if not g.duel.grace(g):
					return false
			elif g.health>=100:
				g.say("Vita già al massimo")
				return false
			else:
				g.heal(roundi(grown(g,0,32.)))
				light(g.hero,Vector3.UP*2.1,Vector2(1.7,4.4),tint,true,1.1)
			g.heft.release(g.land,g.hero.position,tint,1.)
		5:
			var f = aim(g,plan[4])
			if not f:
				return false
			face(g,f)
			g.echo = maxf(0.,g.echo-2.)
			g.heal(roundi(grown(g,0,20.)))
			g.heft.flash(f.actor,Color(tint,.6),.6)
			for i in 6:
				bolts.append({"kind":"soul","node":wisp(g,f.actor.position+Vector3.UP*1.2,tint,.42),"delay":i*.07,"key":0,"age":0.,"turn":i*1.9})
	g.impact.play(g.land,2+g.path.job)
	return true

# Out of sight, and back where the enemy does not look. Where a room has walls
# of its own the thief only crosses the floor.
func behind(g,f):
	var from: Vector3 = g.hero.position
	var line: Vector3 = (f.actor.position-from).slide(Vector3.UP)
	if line.length()<.3:
		return
	line = line.normalized()
	var goal: Vector3 = f.actor.position+line*clampf(1.5*f.actor.scale.x,1.4,2.2)
	if not g.descent.level and not g.archive.inside(g) and g.land.walkable(f.actor.position,goal).distance_to(goal)<.1:
		g.hero.position = Vector3(goal.x,from.y,goal.z)
	else:
		launch(g,f,34.)
		prey = 0
	face(g,f)

func launch(g,f,_speed: float):
	var line: Vector3 = (f.actor.position-g.hero.position).slide(Vector3.UP)
	way = line.normalized()
	leap = maxf(.01,line.length()-clampf(1.38*f.actor.scale.x,1.25,1.8))
	prey = f.actor.get_instance_id()

func other(g,plan: Array) -> bool:
	var tint := Color(plan[3])
	if g.duel.own_art(g,SECOND):
		return g.duel.heart.does_art()
	var f = aim(g,plan[4])
	if not f:
		return false
	face(g,f)
	match g.path.job:
		0:
			launch(g,f,RUSH)
			g.guard = maxf(g.guard,.6)
			shine(g,tint)
			Foley.play(g.land,"cloth",2.,.7)
		1:
			var ball := wisp(g,g.hero.position+Vector3.UP*1.5+g.facing*.8,tint,1.25)
			Hearth.flame(ball,Vector3(0,-.25,0),Vector2(.75,.8),Hearth.WARM,true)
			bolts.append({"kind":"fire","node":ball,"delay":0.,"key":key_of(g,f),"age":0.,"turn":0.})
			Foley.play(g.land,"echo",0.,.7)
		2:
			for i in 5:
				var blade := Node3D.new()
				g.land.add_child(blade)
				Look.Calling.put(blade,"Weapon2",tint)
				blade.position = g.hero.position+Vector3.UP*1.25
				var line: Vector3 = g.facing.rotated(Vector3.UP,(i-2)*.24)
				var trail := MeshInstance3D.new()
				trail.mesh = streak()
				trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				trail.position.y = -.55
				blade.add_child(trail)
				blade.basis = Basis(Vector3.UP,atan2(-line.x,-line.z))*Basis(Vector3.RIGHT,-PI/2.)
				bolts.append({"kind":"blade","node":blade,"delay":0.,"key":0,"age":0.,"turn":0.,"way":line})
			var caught := []
			for key in around(g,g.hero.position,plan[4]):
				var to: Vector3 = (g.foes[key].actor.position-g.hero.position).slide(Vector3.UP)
				if to.length()<1. or g.facing.dot(to.normalized())>.8:
					caught.append(key)
			for key in caught:
				var gap: float = g.foes[key].actor.position.distance_to(g.hero.position)
				wounds.append({"key":key,"amount":force(g)*.9,"times":1,"every":gap/20.,"wait":gap/20.,"tint":tint,"cut":true,"src":"art1"})
			Foley.play(g.land,"swing",0.,1.4)
		3,5: summon(g,g.path.job==3,tint)
		4:
			f.root = maxf(f.root,.5)
			light(g.land,f.actor.position+Vector3.UP*4.,Vector2(3.4,8.5),tint,true,1.1)
			wounds.append({"key":key_of(g,f),"amount":force(g)*2.1,"times":1,"every":.3,"wait":.3,"tint":tint,"sun":f.actor.position,"src":"art1"})
	g.impact.play(g.land,2+g.path.job)
	return true

func wisp(g,at: Vector3,tint: Color,size: float) -> Node3D:
	return preload("res://passage.gd").light(g.land,at,Vector2.ONE*size,tint,false)

# A wolf of light or a corpse, that fights until its time is over.
func summon(g,wolf: bool,tint: Color):
	dismiss()
	var body := Node3D.new()
	var at: Vector3 = g.hero.position+g.facing.rotated(Vector3.UP,1.2)*1.5
	var ghost := ghostly(tint)
	if wolf:
		g.land.add_child(body)
		var beast = Wolf.new()
		body.add_child(beast)
		beast.build(tint)
		beast.scale = Vector3.ONE*.62
		for part in beast.find_children("*","GeometryInstance3D",true,false):
			# One layer of the fur is enough for a body of light.
			if part is MultiMeshInstance3D:
				part.multimesh.visible_instance_count = 1
				part.material_override = ghost
				part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ally = {"body":body,"beast":beast}
	else:
		body.free()
		body = g.land.figure(at,"3a3634","8fffc0")
		body.look = Look.attach(body,"husk",Color(.62,.9,.74),"8fffc0")
		for part in body.look.find_children("*","MeshInstance3D",true,false):
			part.material_overlay = ghost
		ally = {"body":body}
	body.position = at
	ally.merge({"left":COMPANY,"wait":.5,"phase":0.,"strike":0.,"rise":.6})
	ground(g,at,1.6,tint)
	g.heft.release(g.land,at,tint,1.)
	if wolf:
		Foley.play(g.land,"howl",-5.,1.25)
	else:
		Foley.play(g.land,"fall",0.,.6)

# A light seen only by its edge, over whatever it covers.
static func ghostly(tint: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://ghost.gdshader")
	m.set_shader_parameter("tint",tint)
	return m

# The gleam a thrown blade leaves behind.
static func streak() -> Mesh:
	var line := CapsuleMesh.new()
	line.radius = .035
	line.height = 1.5
	line.radial_segments = 6
	line.rings = 1
	line.material = ghostly(Color("d5c2ff"))
	return line

func dismiss():
	if not ally.is_empty() and is_instance_valid(ally.body):
		ally.body.queue_free()
	ally = {}

func escort(g,dt: float):
	if ally.is_empty():
		return
	var body: Node3D = ally.body
	ally.left -= dt
	if ally.left<=0. or g.hero.position.distance_to(body.position)>30.:
		g.heft.release(g.land,body.position,Color(spec(g,SECOND)[3]),1.)
		dismiss()
		return
	ally.wait -= dt
	ally.strike = maxf(0.,ally.strike-dt)
	ally.rise = maxf(0.,ally.rise-dt)
	var wolf: bool = ally.has("beast")
	var prey_ = null
	var gap := 13.
	for f in g.foes.values():
		if g.battle_bar.valid(f):
			var d: float = f.actor.position.distance_to(g.hero.position)-(4. if f==g.battle_bar.current() else 0.)
			if d<gap:
				gap = d
				prey_ = f
	var goal: Vector3 = g.hero.position-g.facing.rotated(Vector3.UP,.8)*2.2
	var stop := .3
	if prey_:
		goal = prey_.actor.position
		stop = clampf(1.5*prey_.actor.scale.x,1.4,2.2)
	var line: Vector3 = (goal-body.position).slide(Vector3.UP)
	var before := body.position
	if line.length()>stop and ally.rise<=0.:
		body.position += line.normalized()*minf((8. if wolf else 5.6)*dt,line.length()-stop)
	body.position.y = g.hero.position.y
	if line.length()>.1:
		body.rotation.y = rotate_toward(body.rotation.y,atan2(-line.x,-line.z),dt*12.)
	if prey_ and ally.wait<=0. and line.length()<=stop+.35:
		ally.wait = 1. if wolf else 1.25
		ally.strike = .4
		Foley.at(g.land,body.position,"flesh" if wolf else "swing",-3.,1.1)
		hit(g,key_of(g,prey_),force(g)*(.5 if wolf else .55))
		if not wolf:
			g.heal(3)
	var moved := before.distance_to(body.position)
	if wolf:
		ally.phase += dt
		ally.beast.run(ally.phase,minf(1.,moved/maxf(dt,.001)/5.))
		ally.beast.position.z = -.7*sin(PI*ally.strike/.4)
		ally.beast.rotation.x = -.18*sin(PI*ally.strike/.4)
	else:
		body.look.follow(body,dt,moved,ally.strike,0.,0.,0.)
		body.look.position.y = -1.7*ally.rise/.6

# ------------------------------------------------------------ the origin

func origin(g,plan: Array) -> bool:
	var tint := Color(plan[3])
	var prey_ = aim(g,plan[4]) if plan[4]>0. else null
	if plan[4]>0. and not prey_:
		return false
	power = g.path.origin
	left = LAST[power]
	beat = 0.
	match power:
		HUMAN:
			g.heal(30)
			g.echo = 0.
			g.battle_bar.cooldown = 0.
			second = 0.
			g.craft.rested()
			shine(g,tint)
			power = -1
			light(g.hero,Vector3.UP*1.8,Vector2(1.3,3.6),tint,true,.8)
			Foley.play(g.land,"draw",0.,.9)
		ELF:
			g.guard = maxf(g.guard,left)
			g.heft.release(g.land,g.hero.position,tint,1.)
			Foley.play(g.land,"echo",0.,1.5)
		DWARF:
			ground(g,g.hero.position,2.6,tint)
			Foley.play(g.land,"blow_metal",2.,.55)
		BEAST:
			ground(g,g.hero.position,8.,tint)
			for key in around(g,g.hero.position,8.):
				g.foes[key].stagger()
				g.foes[key].root = maxf(g.foes[key].root,1.6)
				g.impact.sparks(g.land,g.foes[key].actor.position,tint)
			g.heft.kick(g.camera,.7,g.facing)
			Foley.play(g.land,"howl",3.,.95)
		DEAD:
			ground(g,g.hero.position,3.6,tint)
			for i in 5:
				lights.append({"node":preload("res://passage.gd").light(g.land,g.hero.position,Vector2(.42,.8),tint,false),"left":left,"time":left,"size":Vector3(.42,.8,.42),"orbit":TAU*i/5.})
			Foley.play(g.land,"bell",-6.,.7)
		ORC:
			power = -1
			ground(g,g.hero.position,4.,tint)
			g.heft.release(g.land,g.hero.position,tint,1.2)
			g.heft.kick(g.camera,.9,g.facing)
			Foley.play(g.land,"blow_metal",3.,.5)
			for key in around(g,g.hero.position,4.):
				var f = g.foes[key]
				g.impact.sparks(g.land,f.actor.position,tint)
				g.heft.shove(f.actor,g.hero.position.direction_to(f.actor.position),.8)
				hit(g,key,force(g)*1.1,1.6)
		GOBLIN:
			power = -1
			face(g,prey_)
			var at: Vector3 = prey_.actor.position
			ground(g,at,2.8,tint)
			g.heft.release(g.land,at,tint,1.3)
			g.heft.star(g.land,at+Vector3.UP,tint,3.6)
			g.heft.kick(g.camera,.5,g.facing)
			Foley.play(g.land,"fall",2.,.9)
			for key in around(g,at,2.8):
				var main: bool = g.foes[key]==prey_
				light(g.foes[key].actor,Vector3.UP*1.1,Vector2(.9,1.4),tint,false,3.6)
				bleed(key,force(g)*.22,5,.8,tint,"fuoco")
				hit(g,key,force(g)*(1.1 if main else .7),1. if main else .4)
		HILL:
			shine(g,tint)
			light(g.hero,Vector3.UP*1.4,Vector2(1.1,2.2),tint,true,.9)
			Foley.play(g.land,"draw",-2.,1.2)
		IRON:
			ground(g,g.hero.position,2.6,tint)
			Foley.play(g.land,"blow_metal",2.,.7)
		HALFELF:
			g.heal(20)
			g.echo = 0.
			shine(g,tint)
			light(g.hero,Vector3.UP*1.6,Vector2(1.2,2.8),tint,true,.8)
			Foley.play(g.land,"echo",-2.,1.3)
		HALFORC:
			ground(g,g.hero.position,3.,tint)
			g.heft.kick(g.camera,.6,g.facing)
			Foley.play(g.land,"howl",1.,.7)
		TROLL:
			power = -1
			face(g,prey_)
			var at: Vector3 = prey_.actor.position
			ground(g,at,2.4,tint)
			g.heft.release(g.land,at,tint,1.2)
			g.heft.kick(g.camera,1.,g.facing)
			Foley.play(g.land,"fall",4.,.55)
			g.impact.sparks(g.land,at,tint)
			for key in around(g,at,2.4):
				var main: bool = g.foes[key]==prey_
				hit(g,key,force(g)*(1.5 if main else .8),2. if main else .6)
	return true

# Less than half reaches a skin of stone.
func ward(damage: int) -> int:
	return maxi(1,int(damage*{DWARF:.4,IRON:.67}[power])) if power in [DWARF,IRON] else damage

# Small folk are not where the blow lands, one time in twelve.
static func missed(who: int) -> bool:
	return who==HILL and randf()<1./12.

# Whoever stands on the threshold falls once and gets up again.
func spare(g) -> bool:
	if power!=DEAD:
		return false
	g.health = 40
	g.guard = maxf(g.guard,1.)
	left = minf(left,.4)
	ground(g,g.hero.position,4.,Color(ORIGIN[DEAD][3]))
	g.heft.release(g.land,g.hero.position,Color(ORIGIN[DEAD][3]),1.2)
	g.say("Soglia • La morte ti rimanda indietro con 40 vita")
	return true

func speed() -> float:
	return {ELF:1.35,IRON:1.25,HALFELF:1.3}.get(power,1.)

# ------------------------------------------------------------------ time

func shine(g,tint: Color):
	g.heft.flash(g.hero,Color(tint,.6),.5)

func veil(g,on: bool):
	if on:
		if not coat:
			coat = ghostly(Color.WHITE)
		coat.set_shader_parameter("tint",Color(ORIGIN[power][3]).darkened(.35 if power!=ELF else 0.))
	elif not coat:
		return
	for mesh: MeshInstance3D in g.hero.look.find_children("*","MeshInstance3D",true,false):
		if on and mesh.material_overlay==null and mesh.layers and mesh.cast_shadow:
			mesh.material_overlay = coat
		elif not on and mesh.material_overlay==coat:
			mesh.material_overlay = null

# The step of the hero while a leap lasts, instead of the one they asked for.
func steer(velocity: Vector3,dt: float) -> Vector3:
	if leap<=0.:
		return velocity*speed()
	return way*minf(RUSH,leap/maxf(dt,.001))

func land_leap(g,moved: float,dt: float):
	if leap<=0.:
		return
	leap -= maxf(moved,RUSH*dt*.25)
	g.pace = 1.
	g.facing = way
	g.align = false
	if leap>.05 and moved>.02:
		return
	leap = 0.
	if not prey:
		return
	source = "art1"
	var tint := Color(CLASS[0][SECOND][3])
	var at: Vector3 = g.hero.position+way*1.2
	ground(g,at,2.8,tint)
	g.impact.sparks(g.land,at,tint)
	Foley.play(g.land,"blow_metal",3.,.7)
	g.heft.kick(g.camera,.8,way)
	var main := 0
	for key in around(g,at,3.4):
		var f = g.foes[key]
		if f.actor.get_instance_id()==prey:
			main = key
	for key in around(g,at,2.8):
		if key!=main:
			hit(g,key,force(g)*.7,.8,false)
	if main:
		hit(g,main,force(g)*1.5,1.3,false)
	source = ""
	prey = 0

func fly(g,dt: float):
	for i in range(bolts.size()-1,-1,-1):
		var b: Dictionary = bolts[i]
		var node: Node3D = b.node
		b.delay -= dt
		node.visible = b.delay<=0.
		if b.delay>0.:
			continue
		b.age += dt
		var over := false
		match b.kind:
			"blade":
				node.position += b.way*20.*dt
				over = b.age>.46
			"soul":
				var home: Vector3 = g.hero.position+Vector3.UP*1.2-node.position
				var side := home.cross(Vector3.UP).normalized()*sin(b.turn+b.age*7.)*2.6
				node.position += (home.normalized()*(5.+b.age*20.)+side)*dt
				over = home.length()<.5 or b.age>2.
			"fire":
				var f = g.foes.get(b.key)
				var to: Vector3 = (f.actor.position+Vector3.UP*1.2-node.position) if f and is_instance_valid(f.actor) else Vector3.ZERO
				if to.length()>.05:
					node.position += to.normalized()*minf(17.*dt,to.length())
				over = to.length()<.9 or b.age>2.5
				if over:
					explode(g,node.position-Vector3.UP*1.2,b.key)
		if over:
			node.queue_free()
			bolts.remove_at(i)

func explode(g,at: Vector3,main: int):
	var tint := Color(CLASS[1][SECOND][3])
	ground(g,at,3.2,tint)
	g.heft.release(g.land,at,tint,1.5)
	g.heft.star(g.land,at+Vector3.UP*1.2,tint,4.2)
	g.impact.sparks(g.land,at,tint)
	g.heft.kick(g.camera,.6,g.facing)
	Foley.play(g.land,"fall",2.,.7)
	for key in around(g,at,3.2):
		var there: Node3D = g.foes[key].actor
		light(there,Vector3.UP*1.1,Vector2(1.,1.5),tint,false,2.4)
		hit(g,key,force(g)*(1.9 if key==main else 1.1),.3 if key==main else 0.)
		bleed(key,force(g)*.2,3,.8,tint,"fuoco")

func tick(g,dt: float):
	second = maxf(0.,second-dt)
	blood = maxf(0.,blood-dt)
	source = "art1"
	# A troll closes its wounds while it walks.
	if g.path.origin==TROLL and g.health>0 and g.health<100:
		mend += dt
		if mend>=MEND:
			mend -= MEND
			g.heal(1)
	fly(g,dt)
	escort(g,dt)
	for i in range(wounds.size()-1,-1,-1):
		if i>=wounds.size():
			continue
		var w: Dictionary = wounds[i]
		w.wait -= dt
		if w.wait>0.:
			continue
		w.wait = w.every
		w.times -= 1
		source = w.get("src","art1")
		if w.times<=0:
			wounds.remove_at(i)
		if w.has("sun"):
			ground(g,w.sun,2.8,w.tint)
			g.heft.star(g.land,w.sun+Vector3.UP,w.tint,4.)
			g.heft.kick(g.camera,.6,g.facing)
			Foley.play(g.land,"bell",-4.,1.5)
			for key in around(g,w.sun,2.8):
				if key!=w.key:
					hit(g,key,w.amount*.4,.8)
			hit(g,w.key,w.amount,1.6)
			continue
		if not g.foes.has(w.key):
			wounds.erase(w)
			continue
		hit(g,w.key,w.amount)
		if w.has("cut"):
			bleed(w.key,force(g)*.2,4,.7,w.tint)
	source = ""
	for i in range(lights.size()-1,-1,-1):
		var l: Dictionary = lights[i]
		l.left -= dt
		if l.left<=0. or not is_instance_valid(l.node):
			if is_instance_valid(l.node):
				l.node.queue_free()
			lights.remove_at(i)
			continue
		var t: float = clampf(l.left/l.time,0.,1.)
		if l.has("orbit"):
			var a: float = l.orbit+(l.time-l.left)*2.4
			l.node.position = g.hero.position+Vector3(sin(a)*1.25,1.1+.25*sin(a*2.),cos(a)*1.25)
			l.node.scale = l.size*smoothstep(0.,.12,t)
		else:
			l.node.scale.x = l.size.x*smoothstep(0.,.55,t)
	if power>=0:
		left -= dt
		beat -= dt
		if beat<=0.:
			beat = .8
			if power==HILL and left>0.:
				g.heal(5)
			elif power!=HILL:
				veil(g,left>0.)
			if power==DEAD and left>0.:
				for key in around(g,g.hero.position,3.6):
					g.impact.sparks(g.land,g.foes[key].actor.position,Color(ORIGIN[DEAD][3]))
					hit(g,key,force(g)*.3)
		if left<=0.:
			veil(g,false)
			power = -1

# Death, a door or another character: nothing of all this goes along.
func clear(g):
	leap = 0.
	prey = 0
	left = 0.
	veil(g,false)
	power = -1
	dismiss()
	wounds.clear()
	for b in bolts:
		b.node.queue_free()
	bolts.clear()
	for l in lights:
		if is_instance_valid(l.node):
			l.node.queue_free()
	lights.clear()
