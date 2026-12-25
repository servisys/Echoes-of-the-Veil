extends RefCounted

# Recorded one-shots (Kenney, CC0) and the ambient loop. See assets/ASSETS.md.
const TAKES := {"step_stone":5,"step_earth":5,"blow_metal":3,"blow_body":3,"parry":3,"echo":3,
	"fall":3,"swing":2,"cloth":4,"open":1,"close":1,"page":1,"coins":1,"latch":1,"draw":1,"bell":1,"click":1,"flesh":3,"sever":2,"gush":2,"howl":1,"heart":1,"whistle":1}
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

static func play(parent: Node,id: String,volume:=0.,pitch:=1.,spread:=.06):
	var player := AudioStreamPlayer.new()
	player.stream = take(id)
	player.volume_db = volume
	player.pitch_scale = pitch*randf_range(1.-spread,1.+spread)
	parent.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

static func at(parent: Node3D,place: Vector3,id: String,volume:=0.,pitch:=1.):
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
	return "step_stone" if absf(place.x-.62*sin(place.z*.27))<2.1 or place.z< -300. else "step_earth"
