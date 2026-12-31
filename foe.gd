extends RefCounted

# What every enemy of the solo game shares in the slow fight of duel.gd: the
# cracks opened in it, the light blow between two heavy ones, and the chant
# that some of them put in place of a heavy blow. In co-op nothing of this
# moves and the numbers stay at rest.
const SWING := .4
const LANDING := .27
# How long a chant that has been broken leaves its singer still.
const OPEN := 2.6
const SONG := 2.8
# Weight of a light blow, of a chant and of a heavy blow.
const LIGHT := .33
const SUNG := 1.5
const HEAVY := 1.35
var actor: Node3D
var wait := .15
var break_wait := 0.
var root := 0.
var wind := 0.
var cracks := 0
var fading := 0.
# Wounds too small to count alone, until they make a point of life.
var debt := 0.
# The wound of this frame is a light one.
var light := false
var beat := 1.4
var swing := 0.
# Name of the chant being sung.
var chant := ""
var blows := 0
# Level, gifts of a champion and what they remember: see ranks.gd. "burst" is
# how many cracks the blow of this moment has made explode.
var rank := 0
var gifts := []
var bare := 0.
var greeted := false
var burst := 0
var hurry := false
var aloft := false
# A chant of its own, in place of the one of its kind.
var song := []
# Its duty in the group and what goes with it: see tactics.gd.
var enlisted := false
var duty := 0
var spell := 0
var rage := 0.
var split := 0.
var warned := 0.
# Seconds for which it is out of the fight.
var apart := 0.
var plate_: MeshInstance3D
# The tactical combat, see war_rules.gd. Hate for the hero (0) and for each
# companion, whom it goes for, who has called it and for how long.
var hate := {}
var quarry := -1
var fixed_on := 0
var fixed_left := 0.
# What holds it, how used to it it is, what it suffers in spite of its size.
var held := {}
var tired := {}
var weak := []
var known_root := 0.
var hoarse := 0.
# Its spells: seconds before each can come back, the one being prepared, its
# line, whether nothing can interrupt it, whom it is for, how much it hurts.
var rests := {}
var weave := ""
var plan_ := []
var firm := false
# Seconds since it was last hurt: until then it does not give up so soon.
var pressed := 0.
var on := 0
var strain := 0.
# Nothing but an interruption breaks what a great one is preparing.
var stone := false

func singing() -> bool:
	return wind>0. and chant!=""

func heavy() -> bool:
	return wind>0. and chant==""

# What is being prepared, in one or two words.
func verse() -> String:
	return chant if chant else call("cue").get_slice(" • ",0)

# Whether the chant wounds, or only helps who sings it.
func bites() -> bool:
	return spell not in [1,4]

# Whoever takes turns with others gives its own up.
func turn_off():
	if get("turn")==true:
		set("turn",false)

# How dangerous a wound of this enemy is, beside the ordinary one.
func force_() -> float:
	return LIGHT if light else (SUNG if chant else HEAVY)

func age(dt: float):
	light = false
	strain = 0.
	fading = maxf(0.,fading-dt)
	if fading<=0.:
		cracks = 0
	beat = maxf(0.,beat-dt)

func open_up():
	call("stagger")
	root = maxf(root,OPEN)
