extends RefCounted

# Recorded one-shots (CC0) and the ambient loop. The sounds of the fights are
# layered by art/strikes.py. See assets/ASSETS.md.
const TAKES := {"step_stone":5,"step_earth":5,"blow_metal":3,"blow_body":3,"parry":3,"echo":3,
	"fall":3,"swing":4,"cloth":4,"open":1,"close":1,"page":1,"coins":1,"latch":1,"draw":1,"bell":1,"click":1,"flesh":5,"sever":2,"gush":2,"howl":1,"heart":1,"whistle":1,
	"deep":3,"crush":3,"slam":3,"surge":2,"moan":4,"pain":4,"dying":3,"man_pain":2,"man_dying":3,"woman_pain":2,"woman_dying":2,
	"gasp":2,"growl":3,"yelp":2,"roar":3,"roar_dying":1}
# What a fight needs at once, read before the first one.
const FIGHT := ["swing","flesh","deep","crush","sever","gush","parry","blow_body","blow_metal","fall","slam","echo","surge",
	"moan","pain","dying","man_pain","man_dying","woman_pain","woman_dying","gasp","growl","yelp","roar","roar_dying"]
# Who cries how: gathering a blow, wounded, dying; then loudness.
const THROATS := {"dead":["moan","pain","dying",-3.],"man":["man_pain","man_pain","man_dying",-4.],"woman":["woman_pain","woman_pain","woman_dying",-5.],
	"breath":["gasp","gasp","gasp",-3.],"wolf":["growl","yelp","yelp",-2.],"great":["roar","roar","roar_dying",-1.]}
const KINDS := {"rune":"woman","mira":"woman","hero":"man","smith":"man","ferry":"man","pine":"great","bell":"great","grave":"great","herald":"great","king":"great"}
enum {STRAIN,PAIN,DEATH}
static var hush := 0
# The last names asked for, which the tests read.
static var heard: Array[String] = []
static var bank := {}
static var last := {}
# Without a display there is nobody to hear continuous sounds, and a run that
# quits at once would leave them open in the mixer.
static var silent := DisplayServer.get_name()=="headless"

static func take(id: String) -> AudioStream:
	var n: int = TAKES[id]
	var i := randi()%n
	# Never repeat the same recording twice in a row.
	if n>1 and last.get(id,-1)==i:
		i = (i+1)%n
	last[id] = i
	var file := "res://assets/sounds/%s_%d.ogg"%[id,i]
	if not bank.has(file):
		bank[file] = load(file)
	return bank[file]

# Every take of what a fight uses, so that no blow waits for the disk.
static func ready_fight():
	for id in FIGHT:
		for i in TAKES[id]:
			var file := "res://assets/sounds/%s_%d.ogg"%[id,i]
			if not bank.has(file):
				bank[file] = load(file)

static func throat(actor: Node3D) -> String:
	if actor.has_meta("throat"):
		return actor.get_meta("throat")
	if actor.has_meta("wolf"):
		return "wolf"
	var look = actor.get("look")
	return KINDS.get(look.kind,"dead") if look else "dead"

# What the weapon meets on somebody who does not bleed.
static func hide(actor: Node3D) -> String:
	if throat(actor)=="wolf":
		return "flesh"
	var look = actor.get("look")
	return "blow_metal" if look and look.kind in ["king","hero"] else "blow_body"

# One throat, one cry at a time, and never a choir: a death is always heard.
static func voice(actor: Node3D,mood: int,volume:=0.,odds:=1.):
	var id := throat(actor)
	if not THROATS.has(id) or not actor.is_inside_tree() or randf()>odds:
		return
	var now := Time.get_ticks_msec()
	if mood!=DEATH and (now<hush or now<actor.get_meta("spoke",0)):
		return
	hush = now+(260 if mood==PAIN else 420)
	actor.set_meta("spoke",now+(900 if mood==PAIN else 1500))
	var cry: Array = THROATS[id]
	# A large body has a lower voice.
	at(actor.get_parent(),actor.global_position+Vector3.UP*1.5,cry[mood],cry[3]+volume,clampf(1.1-.1*actor.scale.y,.82,1.05))

static func play(parent: Node,id: String,volume:=0.,pitch:=1.,spread:=.06):
	heard.append(id)
	if heard.size()>64:
		heard.pop_front()
	if silent:
		take(id)
		return
	var player := AudioStreamPlayer.new()
	player.stream = take(id)
	player.volume_db = volume
	player.pitch_scale = pitch*randf_range(1.-spread,1.+spread)
	parent.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

static func at(parent: Node3D,place: Vector3,id: String,volume:=0.,pitch:=1.):
	heard.append(id)
	if heard.size()>64:
		heard.pop_front()
	if silent:
		take(id)
		return
	var player := AudioStreamPlayer3D.new()
	player.stream = take(id)
	player.volume_db = volume
	player.pitch_scale = pitch*randf_range(.93,1.07)
	player.unit_size = 7.
	player.max_distance = 32.
	parent.add_child(player)
	player.global_position = place
	player.finished.connect(player.queue_free)
	player.play()

# What follows a blow: blood reaches the ground, then the body does.
static func after(parent: Node3D,delay: float,place: Vector3,id: String,volume:=0.,pitch:=1.):
	if silent or not parent.is_inside_tree():
		at(parent,place,id,volume,pitch)
		return
	parent.get_tree().create_timer(delay,false).timeout.connect(func():
		if is_instance_valid(parent) and parent.is_inside_tree():
			at(parent,place,id,volume,pitch))

static func ambience(parent: Node):
	if silent:
		return
	var player := AudioStreamPlayer.new()
	player.name = "Ambience"
	var loop: AudioStreamOggVorbis = load("res://assets/sounds/borderlands.ogg")
	loop.loop = true
	player.stream = loop
	# Under the music, which has the first place.
	player.volume_db = -14.
	parent.add_child(player)
	player.play()

# The village road is paved, the rest of the valley is earth.
static func ground(place: Vector3) -> String:
	if place.z< -3000.:
		# Snow and moss; boards, the pipes and the stage ring harder.
		var at_ := Vector2(place.x,place.z+(3300. if place.z> -3600. else 3900.))
		var hard := [Vector3(104,-84,5),Vector3(156,26,17)] if place.z> -3600. else [Vector3(-86,72,26),Vector3(160,-18,16.5)]
		for spot in hard:
			if at_.distance_to(Vector2(spot.x,spot.y))<spot.z:
				return "step_stone"
		return "step_earth"
	if place.z< -2500.:
		var ground_ = preload("res://alba_terra.gd")
		var here := Vector2(place.x,place.z-ground_.C.z)
		return "step_stone" if here.distance_to(ground_.TOWN)<26. or here.distance_to(ground_.FACE)<17.5 or here.distance_to(ground_.DIAL)<8.5 or absf(here.x-ground_.NAVE.x)<20. and absf(here.y-ground_.NAVE.y)<5. else "step_earth"
	return "step_stone" if absf(place.x-.62*sin(place.z*.27))<2.1 or place.z< -300. else "step_earth"
