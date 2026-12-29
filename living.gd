extends RefCounted

# What a living region needs besides its own story: a clock, the list of who
# has fallen and when somebody may take that place, and the memory of what has
# already happened there. It knows nothing of Valbruma: another land makes one
# of these for itself and gives it its own keys. Time is time spent playing,
# never the clock of the computer, so it works without a network and cannot be
# moved forward by changing the date.
const HOUR := 50.
const DAY := 24.
# Shortest and longest wait, in seconds, before an empty place is taken again.
# INF never comes back by itself: the story decides. This is the only table to
# change to make a land busier or quieter; "tempo" stretches all of it at once.
const WAITS := {
	"comune":[600.,1200.],
	"predatore":[1200.,2400.],
	"banditi":[900.,1800.],
	"velo":[1500.,2700.],
	"missione":[INF,INF],
	"unico":[INF,INF],
	"erbe":[900.,1500.]
}
# Nobody comes back where the hero can see it: a figure is drawn within 46 m.
const SIGHT := 48.
const NEVER := 1e9
var tempo := 1.
var hour := 8.
var days := 0
# Seconds left, by key. A key that is not here is free.
var rests := {}
# The last events, the most recent at the end.
var past := []
var rng := RandomNumberGenerator.new()

func _init(seed_value:=0):
	if seed_value:
		rng.seed = seed_value
	else:
		rng.randomize()

func tick(dt: float):
	hour += dt/HOUR
	if hour>=DAY:
		hour -= DAY
		days += 1
	for key in rests.keys():
		if rests[key]>=NEVER:
			continue
		rests[key] -= dt
		if rests[key]<=0.:
			rests.erase(key)

func rest(key: int,kind: String,share:=1.):
	var span: Array = WAITS[kind]
	rests[key] = NEVER if is_inf(span[0]) else rng.randf_range(span[0],span[1])*tempo*share

func vacant(key: int) -> bool:
	return not rests.has(key)

func forget(from: int,to: int):
	for key in rests.keys():
		if key>=from and key<=to:
			rests.erase(key)

# 0 in full daylight, 1 in the middle of the night.
func night() -> float:
	return smoothstep(18.5,21.5,hour)+1.-smoothstep(4.8,7.2,hour)

func between(from: float,to: float) -> bool:
	return hour>=from and hour<to if from<to else hour>=from or hour<to

# To the next time the clock shows that hour, and the waits with it.
func until(at: float):
	var gap := fposmod(at-hour,DAY)
	tick(gap*HOUR)

func note(id: String):
	past.append(id)
	if past.size()>12:
		past = past.slice(-12)

# One of these that did not happen lately, or nothing. Where little can happen
# it looks less far back, or the land would fall silent for ever: only the
# very last one never comes twice in a row.
func fresh(ids: Array,back:=3) -> String:
	for k in range(back,0,-1):
		var list := ids.filter(func(id): return id not in past.slice(-k))
		if list:
			return list[rng.randi()%list.size()]
	return ""

# Two decimals: a number with all of its digits changes its last one on the way
# through the file of a character, and the two copies would not be the same.
static func short(n: float) -> float:
	return snappedf(n,.01)

func store() -> Dictionary:
	var left := {}
	for key in rests:
		left[key] = short(minf(rests[key],NEVER))
	return {"hour":short(hour),"days":days,"rests":left,"past":past.duplicate()}

func restore(data):
	if not data is Dictionary:
		return
	var h = data.get("hour",8.)
	hour = clampf(h,0.,23.99) if h is float and is_finite(h) else 8.
	var d = data.get("days",0)
	days = clampi(d,0,99999) if d is int else 0
	rests = {}
	var list = data.get("rests",{})
	if list is Dictionary:
		for key in list:
			if key is int and list[key] is float and list[key]>0. and rests.size()<400:
				rests[key] = minf(list[key],NEVER)
	past = []
	var was = data.get("past",[])
	if was is Array:
		past = was.filter(func(id): return id is String).slice(-12)
