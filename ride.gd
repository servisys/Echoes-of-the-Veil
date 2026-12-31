extends RefCounted

# Ways to travel. Nobody is moved in an instant: a horse to steer freely, a
# cart that drives between its stops, the black boat to the island. The hero
# really crosses the land, so everything along the way is seen.
const Steed = preload("res://steed.gd")
const Mounts = preload("res://mounts.gd")
const Stores = preload("res://stores.gd")
const Cart = preload("res://cart.gd")
const Foley = preload("res://foley.gd")
const Shore = preload("res://isola.gd")
const Isle = preload("res://isola_scena.gd")
const Dawn = preload("res://alba.gd")
const Snow = preload("res://nevi.gd")
const Fen = preload("res://palude.gd")
const Largo = preload("res://largo.gd")
const Isles = preload("res://arcipelago.gd")
enum {FOOT,CALLED,HORSE,CART,BOAT}
# Name, where to board, vehicle and symbol. The map reads this list too.
const STOPS := [
	["Borgo di Mira",Vector3(-3.4,0,13.3),"carro","bridge","8c6a3c"],
	["Abbazia",Vector3(-3.7,0,-27),"carro","church","5f74a8"],
	["Valbruma",Vector3(-3.5,0,71),"carro","water-well","3a7f86"],
	["Senzavolto",Vector3(-3.4,0,-159.4),"carro","drama-masks","8a5fa0"],
	["Passo del Sale",Vector3(-3.2,0,167),"carro","diamond-stone","a08058"],
	["Riva del guado",Shore.BOAT,"barca","",""],
	["Isola dei Sei",Shore.LAND,"barca","",""],
	["Riva dell’Alba",Dawn.LAND,"barca","",""],
	["Rifugio di Monte Corvo",Snow.GATE,"slitta","",""],
	["Posta delle Nevi",Snow.LAND,"slitta","",""],
	["Pontile di Fondolume",Fen.LAND,"barca","",""],
	["Riva di sale",Largo.GATE,"slitta","",""],
	["Boa Secca",Largo.BUOY,"slitta","",""],
	["Molo di Riparo",Isles.LAND,"barca","",""]]
# Where the axle of the cart rests at each stop.
const REST := [Vector3(-1.25,0,18.6),Vector3(-1.3,0,-23.4),Vector3(-1.3,0,76.),Vector3(-1.3,0,-161.6),Vector3(-3.3,0,163.6)]
const TOWN := 3
const PASS := 4
const TROT := 6.
const CANTER := 11.
const GALLOP := 14.5
const DRIVE := 10.5
const SAIL := 5.6
const REACH := 2.
# The black boat: out over the river, then in from the fog of the lake.
const RIVER := [Vector3(9.6,0,26.6),Vector3(14,0,30.4),Vector3(20,0,33.3),Vector3(28,0,33.7),Vector3(36,0,33.1),Vector3(46,0,32)]
const LAKE := [Vector3(2.35,0,30.6),Vector3(3.4,0,36),Vector3(12,0,40.6),Vector3(26,0,41.6),Vector3(40,0,41)]
var mode := FOOT
var steed
var cart
# The stop where the cart waits, and where it is going.
var dock := -1
var goal := -1
var speed := 0.
var way := Curve3D.new()
var along := 0.
var legs := []
var out := false
# The land one travels to; nothing for the island.
var realm = null
var far: bool:
	get:
		return realm!=null
var heading := 0.
var clock := 0.
var since := 0.
var rise := 0.
# The free horse of the older games has been spoken of.
var told := false
# Mounts bought, one bit each, and the one in use, or -1: see mounts.gd.
var owned := 0
var mine := -1
# The word about Ivo's mounts has been given.
var news := false

func active() -> bool:
	return mode>=HORSE

# Carried by somebody else: no steering and no fighting.
func passive() -> bool:
	return mode in [CART,BOAT]

func store(data):
	data.set_value("ride","told",told)
	data.set_value("ride","owned",owned)
	data.set_value("ride","mine",mine)
	data.set_value("ride","news",news)

func restore(data):
	told = data.get_value("ride","told",false)==true
	news = data.get_value("ride","news",false)==true
	var bits = data.get_value("ride","owned",0)
	owned = bits & (1<<Mounts.COUNT)-1 if bits is int else 0
	var id = data.get_value("ride","mine",-1)
	mine = id if id is int and has(id) else -1
	for i in Mounts.COUNT:
		if mine<0 and has(i):
			mine = i

# ------------------------------------------------------------------ places

func outdoors(g) -> bool:
	if g.party or g.spirit or g.descent.level or g.archive.inside(g) or g.cloister.inside(g) or g.raid.on():
		return false
	var at: Vector3 = g.hero.position
	return g.sea.place(at)==g.sea.SHORE or g.land.abroad(at)!=null or (at.z>-198. and at.z<185.)

func able(g) -> bool:
	return g.stage>=3 and (mode==HORSE or choice(g)>=0) and outdoors(g) and not g.forms.beast()

func has(id: int) -> bool:
	return id>=0 and id<Mounts.COUNT and owned & (1<<id)!=0

# For the race of the lanterns Ercole lends a horse to whoever has none.
func lent(g) -> bool:
	return mine<0 and g.alba.within(g.hero.position) and g.alba.tasks[g.alba.RACE] in [1,2]

func choice(g) -> int:
	return 0 if lent(g) else mine

func title() -> String:
	return Mounts.KINDS[maxi(0,mine)/4].get_slice(" ",0)

# Why Ivo does not sell this one now; nothing if he does.
func refusal(g,id: int) -> String:
	var level: int = g.path.level()
	if level<Mounts.FIRST:
		return "Potrai cavalcare dal livello %d."%Mounts.FIRST
	if level<Mounts.needed(id/4,g.path.origin):
		return "Le cavalcature degli altri popoli si comprano dal livello %d."%Mounts.ANY
	if stop(g)<0:
		return "Raggiungi Ivo al suo carro, per esempio al borgo di Mira."
	if not g.satchel.safe(g):
		return "Prima allontanati dai nemici."
	return "" if g.satchel.coins>=Mounts.PRICE[id%4] else "Non hai abbastanza corone."

func buy(g,id: int) -> bool:
	if id<0 or id>=Mounts.COUNT or has(id) or refusal(g,id):
		return false
	var before := mine
	g.satchel.coins -= Mounts.PRICE[id%4]
	owned |= 1<<id
	mine = id
	if not g.save():
		g.satchel.coins += Mounts.PRICE[id%4]
		owned &= ~(1<<id)
		mine = before
		return false
	news = true
	return true

# Another of the mounts one owns.
func pick(g,id: int):
	if not has(id) or id==mine or passive():
		return
	leave(g)
	mine = id
	if steed:
		steed.hide()
	g.save()

# Whether a stop is in service.
func open(g,i: int) -> bool:
	if g.party or g.spirit:
		return false
	if i==13:
		return g.land.arcipelago.open(g)
	if i>10:
		return g.land.largo.open(g)
	if i>7:
		return (g.land.palude if i==10 else g.land.nevi).open(g)
	if i==7:
		return g.alba.open(g)
	if i>PASS:
		return g.isle.open(g)
	if g.phase<4 or i==TOWN and not (g.land.road.open(g) and g.land.road.knocked):
		return false
	return i!=PASS or g.salt.complete

func stop(g) -> int:
	if active() and passive() or not outdoors(g):
		return -1
	for i in REST.size():
		if open(g,i) and (g.near(STOPS[i][1],REACH) or i==dock and cart and cart.visible and g.near(cart.position,2.7)):
			return i
	return -1

# ------------------------------------------------------------------- horse

func whistle(g):
	if mode==HORSE:
		leave(g)
		return
	if mode==CART:
		alight(g)
		return
	if mode==BOAT:
		finish(g)
		return
	if mode==CALLED:
		return
	if mine<0 and not lent(g) and g.stage>=3 and outdoors(g):
		g.say("Non hai una cavalcatura • "+("Ivo le vende al suo carro" if g.path.level()>=Mounts.FIRST else "Dal livello %d le vende Ivo, al suo carro"%Mounts.FIRST))
	if not able(g):
		return
	if g.encounter.visible:
		g.say("Non ora • Il %s non si avvicina a un combattimento."%title().to_lower())
		return
	fetch(g)
	mode = CALLED
	since = 0.
	var here: Vector3 = g.hero.position
	if not steed.visible or steed.position.distance_to(here)>26.:
		# It comes from behind, out of the picture.
		var back: Vector3 = Vector3.BACK.rotated(Vector3.UP,g.yaw)
		var from: Vector3 = g.land.walkable(here,here+back*15.) if g.sea.place(here)<0 else g.sea.hold(here+back*15.)
		steed.position = from
		steed.show()
	Foley.play(g.land,"whistle",-6.,1.)

func fetch(g):
	var id := maxi(0,choice(g))
	# On the page an animal may still be on its way: the horse stands in for it.
	if not Stores.ready(Steed.KINDS[id/4].file):
		Stores.want(Steed.KINDS[id/4].file)
		id = 0
	if steed and steed.get_meta("id")!=id:
		steed.queue_free()
		steed = null
	if not steed:
		steed = Steed.new()
		steed.set_meta("id",id)
		g.land.add_child(steed)
		steed.build(false,id/4,Mounts.COATS[id/4][id%4])
		steed.hide()

func mounted(g):
	g.cancel_motion()
	mode = HORSE
	since = 0.
	heading = steed.rotation.y
	speed = 0.
	g.hero.look.saddle = {"kind":"horse","steed":steed}
	Foley.play(g.land,"cloth",-5.,.8)

func leave(g):
	if mode==CALLED:
		mode = FOOT
	if mode!=HORSE:
		return
	mode = FOOT
	speed = 0.
	g.hero.look.rise()
	steed.saddled(false)
	# Down on the left side, or wherever there is room.
	var here: Vector3 = g.hero.position
	for side in [-1.,1.]:
		var spot: Vector3 = here+Vector3(side*1.15,0,0).rotated(Vector3.UP,heading)
		var free: Vector3 = g.land.walkable(here,spot)
		if free.distance_to(here)>.7:
			g.hero.position = free
			break
	Foley.play(g.land,"cloth",-7.,.9)

# A blow that lands throws the rider.
func fall(g):
	if mode!=HORSE:
		return
	leave(g)
	g.hero.recoil = .3
	g.say("Disarcionato • Il %s si allontana"%title().to_lower())

# True when the action asked for cannot happen from here. On a horse the hero
# gets down first and then does it.
func busy(g) -> bool:
	if mode==HORSE:
		leave(g)
	return passive()

# How far the horse leans back on a slope of the open lands.
func pitch(g,at: Vector3) -> float:
	if not g.lands.outside(at) and not g.land.abroad(at):
		return 0.
	var ahead := Vector3.FORWARD.rotated(Vector3.UP,heading)*1.2
	var terra = g.land.terra
	return clampf(atan2(terra.at(at.x+ahead.x,at.z+ahead.z)-terra.at(at.x-ahead.x,at.z-ahead.z),2.4),-.4,.4)

func gallop(g,dt: float,dir: Vector3) -> Vector3:
	var push := minf(1.,dir.length())
	var wish := 0.
	if push>.05:
		wish = GALLOP if g.running or Input.is_key_pressed(KEY_SHIFT) else (CANTER if push>.6 else TROT)
		var aim := atan2(-dir.x,-dir.z)
		var off := angle_difference(heading,aim)
		# On the spot it turns quickly, at full speed in a wide curve.
		heading = rotate_toward(heading,aim,dt*lerpf(4.6,2.5,speed/GALLOP))
		if absf(off)>1.:
			wish = minf(wish,TROT*.6)
	# Uphill it labours.
	wish *= 1.-.45*smoothstep(.1,.5,tan(maxf(0.,steed.rotation.x)))
	speed = move_toward(speed,wish,dt*(9. if wish>speed else 15.))
	var from: Vector3 = g.hero.position
	var to: Vector3 = g.land.walkable(from,from+Vector3.FORWARD.rotated(Vector3.UP,heading)*speed*dt)
	# Against a wall the horse slows down instead of running on the spot.
	speed = minf(speed,(to-from).slide(Vector3.UP).length()/maxf(dt,.001)+2.5)
	return to

# -------------------------------------------------------------------- cart

func identify(g) -> bool:
	return stop(g)>=0 and not g.brina.choosing(g)

func interact(g) -> bool:
	var i := stop(g)
	if i<0:
		return false
	var town = g.land.road.town
	if i==TOWN and not town.stones:
		town.stones = true
		g.impact.sparks(g.land,STOPS[i][1]+Vector3.UP,Color("9fd8ff"))
		g.say("Pietra dei passi • Se cadi sulla strada, ti risvegli qui.")
	menu(g,i)
	return true

func menu(g,from: int):
	var rows := []
	for i in REST.size():
		if open(g,i):
			rows.append([STOPS[i][0],STOPS[i][3],STOPS[i][4],drive.bind(g,from,i),i==from])
	rows.append(["Cavalcature","","6a4a2c",preload("res://stable.gd").open.bind(g),false,maxi(0,mine if mine>=0 else Mounts.own(g.path.origin)*4)])
	preload("res://folio.gd").crossroads(g,"IL CARRO DI IVO",rows)

# Along the middle of the road, and around the well of Valbruma.
static func route(from: int,to: int) -> Curve3D:
	var a: Vector3 = REST[from]
	var b: Vector3 = REST[to]
	var turn := signf(b.z-a.z)
	var points := [a,a+Vector3(0,0,turn*3.4),Vector3(0,0,a.z+turn*9.)]
	var bends := [Vector3(0,0,103),Vector3(3.1,0,108.4),Vector3(3.1,0,113.6),Vector3(0,0,119)]
	if turn<0.:
		bends.reverse()
	for p in bends:
		if (p.z-points[-1].z)*turn>2. and (b.z-turn*9.-p.z)*turn>2.:
			points.append(p)
	points += [Vector3(0,0,b.z-turn*9.),b-Vector3(0,0,turn*3.),b,b+Vector3(0,0,turn*(Cart.TEAM+.5))]
	return smooth(points)

static func smooth(points: Array) -> Curve3D:
	var curve := Curve3D.new()
	curve.bake_interval = .25
	for i in points.size():
		var before: Vector3 = points[maxi(i-1,0)]
		var after: Vector3 = points[mini(i+1,points.size()-1)]
		var tangent := (after-before).normalized()
		curve.add_point(points[i],-tangent*points[i].distance_to(before)*.33,tangent*points[i].distance_to(after)*.33)
	return curve

func drive(g,from: int,to: int):
	g.close()
	if from==to or not open(g,to) or mode==CALLED or passive():
		return
	if not g.satchel.safe(g) or g.chorus.remaining>0:
		g.say("Non ora • Il carro parte solo quando non c’è pericolo.")
		return
	g.cancel_motion()
	harness(g)
	cart.show()
	mode = CART
	goal = to
	way = route(from,to)
	along = 0.
	speed = 0.
	since = 0.
	dock = -1
	if steed:
		steed.hide()
	seat(g,"bench",Cart.SEAT.y)
	lay_cart(g,0.)
	g.yaw = heading
	g.look_pitch = INF
	g.sea.curtain(g)
	Foley.play(g.land,"latch",-6.,.7)
	g.refresh()
	g.view()

func seat(g,kind: String,lift: float):
	g.hero.look.saddle = {"kind":kind,"lift":lift}

func harness(g):
	if not cart:
		cart = Cart.new().build(g.land)
		cart.hide()

func lay_cart(g,dt: float):
	var last := heading
	var tail := way.sample_baked(along)
	var front := way.sample_baked(minf(along+Cart.TEAM,way.get_baked_length()))
	heading = atan2(tail.x-front.x,tail.z-front.z)
	cart.position = tail
	cart.rotation.y = heading
	g.hero.position = cart.bench().slide(Vector3.UP)
	g.hero.rotation.y = heading
	if dt>0.:
		# The view turns with the road and stays free to look around.
		g.travel_yaw += angle_difference(last,heading)
		cart.pose(dt,speed*dt,angle_difference(last,heading)/dt)

func left() -> float:
	return way.get_baked_length()-along-(Cart.TEAM+.5 if mode==CART else 0.)

# Down from the cart, at the stop or on the way.
func alight(g):
	if mode!=CART:
		return
	var there := left()<1.5
	mode = FOOT
	g.hero.look.rise()
	var side: Vector3 = cart.position+Vector3(1.95,0,.1).rotated(Vector3.UP,heading)
	g.hero.position = g.land.walkable(cart.position,side)
	speed = 0.
	dock = goal if there else -1
	if there:
		g.say(STOPS[goal][0]+" • Sei arrivato")
	else:
		g.say("Sei sceso • Il carro prosegue senza di te")
	goal = -1
	Foley.play(g.land,"step_earth",-6.,.8)
	settle(g)

func settle(g):
	g.facing = Vector3.FORWARD.rotated(Vector3.UP,g.hero.rotation.y)
	g.refresh()
	g.save()
	g.view()

# -------------------------------------------------------------------- boat

func sail(g,leaving: bool,to=null):
	out = leaving
	realm = to
	mode = BOAT
	speed = 0.
	since = 0.
	if steed:
		steed.hide()
	var lake: Array = realm.inward.map(func(p): return realm.C+p) if realm else LAKE.map(func(p): return Isle.C+p)
	var back: Array = (realm.outward if realm and realm.outward else RIVER).duplicate()
	if out:
		lake.reverse()
		legs = [back,lake]
	else:
		back.reverse()
		legs = [lake,back]
	seat(g,"bench",.17)
	embark(g)

func embark(g):
	way = smooth(legs.pop_front())
	along = 0.
	heading = INF
	lay_boat(g,0.)
	g.yaw = heading
	g.look_pitch = INF
	g.sea.curtain(g)
	Foley.play(g.land,"gush",-9.,.5)
	g.refresh()
	g.view()

func lay_boat(g,dt: float):
	var boat: Node3D = realm.vessel(g) if realm else g.isle.skiff
	var here := way.sample_baked(along)
	var ahead := way.sample_baked(minf(along+1.6,way.get_baked_length()))
	if here.distance_to(ahead)>.3:
		var aim := atan2(here.x-ahead.x,here.z-ahead.z)
		if is_inf(heading):
			heading = aim
		else:
			var next := lerp_angle(heading,aim,1.-exp(-dt*2.2))
			g.travel_yaw += angle_difference(heading,next)
			heading = next
	boat.show()
	boat.position.x = here.x
	boat.position.z = here.z
	boat.rotation.y = heading
	if realm and realm.gate:
		# On the snow it follows the ground.
		here.y = g.land.terra.at(here.x,here.z)
		boat.position.y = here.y
		boat.rotation.x = clampf((g.land.terra.at(ahead.x,ahead.z)-here.y)/1.6,-.4,.4)
	g.hero.position = here
	g.hero.rotation.y = heading
	g.hero.look.saddle.lift = .17+.045*sin(g.isle.clock*1.3)
	g.isle.scene.ferry.visible = false

# At the landing: also the way to shorten the crossing.
func finish(g):
	if mode==CART:
		along = way.get_baked_length()-Cart.TEAM-.5
		lay_cart(g,.02)
		alight(g)
		return
	if mode!=BOAT:
		return
	var early := not legs.is_empty() or left()>2.
	mode = FOOT
	legs = []
	g.hero.look.rise()
	if realm:
		realm.moor(g)
	else:
		g.isle.moor()
	g.hero.position = shore(g)
	g.yaw = (-PI*.5 if far else 0.) if out else PI*.5
	g.hero.rotation.y = g.yaw
	if early:
		g.sea.curtain(g)
	Foley.play(g.land,"step_earth",-6.,.8)
	settle(g)

# ------------------------------------------------------------- every frame

# A save made on the way puts the hero on firm ground.
func anchor(g,at: Vector3) -> Vector3:
	if mode!=BOAT:
		return Vector3(clampf(at.x,-13.,13.),at.y,at.z) if mode==CART else at
	return beyond() if out==legs.is_empty() else (realm.quay(g) if realm else Shore.BOAT)

func beyond() -> Vector3:
	return realm.landing if realm else Shore.LAND

func shore(g) -> Vector3:
	return beyond() if out else (realm.quay(g) if realm else Shore.BOAT)

# The step of the hero while something carries them.
func carry(g,dt: float,dir: Vector3):
	since += dt
	match mode:
		HORSE:
			var before: Vector3 = g.hero.position
			var last := heading
			g.hero.position = gallop(g,dt,dir)
			g.hero.rotation.y = heading
			g.facing = Vector3.FORWARD.rotated(Vector3.UP,heading)
			g.align = false
			steed.show()
			steed.position = g.hero.position
			steed.rotation = Vector3(lerpf(steed.rotation.x,pitch(g,steed.position),1.-exp(-dt*7.)),heading,0)
			steed.pose(dt,before.distance_to(g.hero.position),angle_difference(last,heading)/maxf(dt,.001))
			var run := smoothstep(TROT,GALLOP,speed)
			g.hero.look.saddle = {"kind":"horse","steed":steed,"rise":lerpf(.7,1.,smoothstep(0.,.3,since)),"bow":.04+.34*run}
		CART:
			g.guard = maxf(g.guard,.3)
			var most := minf(DRIVE,sqrt(maxf(.05,2.*2.4*left())))
			speed = minf(move_toward(speed,DRIVE,dt*2.6),most) if since>.5 else 0.
			along += speed*dt
			lay_cart(g,dt)
			if left()<.12:
				alight(g)
		BOAT:
			g.guard = maxf(g.guard,.3)
			var end := legs.is_empty()
			var most := minf(SAIL,sqrt(maxf(.03,2.*.9*left()))) if end else SAIL
			speed = minf(move_toward(maxf(speed,SAIL*.8 if end and since<.1 else 0.),SAIL,dt*1.6),most)
			along += speed*dt
			lay_boat(g,dt)
			if left()<.1:
				if end:
					finish(g)
				else:
					since = 0.
					embark(g)

func tick(g,dt: float):
	clock += dt
	if mine>=0:
		# Long before it is called.
		Stores.want(Steed.KINDS[mine/4].file)
	rise = move_toward(rise,1. if mode==HORSE else (.75 if mode==CART else (.1 if mode==BOAT else 0.)),dt*2.4)
	if active() and not passive() and not able(g):
		leave(g)
	if mode==CALLED:
		approach(g,dt)
	elif mode==FOOT and steed and steed.visible:
		steed.pose(dt,0.,0.)
		if g.hero.position.distance_to(steed.position)>42. or not outdoors(g):
			steed.hide()
	wait_at_stop(g,dt)
	if (told or not news) and mine<0 and mode==FOOT and g.stage>=3 and g.message_time<=0. and g.elapsed>2. and not g.encounter.visible and not g.panel and outdoors(g):
		var ready: bool = g.path.level()>=Mounts.FIRST
		if ready and not news:
			g.say("Ora puoi cavalcare   •   Ivo vende le cavalcature al suo carro")
			news = true
			told = false
		elif told:
			# Whoever played before the mounts had a horse for nothing.
			if not ready:
				g.say("Il cavallo è tornato libero   •   Dal livello %d ne compri uno tuo da Ivo"%Mounts.FIRST)
			told = false

func approach(g,dt: float):
	since += dt
	if not able(g):
		mode = FOOT
		return
	var gap: Vector3 = (g.hero.position-steed.position).slide(Vector3.UP)
	var pace := clampf(gap.length()*2.4,4.,15.)
	var last: float = steed.rotation.y
	if gap.length()>.05:
		steed.rotation.y = lerp_angle(last,atan2(-gap.x,-gap.z),1.-exp(-dt*9.))
	steed.position += gap.limit_length(pace*dt)
	steed.position.y = lerpf(steed.position.y,g.hero.position.y,.3)
	steed.rotation.x = 0.
	steed.pose(dt,minf(gap.length(),pace*dt),angle_difference(last,steed.rotation.y)/maxf(dt,.001))
	if gap.length()<1.5 or since>3.:
		mounted(g)

# The cart waits at the stop nearest to the hero. It changes place unseen.
func wait_at_stop(g,dt: float):
	if mode==CART:
		return
	if not outdoors(g) or not open(g,0):
		if cart:
			cart.hide()
		return
	var best := -1
	var gap := 75.
	for i in REST.size():
		var d: float = g.hero.position.distance_to(REST[i])
		if open(g,i) and d<gap:
			gap = d
			best = i
	if cart and cart.visible:
		var far: float = g.hero.position.distance_to(cart.position)
		if dock>=0 or far>62.:
			if far>62.:
				cart.hide()
				dock = -1
		else:
			# Left on the way: it drives on until it is out of sight.
			speed = move_toward(speed,DRIVE,dt*2.6)
			along = minf(along+speed*dt,way.get_baked_length()-Cart.TEAM-.5)
			var last: float = cart.rotation.y
			var tail := way.sample_baked(along)
			var front := way.sample_baked(along+Cart.TEAM)
			cart.position = tail
			cart.rotation.y = atan2(tail.x-front.x,tail.z-front.z)
			cart.pose(dt,speed*dt,angle_difference(last,cart.rotation.y)/maxf(dt,.001))
			return
	elif best>=0 and gap>44. or best>=0 and g.elapsed<.5 and not cart:
		harness(g)
		dock = best
		cart.position = REST[best]
		cart.rotation.y = 0. if best in [0,PASS] else PI
		cart.show()
	if cart and cart.visible and dock>=0 and g.hero.position.distance_to(cart.position)<30.:
		cart.pose(dt,0.,0.)

# ---------------------------------------------------------------- guidance

func guide(g,q) -> String:
	if mode==CART:
		return q.step(g,"In viaggio",STOPS[goal][1],0.,"Verso "+STOPS[goal][0]+" • Guardati intorno","",[],"Il carro di Ivo segue la strada da solo. Puoi girare la visuale, o scendere quando vuoi.")
	if realm and realm.gate:
		return q.step(g,"In slitta",shore(g),0.,"Il cavallo conosce la strada","",[],"La slitta va da sola. Puoi girare la visuale.")
	return q.step(g,"Sull’acqua",shore(g),0.,"La barca conosce la strada","",[],"La barca nera attraversa il lago da sola.")

func caption() -> String:
	return [title(),"Arriva","Scendi","Scendi","Approda"][mode]

func offered(g) -> bool:
	return active() or able(g)

# How far common enemies notice whoever sits on the cart.
func hush() -> float:
	return 0. if passive() else 1.
