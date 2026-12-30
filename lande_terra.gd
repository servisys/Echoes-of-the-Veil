extends RefCounted

# The open lands on both sides of the road: height of the ground, river,
# tracks and what stands in the way. The road itself, 13 metres each side,
# stays level and where it always was, so no place of the story moves.
const EDGE := 14.
const Monte = preload("res://monte_terra.gd")
const Cenere = preload("res://cenere_terra.gd")
const Sale = preload("res://sale_terra.gd")
const Viva = preload("res://valbruma_terra.gd")
const Valle = preload("res://valle_terra.gd")
const WIDE := 334.
# In the west the ground goes on, for the mountain.
const WEST := -614.
# How far one can walk, east and west, and towards the cliffs.
const REACH := 326.
const FAR_WEST := -603.
# The chart begins with the ash lands; the green ones begin at RIM.
const NORTH := -162.
const RIM := -42.
# They end at SOUTH; the salt lands follow, and the chart ends with them.
const SOUTH := 118.
const LAST := 198.
const UP := -38.
const DOWN := 114.
const CELL := 2.
const COLUMNS := 475
const ROWS := 181
const CHUNK := 20
# The ridge of Alise stands like a table in the eastern land.
const TABLE := Rect2(13.,37.4,49.4,27.)
# Where the river can be crossed: x, half width. The first is the old bridge.
const CROSSINGS := [Vector2(0,2.),Vector2(-92,3.6),Vector2(100,2.1),Vector2(-264,3.6),Vector2(264,2.1)]
const FORDS := [-92.,-264.]
const BRIDGES := [100.,264.]
# Where one leaves the road: side and z.
const GATES := [Vector2(-1,22.6),Vector2(1,19.6),Vector2(-1,50.),Vector2(-1,79.5),Vector2(1,79.5)]
const TRACKS := [
	[Vector2(-13,22.4),Vector2(-28,17),Vector2(-46,13.5),Vector2(-62,3),Vector2(-78,-2),Vector2(-98,-13)],
	[Vector2(-62,3),Vector2(-60,-10),Vector2(-62,-21)],
	[Vector2(-78,-2),Vector2(-100,7),Vector2(-122,8),Vector2(-138,12)],
	[Vector2(-100,7),Vector2(-94,20),Vector2(-92,30),Vector2(-92,50),Vector2(-88,60),Vector2(-94,66)],
	[Vector2(13,19.6),Vector2(30,13),Vector2(62,9.5),Vector2(84,4),Vector2(98,8),Vector2(100,13),Vector2(100,32),Vector2(100,62)],
	[Vector2(84,4),Vector2(100,-6),Vector2(112,-10)],
	[Vector2(98,8),Vector2(124,4),Vector2(146,10)],
	[Vector2(84,4),Vector2(86,-12),Vector2(92,-26)],
	[Vector2(30,13),Vector2(33,0),Vector2(40,-14)],
	[Vector2(13,79.5),Vector2(32,82),Vector2(50,81),Vector2(74,83),Vector2(100,90)],
	[Vector2(74,83),Vector2(88,70),Vector2(100,62),Vector2(122,54),Vector2(136,64),Vector2(148,74)],
	[Vector2(-13,50),Vector2(-30,53),Vector2(-46,60.5),Vector2(-70,65),Vector2(-94,66),Vector2(-126,62)],
	[Vector2(-70,65),Vector2(-60,80),Vector2(-60,92)],
	[Vector2(-60,80),Vector2(-32,83),Vector2(-13,79.5)],
	[Vector2(-94,66),Vector2(-120,84),Vector2(-148,98)],
	# The far lands: high wood, plain, delta and hills.
	[Vector2(-138,12),Vector2(-156,4),Vector2(-176,0),Vector2(-194,-1),Vector2(-216,0),Vector2(-238,4),Vector2(-258,10),Vector2(-264,18),Vector2(-264,31),Vector2(-264,54)],
	[Vector2(-216,0),Vector2(-230,-11),Vector2(-243,-18)],
	[Vector2(-258,10),Vector2(-280,7),Vector2(-292,4)],
	[Vector2(-280,7),Vector2(-296,-11),Vector2(-308,-22)],
	[Vector2(146,10),Vector2(158,3),Vector2(176,0),Vector2(196,3),Vector2(222,2),Vector2(244,4),Vector2(262,8),Vector2(264,13),Vector2(264,32),Vector2(263,41),Vector2(256,50)],
	[Vector2(176,0),Vector2(180,-12),Vector2(184,-18)],
	[Vector2(222,2),Vector2(236,-9),Vector2(252,-15)],
	[Vector2(262,8),Vector2(282,4),Vector2(296,-3),Vector2(306,-14),Vector2(311,-21)],
	[Vector2(148,74),Vector2(166,70),Vector2(186,65),Vector2(204,62),Vector2(226,58),Vector2(256,50)],
	[Vector2(226,58),Vector2(230,72),Vector2(234,86)],
	[Vector2(186,65),Vector2(184,80),Vector2(184,93)],
	[Vector2(256,50),Vector2(274,60),Vector2(290,76),Vector2(303,88),Vector2(309,94)],
	[Vector2(-148,98),Vector2(-166,92),Vector2(-184,83),Vector2(-198,73),Vector2(-214,61),Vector2(-236,60),Vector2(-264,54)],
	[Vector2(-184,83),Vector2(-187,95)],
	[Vector2(-198,73),Vector2(-188,59),Vector2(-184,50)],
	[Vector2(-236,60),Vector2(-233,78),Vector2(-242,92),Vector2(-246,98)],
	[Vector2(-264,54),Vector2(-286,64),Vector2(-299,82),Vector2(-307,92),Vector2(-318,97)],
	[Vector2(-280,7),Vector2(-290,14),Vector2(-312,12),Vector2(-330,4),Vector2(-346,-6),Vector2(-362,-8),Vector2(-377,-8)],
]
# Level ground for houses, camps and fires: place and radius.
const PADS := [
	Vector3(-46,7,7),Vector3(-104,-18,10),Vector3(-140,14,7),Vector3(-62,-26,8),Vector3(-80,-20,6),
	Vector3(62,1,9),Vector3(112,-14,10),Vector3(148,12,7),Vector3(92,-31,7.5),Vector3(40,-19,6),
	Vector3(-46,57,8),Vector3(-98,72,10),Vector3(-150,100,7),Vector3(-130,60,9),Vector3(-60,96,6.5),
	Vector3(50,88,8),Vector3(102,94,10),Vector3(126,50,9),Vector3(150,76,7),Vector3(78,104,6),
	Vector3(-200,-9,8),Vector3(-252,-22,10),Vector3(-300,4,9),Vector3(-312,-25,7),Vector3(-232,17,7),Vector3(-168,-22,6),
	Vector3(206,-6,9),Vector3(262,-17,10),Vector3(300,8,8),Vector3(314,-25,7),Vector3(184,-23,6),
	Vector3(-206,64,8),Vector3(-250,76,8),Vector3(-312,96,7),Vector3(-181,46,6),Vector3(-187,99,5),Vector3(-248,102,5),Vector3(-290,54,5),
	Vector3(206,72,9),Vector3(236,94,10),Vector3(284,58,8),Vector3(312,98,7),Vector3(184,99,7),
	# On the mountain.
	Vector3(-350,-17,8),Vector3(-512,-32,6),Vector3(-575,28,6.5),Vector3(-519,91,5),Vector3(-384,42,5),Vector3(-452,-8,5.5),Vector3(-527,42,5),Vector3(-469,33,7),
]
var heights := PackedFloat32Array()
var tracks := PackedFloat32Array()
# The paths as they were before living Valbruma: woods and vines grow by these.
var elder := PackedFloat32Array()
var rude := PackedFloat32Array()
# What a walker bumps into, by cells of six metres.
var walls := {}
var chart: ImageTexture
# Rock too steep for feet and hooves.
var steep := PackedByteArray()
var monte := Monte.new()
var noise := FastNoiseLite.new()
var detail := FastNoiseLite.new()

func _init():
	noise.seed = 71
	noise.frequency = .0125
	noise.fractal_octaves = 3
	detail.seed = 12
	detail.frequency = .045
	detail.fractal_octaves = 2
	var pads := []
	var level: Array = PADS+Cenere.PADS+Sale.PADS
	for p in level:
		pads.append(raw(p.x,p.y))
	for one in Viva.PADS+Valle.PADS:
		level.append(Vector3(one[0].x,one[0].y,one[1]))
		pads.append(raw(one[0].x,one[0].y) if is_inf(one[2]) else one[2])
	heights.resize(COLUMNS*ROWS)
	rude.resize(COLUMNS*ROWS)
	var last_pad := level.size()-Viva.PADS.size()-Valle.PADS.size()
	tracks.resize(COLUMNS*ROWS)
	trace(TRACKS)
	trace(Cenere.TRACKS)
	trace(Sale.TRACKS)
	trace([flat(monte.line,6),flat(monte.stairs,4)])
	elder = tracks.duplicate()
	trace(Viva.TRACKS)
	trace(Valle.TRACKS)
	var close := []
	for j in ROWS:
		var z := NORTH+j*CELL
		close.clear()
		for i in level.size():
			if absf(level[i].y-z)<level[i].z+9.:
				close.append(i)
		for i in COLUMNS:
			var x := WEST+i*CELL
			var h := 0.
			if absf(x)>=EDGE:
				h = raw(x,z)
				var before := INF
				for k in close:
					if k>=last_pad and is_inf(before):
						before = h
					var p: Vector3 = level[k]
					var d := Vector2(x-p.x,z-p.y).length()
					# Past z 119 the ground belongs to the salt road, level to the last inch.
					if d<p.z+9. and (k<last_pad or z<119.):
						h = lerpf(pads[k],h,smoothstep(p.z,p.z+9.,d))
				# Through the marsh the tracks run on low banks of earth.
				var walked := tracks[j*COLUMNS+i]
				rude[j*COLUMNS+i] = bank_up(h if is_inf(before) else before,x,z,elder[j*COLUMNS+i])
				if walked>0. and absf(z-river(x))>8. and (z<SOUTH or absf(x)>Sale.CLIFF):
					h = bank_up(h,x,z,walked)
				if x>15. and x<60.5 and z>39.5 and z<62.:
					h = -.6
			heights[j*COLUMNS+i] = h
	steep.resize(COLUMNS*ROWS)
	for j in range(int((RIM-NORTH)/CELL)+1,ROWS-1):
		for i in range(1,int((-326.-WEST)/CELL)):
			var s := j*COLUMNS+i
			var dx := (heights[s+1]-heights[s-1])*.25
			var dz := (heights[s+COLUMNS]-heights[s-COLUMNS])*.25
			steep[s] = int(dx*dx+dz*dz>.62)

func bank_up(h: float,x: float,z: float,walked: float) -> float:
	if walked>0. and absf(z-river(x))>8. and (z<SOUTH or absf(x)>Sale.CLIFF):
		return lerpf(h,maxf(h,.18),smoothstep(0.,.45,walked)*smoothstep(EDGE,EDGE+4.,absf(x)))
	return h

# Where the older scenery gives way to the living lands of the valley.
static func cleared(p: Vector2) -> bool:
	return Viva.clear(p) or Valle.clear(p)

static func flat(points: PackedVector3Array,every: int) -> Array:
	var out := []
	for i in range(0,points.size(),every):
		out.append(Vector2(points[i].x,points[i].z))
	out.append(Vector2(points[-1].x,points[-1].z))
	return out

# Distance from the nearest track becomes 1 on it and 0 three metres away.
func trace(lines: Array):
	for line in lines:
		for k in line.size()-1:
			var a: Vector2 = line[k]
			var b: Vector2 = line[k+1]
			var box := Rect2(a,Vector2.ZERO).expand(b).grow(4.)
			for j in range(maxi(0,int((box.position.y-NORTH)/CELL)),mini(ROWS,int((box.end.y-NORTH)/CELL)+2)):
				for i in range(maxi(0,int((box.position.x-WEST)/CELL)),mini(COLUMNS,int((box.end.x-WEST)/CELL)+2)):
					var p := Vector2(WEST+i*CELL,NORTH+j*CELL)
					var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))
					var slot := j*COLUMNS+i
					tracks[slot] = maxf(tracks[slot],1.-smoothstep(1.,3.6,d))

# The middle of the river. It leaves the straight line far from the bridge.
static func river(x: float) -> float:
	var far := minf(absf(x)-60.,292.)
	return 31.5+(-signf(x))*9.*sin(far/26.)*smoothstep(0.,35.,far) if far>0. else 31.5

func raw(x: float,z: float) -> float:
	if z<Cenere.MIDDLE-6.:
		return ashen(x,z)
	if z<RIM and x>Monte.EDGE:
		return lerpf(ashen(x,z),plain(x,z),smoothstep(Cenere.MIDDLE-6.,RIM,z))
	if z>Sale.MIDDLE+4. or z>SOUTH and x<=Monte.EDGE:
		return salted(x,z)
	if z>SOUTH-2. and x>Monte.EDGE:
		return lerpf(plain(x,z),salted(x,z),smoothstep(SOUTH-2.,Sale.MIDDLE+4.,z))
	if x<Monte.EDGE:
		var h := lerpf(plain(-334.+(x+334.)*.12,z),plain(x,z),.5)
		h = lerpf(plain(x,z),h,smoothstep(-334.,-350.,x))
		h = lerpf(h,monte.height(x,z,h),smoothstep(-334.,-344.,x))
		return h+maxf(0.,FAR_WEST-x)*1.1+maxf(0.,-36.-z)*.8+maxf(0.,z-112.)*.8
	return plain(x,z)

func ashen(x: float,z: float) -> float:
	return Cenere.height(x,z,noise.get_noise_2d(x,z),detail.get_noise_2d(x,z))

func salted(x: float,z: float) -> float:
	return Sale.height(x,z,noise.get_noise_2d(x,z),detail.get_noise_2d(x,z))

func plain(x: float,z: float) -> float:
	var out := absf(x)
	var ramp := smoothstep(EDGE,44.,out)
	var n := noise.get_noise_2d(x,z)
	var small := detail.get_noise_2d(x,z)
	var gap := absf(z-river(x))
	var south := z>river(x)
	var h := 0.
	if x<0. and not south:
		# The old pine wood climbs towards the west.
		h = 3.2+9.*n+.7*small+3.5*smoothstep(70.,160.,out)+3.*smoothstep(170.,300.,out)
	elif not south:
		h = 2.2+6.*n+.3*small+2.5*smoothstep(110.,150.,out)-1.5*smoothstep(170.,220.,out)
	elif x<0.:
		# Marsh: almost level, with pools.
		h = .5+1.1*n+3.6*(smoothstep(120.,152.,out)*smoothstep(192.,166.,out)+smoothstep(286.,310.,out))*smoothstep(70.,94.,z)
		h -= 2.1*smoothstep(.12,.34,small+.35*n)
	else:
		# Vineyards on broad steps.
		h = 3.+6.5*n
		var t := h/1.3
		h = lerpf(h,1.3*(floorf(t)+smoothstep(.55,1.,t-floorf(t))),.75)
	if h<-.1 and not (x<0. and south):
		h = maxf(-.35,-.1+.3*(h+.1))
	h *= ramp*smoothstep(8.,24.,gap)
	if gap<8.:
		var bed := lerpf(-1.8,0.,smoothstep(4.4,7.6,gap))
		for ford in FORDS:
			if absf(x-ford)<6.5:
				bed = maxf(bed,lerpf(-.78,-1.8,smoothstep(3.8,6.5,absf(x-ford))))
		h = bed
	if x>0.:
		h += maxf(0.,out-REACH+3.)*.9
	if out>18.:
		h += (maxf(0.,-35.-z)*.7+maxf(0.,z-111.)*.7)*smoothstep(18.,30.,out)
	return h

# Height under the feet, on the same triangles that are drawn.
# The far lands, by their number, once somebody has travelled there.
var beyond := {}
const DAWN := -2400.

func at(x: float,z: float) -> float:
	if z<DAWN:
		var far = beyond.get(int((DAWN-z)/600.))
		if far:
			return far.at(x,z)
	if absf(x)<EDGE or z<NORTH or z>LAST:
		return 0.
	for bridge in BRIDGES:
		if absf(x-bridge)<2.5:
			var d := absf(z-river(bridge))
			if d<9.5:
				return maxf(sample(x,z),deck(d))
	return sample(x,z)

static func deck(d: float) -> float:
	return 1.25*(1.-d*d/90.25)+.1

func sample(x: float,z: float,heights:=heights) -> float:
	var u := clampf((x-WEST)/CELL,0.,COLUMNS-1.001)
	var v := clampf((z-NORTH)/CELL,0.,ROWS-1.001)
	var i := int(u)
	var j := int(v)
	u -= i
	v -= j
	var a := heights[j*COLUMNS+i]
	var b := heights[j*COLUMNS+i+1]
	var c := heights[(j+1)*COLUMNS+i]
	if u+v<1.:
		return a+(b-a)*u+(c-a)*v
	var d := heights[(j+1)*COLUMNS+i+1]
	return d+(c-d)*(1.-u)+(b-d)*(1.-v)

func slope(x: float,z: float) -> Vector3:
	return Vector3(at(x-1.2,z)-at(x+1.2,z),2.4,at(x,z-1.2)-at(x,z+1.2)).normalized()

func track(x: float,z: float) -> float:
	if z<DAWN:
		var far = beyond.get(int((DAWN-z)/600.))
		if far:
			return far.track(x,z)
	if x>WIDE or x<WEST or z<NORTH or z>LAST:
		return 0.
	return tracks[roundi((z-NORTH)/CELL)*COLUMNS+roundi((x-WEST)/CELL)]

func worn(x: float,z: float) -> float:
	if x>WIDE or x<WEST or z<NORTH or z>LAST:
		return 0.
	return elder[roundi((z-NORTH)/CELL)*COLUMNS+roundi((x-WEST)/CELL)]

func sheer(x: float,z: float) -> bool:
	return x< -328. and x>WEST and z>NORTH and z<SOUTH and steep[roundi((z-NORTH)/CELL)*COLUMNS+roundi((x-WEST)/CELL)]>0

# From 0 to 1: how much of a cliff opens in front of who stands here.
func drop(p: Vector3,ahead: Vector3) -> float:
	if not Monte.within(p) or p.y<12.:
		return 0.
	var way_ := ahead.slide(Vector3.UP).normalized()
	var fall := INF
	for far in [16.,24.]:
		var q: Vector3 = p+way_*far
		fall = minf(fall,p.y-at(q.x,q.z))
	return smoothstep(8.,20.,fall)

func on(x: float,z: float) -> Vector3:
	return Vector3(x,at(x,z),z)

# ---------------------------------------------------------------- walking

static func within(p: Vector3) -> bool:
	return absf(p.x)>13. and p.x>WEST and p.x<WIDE and (p.z>RIM and p.z<SOUTH or Cenere.within(p) or Sale.within(p))

func block(p: Vector3,radius: float):
	var slot := Vector2i(floori(p.x/6.),floori(p.z/6.))
	if not walls.has(slot):
		walls[slot] = PackedVector3Array()
	walls[slot].append(Vector3(p.x,radius,p.z))

# Does something solid stand here?
func blocked(p: Vector3) -> bool:
	for i in range(floori((p.x-3.)/6.),floori((p.x+3.)/6.)+1):
		for j in range(floori((p.z-3.)/6.),floori((p.z+3.)/6.)+1):
			for w in walls.get(Vector2i(i,j),PackedVector3Array()):
				if Vector2(w.x-p.x,w.z-p.z).length()<w.y+.3:
					return true
	return false

# Keeps a step out of river, ridge, trunks and houses. "before" is on the map
# of the road and of the open lands, never on the ridge.
func hold(before: Vector3,p: Vector3) -> Vector3:
	var ash := before.z<Cenere.MIDDLE
	var salt := before.z>Sale.MIDDLE
	p.x = clampf(p.x,-REACH if ash or salt else FAR_WEST,REACH)
	var goal := p
	if salt and absf(p.x)>13.:
		if absf(before.x)<=13. and not (calm and Sale.breach(p.z)):
			p.x = clampf(p.x,-13.,13.)
		elif absf(p.x)<Sale.CLIFF:
			if absf(before.x)>=Sale.CLIFF and not Sale.breach(p.z):
				p.x = signf(p.x)*Sale.CLIFF
				p.z = clampf(p.z,Sale.NEAR,Sale.FAR)
			elif not Sale.breach(p.z):
				p.z = clampf(p.z,138.-Sale.BREACH,138.+Sale.BREACH) if before.z<150. else clampf(p.z,162.-Sale.BREACH,162.+Sale.BREACH)
		else:
			p.z = clampf(p.z,Sale.NEAR,Sale.FAR)
	if ash and absf(p.x)>13. and (p.z>Cenere.NEAR or p.z<Cenere.FAR):
		# Hills to the south, the walls of Senzavolto to the north.
		if absf(before.x)<=13.:
			p.x = clampf(p.x,-13.,13.)
		else:
			p.z = clampf(p.z,Cenere.FAR,Cenere.NEAR)
	elif not ash and not salt and absf(p.x)>13.:
		# The gates of north and south stay on the road.
		if p.z<UP or p.z>DOWN:
			if absf(before.x)<=13.:
				p.x = clampf(p.x,-13.,13.)
			else:
				p.z = clampf(p.z,UP,DOWN)
	if absf(p.x)>13.:
		if TABLE.has_point(Vector2(p.x,p.z)):
			if before.x<=13.:
				p.x = 13.
			elif before.x>=TABLE.end.x:
				p.x = TABLE.end.x
			else:
				p.z = TABLE.end.y
		p = bank(before,p)
	var slot := Vector2i(floori(p.x/6.),floori(p.z/6.))
	for j in range(slot.y-1,slot.y+2):
		for i in range(slot.x-1,slot.x+2):
			var list = walls.get(Vector2i(i,j))
			if list==null:
				continue
			for w: Vector3 in list:
				var gap := Vector2(p.x-w.x,p.z-w.z)
				if gap.length_squared()<w.y*w.y:
					gap = gap.normalized()*w.y if gap!=Vector2.ZERO else Vector2(w.y,0)
					p.x = w.x+gap.x
					p.z = w.z+gap.y
	if p.x< -328. and not sheer(before.x,before.z) and sheer(p.x,p.z):
		# Along the foot of the rock, or not at all.
		if not sheer(goal.x,before.z):
			return Vector3(goal.x,0,before.z)
		if not sheer(before.x,goal.z):
			return Vector3(before.x,0,goal.z)
		return Vector3(before.x,0,before.z)
	return p

func bank(before: Vector3,p: Vector3) -> Vector3:
	var mid := river(p.x)
	if absf(p.z-mid)>=7. or p.x<Monte.POOL-3.:
		return p
	for c in CROSSINGS:
		if absf(p.x-c.x)<c.y:
			return p
	var was := before.z-river(before.x)
	if absf(was)<6.9:
		# Already on a crossing: its sides hold.
		for c in CROSSINGS:
			if absf(before.x-c.x)<c.y+.4:
				p.x = clampf(p.x,c.x-c.y+.01,c.x+c.y-.01)
				return p
	p.z = mid+(7. if was>0. else -7.)
	return p

# ---------------------------------------------------------------- the way

# The next point of a walk in the open lands: over the nearest crossing,
# through the gates of the road and around the ridge.
func way(here: Vector3,goal: Vector3) -> Vector3:
	if Cenere.within(here) or Cenere.within(goal) and here.z<Cenere.MIDDLE:
		return through(here,goal,Cenere)
	if Sale.within(here) or Sale.within(goal) and here.z>Sale.MIDDLE:
		return through(here,goal,Sale)
	if Monte.within(here) and (here.x< -356. or here.x< -338. and here.z>Monte.FALL):
		return Monte.way(here,goal)
	if Monte.within(goal) and goal.x< -356.:
		var foot := Monte.foot(here)
		if here.distance_to(foot)<5. or here.x<foot.x+1. and absf(here.z-foot.z)<12.:
			return Monte.line[2] if foot.z<0. else Monte.stairs[4]
		goal = foot
	var a := here.z>river(here.x)
	var b := goal.z>river(goal.x)
	if a!=b or absf(here.z-river(here.x))<7.5:
		var best := INF
		var pass_ := CROSSINGS[0]
		for c in CROSSINGS:
			var middle := Vector2(c.x,river(c.x))
			var length := middle.distance_to(Vector2(here.x,here.z))+middle.distance_to(Vector2(goal.x,goal.z))
			if length<best:
				best = length
				pass_ = c
		var mid := river(pass_.x)
		var near_ := Vector3(pass_.x,0,mid+(9.5 if a else -9.5))
		var far := Vector3(pass_.x,0,mid+(9.5 if b else -9.5))
		if absf(here.x-pass_.x)<pass_.y and absf(here.z-mid)<11.:
			return on(far.x,far.z)
		goal = near_
	if (absf(here.x)<13.5)!=(absf(goal.x)<13.5) or here.x*goal.x<0. and absf(here.x)>13.5:
		var side := signf(here.x) if absf(here.x)>13.5 else signf(goal.x)
		var best := INF
		var gate := Vector2(side,20.)
		for g in GATES:
			if g.x!=side or (g.y>31.5)!=(here.z>river(here.x)):
				continue
			var length := absf(here.z-g.y)+absf(goal.z-g.y)+.3*absf(here.x-g.x*13.)
			if length<best:
				best = length
				gate = g
		if absf(here.x)<13.5:
			# Along the road first, then out between the houses.
			if absf(here.z-gate.y)>1.6 and absf(here.x)<9.:
				return Vector3(0,0,gate.y)
			return on(side*17.,gate.y)
		if absf(here.x)>18. or absf(here.z-gate.y)>2.:
			goal = on(side*16.,gate.y)
		else:
			return Vector3(0,0,gate.y)
	if here.x>13. and goal.x>13.:
		var table := TABLE.grow(1.)
		var p := Vector2(here.x,here.z)
		var q := Vector2(goal.x,goal.z)
		var corner := Vector2(table.end.x+1.5,table.end.y+1.5)
		if p.distance_to(corner)>2.5 and (p.x<table.end.x)!=(q.x<table.end.x) and (minf(p.y,q.y)<table.end.y) and minf(p.x,q.x)<table.end.x:
			for edge in [[table.position,Vector2(table.end.x,table.position.y)],[Vector2(table.position.x,table.end.y),table.end],[Vector2(table.end.x,table.position.y),table.end]]:
				if Geometry2D.segment_intersects_segment(p,q,edge[0],edge[1])!=null:
					return on(corner.x,corner.y)
	if here.x< -EDGE and goal.x< -EDGE and here.z<28.:
		var by := Valle.pass_by(Vector2(here.x,here.z),Vector2(goal.x,goal.z))
		goal = Vector3(by.x,goal.y,by.y)
	return Vector3(goal.x,at(goal.x,goal.z),goal.z) if absf(goal.x)>EDGE else goal

# The next point to walk to between two places on the same side of the ash
# lands, or of the salt lands: along the tracks when it is far, straight when it is near.
# Has the wind dropped? Told by salt_pass.gd.
var calm := false
var nodes := []
var links := []
var goal_node := -1
var ahead := []
var left_ := PackedFloat32Array()

func along(here: Vector3,goal: Vector3) -> Vector3:
	var a := Vector2(here.x,here.z)
	var b := Vector2(goal.x,goal.z)
	if a.distance_to(b)<24.:
		return goal
	if nodes.is_empty():
		for line in Cenere.TRACKS+Sale.TRACKS:
			var before := -1
			for p in line:
				var i := nodes.find(p)
				if i<0:
					i = nodes.size()
					nodes.append(p)
					links.append([])
				if before>=0:
					links[i].append(before)
					links[before].append(i)
				before = i
	var last := 0
	for i in nodes.size():
		if nodes[i].x*b.x>0. and nodes[i].distance_to(b)<nodes[last].distance_to(b) or nodes[last].x*b.x<0.:
			last = i
	if last!=goal_node:
		goal_node = last
		left_.resize(nodes.size())
		left_.fill(INF)
		left_[last] = 0.
		ahead.resize(nodes.size())
		var front := [last]
		while front:
			var i: int = front.pop_front()
			for k in links[i]:
				var far: float = left_[i]+nodes[i].distance_to(nodes[k])
				if far<left_[k]-.01:
					left_[k] = far
					ahead[k] = i
					front.append(k)
	var best := last
	var least := INF
	for i in nodes.size():
		var far: float = left_[i]+1.15*nodes[i].distance_to(a)
		if far<least:
			least = far
			best = i
	if nodes[best].distance_to(a)<4.5 and best!=last:
		best = ahead[best]
	# Past the last turn, or never closer to it than to the place itself.
	if best==last and (nodes[last].distance_to(a)<4.5 or a.distance_to(b)<nodes[last].distance_to(b)):
		return goal
	return on(nodes[best].x,nodes[best].y)

# In the ash or salt lands, from the road into them or back to it.
func through(here: Vector3,goal: Vector3,zone) -> Vector3:
	var out: bool = zone.within(here)
	if out and zone.within(goal) and here.x*goal.x>0.:
		return along(here,on(goal.x,goal.z))
	var side := signf(here.x) if out else signf(goal.x)
	var best := INF
	var gate: Vector2 = zone.GATES[0]
	for g in zone.GATES:
		if g.x!=side:
			continue
		var length := absf(here.z-g.y)+absf(goal.z-g.y)+.3*absf(here.x-g.x*13.)
		if length<best:
			best = length
			gate = g
	if out:
		if absf(here.x)>18. or absf(here.z-gate.y)>2.:
			return along(here,on(side*16.,gate.y))
		return Vector3(0,0,gate.y)
	if absf(here.z-gate.y)>1.6 and absf(here.x)<9.:
		return Vector3(0,0,gate.y)
	return on(side*17.,gate.y)

# ---------------------------------------------------------------- drawing

# Height, track, density of the grass and its kind, for shaders.
func survey(grass: Callable) -> ImageTexture:
	var img := Image.create_empty(COLUMNS,ROWS,false,Image.FORMAT_RGBAH)
	for j in ROWS:
		for i in COLUMNS:
			var x := WEST+i*CELL
			var z := NORTH+j*CELL
			var g: Vector2 = grass.call(x,z) if absf(x)>EDGE-1. else Vector2.ZERO
			img.set_pixel(i,j,Color(heights[j*COLUMNS+i],tracks[j*COLUMNS+i],g.x,g.y))
	chart = ImageTexture.create_from_image(img)
	return chart

func meshes(tint: Callable) -> Array[ArrayMesh]:
	var out: Array[ArrayMesh] = []
	for side in 2:
		for cx in 15 if side==0 else 8:
			for cz in ROWS/CHUNK:
				# North of the mountain there is nothing.
				if side==0 and cx<7 and (cz<3 or cz>6):
					continue
				var left := cx*CHUNK if side==0 else COLUMNS-1-160+cx*CHUNK
				out.append(patch(left,cz*CHUNK,tint))
	return out

func patch(left: int,top: int,tint: Callable) -> ArrayMesh:
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var index := PackedInt32Array()
	for j in CHUNK+1:
		for i in CHUNK+1:
			var c := left+i
			var r := top+j
			var x := WEST+c*CELL
			var z := NORTH+r*CELL
			var slot := r*COLUMNS+c
			points.append(Vector3(x,heights[slot],z))
			var w := heights[r*COLUMNS+maxi(0,c-1)]-heights[r*COLUMNS+mini(COLUMNS-1,c+1)]
			var n := heights[maxi(0,r-1)*COLUMNS+c]-heights[mini(ROWS-1,r+1)*COLUMNS+c]
			normals.append(Vector3(w,CELL*2.,n).normalized())
			# White means plain ground, as on every other floor.
			var t: Vector2 = tint.call(x,z)
			colors.append(Color(1.-tracks[slot],1.-t.x,1.-t.y))
	for j in CHUNK:
		for i in CHUNK:
			var a := j*(CHUNK+1)+i
			for k in [a,a+1,a+CHUNK+1,a+1,a+CHUNK+2,a+CHUNK+1]:
				index.append(k)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = index
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh
