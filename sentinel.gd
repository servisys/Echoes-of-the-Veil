extends "res://foe.gd"

# The Sentinel of a group in the slow fight. The host moves it (party_fight.gd)
# and sends "state"; every client reads the same numbers into its own copy, so
# the ground that burns on screen is the ground that wounds.
const Omen = preload("res://omen.gd")
const Look = preload("res://champion.gd")
const KEY := 9500
enum {GROUND,CHANT}
enum {AROUND,UNDER,RING,FAN}
# caption, kind, shape, reach, hollow, seconds of warning, wound, what to do
const BOOK := {
	"fendente":["Fendente",GROUND,FAN,5.6,0.,1.9,30,"Passa alle spalle"],
	"fosse":["Fosse",GROUND,UNDER,2.6,0.,1.9,26,"Esci dal cerchio"],
	"rintocco":["Rintocco della soglia",CHANT,AROUND,0.,0.,3.,28,"Interrompi"],
	"onda":["Onda di ferro",GROUND,RING,8.,2.8,2.3,28,"Entra al centro"],
	"schianto":["Schianto",GROUND,AROUND,4.6,0.,2.1,32,"Esci dal cerchio"]}
const ORDER := ["fendente","fosse","rintocco","onda","schianto","rintocco"]
const EDGE := .38
var title := "Sentinella"
var key := KEY
# Lives here are already those of the slow fight, see duel.gd "share".
var folk := "sentinella"
var vital := 1.
var alert := false
var at := Vector3.ZERO
var face := Vector3.BACK
var move := ""
var duration := 1.
var radius := 0.
var inner := 0.
var cut := Vector2.RIGHT
# Where the blow falls: more than one place for the pits.
var spots := []
# The member it is after.
var prey := 0
var marks := []
var seen := ""

func page() -> Array:
	return BOOK.get(move,BOOK.schianto)

func begin(id: String,places: Array,hurry: float):
	move = id
	var p := page()
	chant = p[0] if p[1]==CHANT else ""
	radius = p[3]
	inner = p[4]
	duration = p[5]*hurry
	wind = duration
	swing = 0.
	spots = places

func contains(point: Vector3) -> bool:
	if wind<=0. or chant:
		return false
	for spot: Vector3 in spots:
		var v := Vector2(point.x-spot.x,point.z-spot.z)
		var d := v.length()
		if d>radius or d<inner:
			continue
		if page()[2]!=FAN or d<.001 or cut.dot(v/d)>=EDGE:
			return true
	return false

func perfect_window(point: Vector3) -> bool:
	return root<=0. and wind>0. and wind<=.42 and contains(point)

func cue() -> String:
	return page()[0]+" • "+page()[7]

func stagger():
	wind = 0.
	swing = 0.
	chant = ""
	wait = maxf(wait,1.6)
	root = maxf(root,.45)

func state() -> Array:
	return [at,face,vital,alert,move,wind,duration,radius,inner,cut,spots,root,swing,prey,chant]

func read(row: Array):
	at = row[0]
	face = row[1]
	vital = row[2]
	alert = row[3]
	move = row[4]
	wind = row[5]
	duration = row[6]
	radius = row[7]
	inner = row[8]
	cut = row[9]
	spots = row[10]
	root = row[11]
	swing = row[12]
	prey = row[13]
	chant = row[14]

# --------------------------------------------------- what a client draws

func appear(land):
	actor = land.figure(at,"42263e","ff554d")
	actor.scale *= 1.65
	actor.look = Look.attach(actor,"name",Color(.8,.66,.72))
	actor.look_at(at+face)

func vanish():
	for mark in marks:
		mark.queue_free()
	marks.clear()
	if is_instance_valid(actor):
		actor.queue_free()
	actor = null

func draw(land,dt: float):
	if not is_instance_valid(actor):
		return
	var before := actor.position
	actor.position = at if before.distance_to(at)>3. else before.lerp(at,1.-exp(-dt*14.))
	actor.rotation.y = rotate_toward(actor.rotation.y,atan2(-face.x,-face.z),dt*7.)
	actor.threatened = alert
	actor.look.casting = 1.-wind/duration if wind>0. else -1.
	actor.look.sweeping = wind>0. and page()[2]==FAN and chant==""
	actor.pose(dt,before.distance_to(actor.position) if root<=0. else 0.,swing,0.,0.)
	ground(land)

func ground(land):
	var shown := spots if wind>0. and chant=="" else []
	if shown.is_empty():
		# Nothing strikes when the blow has been broken before its time.
		for mark in marks:
			if mark.visible and seen=="":
				Omen.strike(land,mark)
			mark.hide()
		return
	seen = "" if wind<.2 else move
	while marks.size()<shown.size():
		marks.append(Omen.field(land,at,1.,Omen.FIRE))
	for i in marks.size():
		var mark: MeshInstance3D = marks[i]
		mark.visible = i<shown.size()
		if not mark.visible:
			continue
		var paint: ShaderMaterial = mark.material_override
		mark.position = shown[i]+Vector3.UP*.08
		mark.scale = Vector3(radius,1.,radius)
		paint.set_shader_parameter("pattern",[0,1,2,5][page()[2]])
		paint.set_shader_parameter("axis",cut)
		paint.set_shader_parameter("threshold",EDGE)
		paint.set_shader_parameter("hollow",inner/radius)
		paint.set_shader_parameter("progress",1.-wind/duration)
		paint.set_shader_parameter("perfect",wind<=.42)
		paint.set_shader_parameter("frozen",root>0.)
