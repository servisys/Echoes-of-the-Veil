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

func singing() -> bool:
	return wind>0. and chant!=""

func heavy() -> bool:
	return wind>0. and chant==""

# What is being prepared, in one or two words.
func verse() -> String:
	return chant if chant else call("cue").get_slice(" • ",0)

# Whether the chant wounds, or only helps who sings it.
func bites() -> bool:
	return true

# How dangerous a wound of this enemy is, beside the ordinary one.
func force_() -> float:
	return .33 if light else (1.5 if chant else 1.35)

func age(dt: float):
	light = false
	fading = maxf(0.,fading-dt)
	if fading<=0.:
		cracks = 0
	beat = maxf(0.,beat-dt)

func open_up():
	call("stagger")
	root = maxf(root,OPEN)
