extends RefCounted

# Fondocorvo, the city of the Nani under Monte Corvo. A place of its own, far
# north of every land, with a flat floor: where one can walk is a handful of
# rectangles (ROOMS) that touch each other. What stands there is built by
# fondocorvo_scena.gd the first time somebody is inside. On the map it is its
# door, on the path above the refuge.
const Scena = preload("res://fondocorvo_scena.gd")
const MIDDLE := -4700.
const NAME := "Fondocorvo"
# Where its door opens on the mountain. Nothing else within 25 metres.
const DOOR := Vector2(-431,-25)
# From the middle: the floor one can walk on and the height of the ceiling.
const ROOMS := [
	[Rect2(-10,-8,20,16),6.2],[Rect2(-2.2,-21,4.4,14),4.4],[Rect2(-20,-57,40,37),12.],[Rect2(-34,-40.2,15,4.4),4.4],[Rect2(-58,-50,25,24),7.5],
	[Rect2(19,-40.2,15,4.4),4.4],[Rect2(33,-49,24,22),8.],[Rect2(7.8,-70,4.4,14),4.4],[Rect2(-1,-89,22,20),8.]]
# What opens when the city lets everybody in (fondo_vita.gd): Bassavolta with
# its two corridors, the dig, the way round by the gate, the vein, the garden
# of the mushrooms.
const LOWER := [
	[Rect2(-60,-18,37,36),10.],[Rect2(-24,-4.8,15,4.2),4.4],[Rect2(-52,-26,4.6,9),4.4],[Rect2(-52,-61,4.6,12),4.4],[Rect2(-66,-96,38,36),12.],
	[Rect2(-29,-82,29,4.4),4.4],[Rect2(20,-82,14,4.4),4.4],[Rect2(33,-90,27,28),8.],[Rect2(40.4,-63,4.6,15),4.4],
	[Rect2(48.4,-28,4.6,11),4.4],[Rect2(26.5,-18,37.5,34),9.],[Rect2(9,-6.4,18.5,4.2),4.4]]
# Pillars of the great hall, then the anvil and the furnace: place and radius.
const SOLID := [Vector3(-12,-29,1.2),Vector3(12,-29,1.2),Vector3(-12,-38.4,1.2),Vector3(12,-38.4,1.2),Vector3(-12,-48,1.2),Vector3(12,-48,1.2),Vector3(0,-38,1.5),Vector3(0,-54,3.2)]
const HOME := Vector2(0,4)
var scene
var inside := false
var before := []
var arch: Node3D
# The ground of the rooms below, while somebody may go there.
var wider = null:
	set(v):
		if v==wider and v==more:
			return
		wider = v
		more = v
		rooms = ROOMS+LOWER if v else ROOMS
		if scene:
			scene.shut.visible = not v
static var more = null
static var rooms := ROOMS

func _init():
	more = null
	rooms = ROOMS
# The gate as one leaves by it, from the middle.
const GATE := Vector2(10,-85)
const DWARF := 2
const WORDS := {"Borla":"«Il fuoco va. Quando va il fuoco, va tutto.»","Dorno":"«Se senti battere a vuoto, non sono io. Sono i giovani.»","Ghisa":"«Hai visto il cielo? Mi dicono che di notte si muove. Non mi fido.»","Il vecchio Tufo":"«Ogni nome ha la sua pietra. Le pietre hanno pazienza, i nomi un po’ meno.»"}

static func within(p: Vector3) -> bool:
	return absf(p.z-MIDDLE)<140. and absf(p.x)<90.

# The room of a point of the floor, or -1 in the rock.
static func room(p: Vector2,slack:=0.) -> int:
	for i in rooms.size():
		if rooms[i][0].grow(slack).has_point(p):
			return i
	return -1

# In one of the rooms below, open or not.
static func lower(p: Vector2) -> bool:
	return LOWER.any(func(r): return r[0].has_point(p))

static func flat(p: Vector3) -> Vector2:
	return Vector2(p.x,p.z-MIDDLE)

static func hold(from: Vector3,to: Vector3) -> Vector3:
	var a := flat(from)
	var b := flat(to)
	if not more and room(a)<0 and lower(a):
		# Reopened down there, a moment before it is there.
		return to if lower(b) else from
	if room(b)<0:
		if room(Vector2(b.x,a.y))>=0:
			b.y = a.y
		elif room(Vector2(a.x,b.y))>=0:
			b.x = a.x
		elif room(a)>=0:
			b = a
		else:
			b = HOME
	for s in SOLID:
		var gap := b-Vector2(s.x,s.y)
		if gap.length()<s.z+.35:
			b = Vector2(s.x,s.y)+(gap.normalized() if gap else Vector2.DOWN)*(s.z+.35)
	var out := Vector3(b.x,0,b.y+MIDDLE)
	if more:
		var past: Vector3 = more.hold(out,out)
		return past if room(flat(past))>=0 else (from if room(a)>=0 else out)
	return out

# The next point to walk to: the opening that leads towards the goal.
static func way(from: Vector3,to: Vector3) -> Vector3:
	var a := flat(from)
	var goal := room(flat(to),1.)
	if goal<0:
		# Somewhere outside: first of all the gate.
		to = Vector3(GATE.x,0,GATE.y+MIDDLE)
		goal = room(GATE)
	# How many openings each room is from the goal.
	var far := {goal:0}
	var line := [goal]
	while line:
		var i: int = line.pop_front()
		for j in rooms.size():
			if not far.has(j) and rooms[i][0].intersects(rooms[j][0]):
				far[j] = far[i]+1
				line.append(j)
	var here := -1
	for i in rooms.size():
		if rooms[i][0].grow(.05).has_point(a) and (here<0 or far[i]<far[here]):
			here = i
	if here<0 or here==goal:
		return around(from,to)
	for j in rooms.size():
		if far[j]==far[here]-1 and rooms[here][0].intersects(rooms[j][0]):
			var p: Vector2 = rooms[here][0].intersection(rooms[j][0]).get_center()
			return around(from,Vector3(p.x,0,p.y+MIDDLE))
	return to

# Past a pillar or the anvil, on the nearer side.
static func around(from: Vector3,to: Vector3) -> Vector3:
	var a := flat(from)
	var b := flat(to)
	for s in SOLID:
		var c := Vector2(s.x,s.y)
		var near := Geometry2D.get_closest_point_to_segment(c,a,b)
		if near.distance_to(c)<s.z+.4 and b.distance_to(c)>s.z+.4 and (b-a).dot(c-a)>0.:
			var side := (near-c).normalized() if near.distance_to(c)>.05 else (b-a).orthogonal().normalized()
			var p: Vector2 = c+side*(s.z+1.2)
			return Vector3(p.x,0,p.y+MIDDLE)
	return to

# The camera stays in the rooms and under their ceilings.
static func frame(eye: Vector3,focus: Vector3) -> Vector3:
	var best := focus
	for i in range(1,25):
		var p := focus.lerp(eye,i/24.)
		var k := room(flat(p),-.1)
		if k<0 or p.y>rooms[k][1]-.5:
			# In an opening two rooms overlap and the higher one counts.
			if not rooms.any(func(r): return r[0].grow(-.1).has_point(flat(p)) and p.y<r[1]-.5):
				break
		best = p
	# With the back to a wall the eye still keeps off the head.
	return best if best.distance_to(focus)>.6 else focus+(eye-focus).limit_length(.6)

# The floor as the enemies ask for it (branco.gd "terra").
func on(x: float,z: float) -> Vector3:
	return Vector3(x,0,z)

func at(_x: float,_z: float) -> float:
	return 0.

func slope(_x: float,_z: float) -> Vector3:
	return Vector3.UP

# Whoever is not of the city can only listen at the door, until the city opens
# to everybody.
func own(g) -> bool:
	return g.path.origin==DWARF and not (g.onset.on(g) and not g.onset.back()) or g.vite.called("fondo").open(g)

# Where to go next in here: round the houses once somebody lives below.
func next(g,goal: Vector3) -> Vector3:
	var life = g.vite.called("fondo")
	if not life.ready or not life.open(g):
		return way(g.hero.position,goal)
	if not within(goal):
		goal = Vector3(GATE.x,0,GATE.y+MIDDLE)
	return life.lead(g,goal)

func at_door(g) -> bool:
	return not g.party and not g.spirit and Vector2(g.hero.position.x,g.hero.position.z).distance_to(DOOR)<3.6

func whom(g) -> String:
	if scene and inside:
		for i in scene.people.size():
			if g.near(scene.people[i].position,2.8):
				return Scena.FOLK[i][0]
	return ""

func verb(g) -> String:
	if within(g.hero.position):
		if own(g) and flat(g.hero.position).distance_to(GATE)<3.4:
			return "Esci"
		return "Parla" if whom(g) else ""
	return ("Entra" if own(g) else "Ascolta") if at_door(g) else ""

func interact(g,alt: bool) -> bool:
	if alt or verb(g)=="":
		return false
	match verb(g):
		"Entra":
			pass_to(g,Vector3(GATE.x,0,GATE.y+MIDDLE+2.))
		"Esci":
			pass_to(g,g.land.terra.on(DOOR.x,DOOR.y))
		"Parla":
			g.say(whom(g)+" • "+WORDS[whom(g)])
		_:
			g.say("La porta è chiusa dall’interno • Dietro, qualcuno batte a tempo. Aprono solo agli amici del monte: chi libera la Voliera lo è")
	return true

func pass_to(g,to: Vector3):
	g.hero.position = to
	g.cancel_motion()
	preload("res://foley.gd").play(g.land,"gush",-6.,.6)

func tick(g,_dt: float):
	if not arch and not inside and Vector2(g.hero.position.x,g.hero.position.z).distance_to(DOOR)<170.:
		arch = Scena.new().outside(g.land)
	var now := within(g.hero.position)
	if now!=inside:
		inside = now
		if now and not scene:
			scene = Scena.new()
			scene.build(g.land)
			scene.shut.visible = not wider
		if scene:
			scene.stage.visible = now
		var a: Environment = g.land.atmosphere
		if now:
			before = [a.fog_light_color,a.ambient_light_color,g.land.moon.visible]
			g.land.moon.hide()
		elif before:
			a.fog_density = g.land.HAZE
			a.fog_light_color = before[0]
			a.ambient_light_color = before[1]
			g.land.moon.visible = before[2]
	if inside:
		var a: Environment = g.land.atmosphere
		a.fog_density = .012
		a.fog_light_color = Color("2a7480") if g.spirit else Color("2a1c18")
		a.ambient_light_color = Color("b89a88")
		scene.tick(g)
		if wider:
			g.vite.called("fondo").glow(a)
