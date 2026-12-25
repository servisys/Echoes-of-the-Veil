extends RefCounted

# Monte Corvo, west of the open lands. One path climbs it like the thread of a
# screw, a little more than twice around, from the foot in the north east to
# the top; a steeper one comes up from the delta. Everything is a formula, so
# lande_terra.gd can ask for the height of any point.
const MIDDLE := Vector2(-470,38)
const WIDE := Vector2(122,72)
const FIRST := .6981317
const TURN := 13.3517688
const NARROW := .9
const LOW := 10.2
const TOP := 92.
const STEPS := 372
# Here the open lands end and the mountain begins.
const EDGE := -334.
# The river is born under the fall.
const POOL := -374.
const FALL := 22.7
# Above this height there is snow.
const SNOW := 58.
# The pilgrims' way: place and height.
const PILGRIMS := [Vector3(-318,3.8,97),Vector3(-336,2.7,99),Vector3(-360,11.5,105),Vector3(-392,20.5,109),Vector3(-424,31,110),Vector3(-448,38.5,108),Vector3(-462,42.6,103),Vector3(-476,46,97.5),Vector3(-489,47.3,90.4)]
static var line := PackedVector3Array()
static var stairs := PackedVector3Array()
var noise := FastNoiseLite.new()

func _init():
	noise.seed = 9
	noise.frequency = .042
	noise.fractal_octaves = 3
	if line.is_empty():
		var length := 0.
		var gone := PackedFloat32Array([0.])
		for i in range(1,STEPS+1):
			length += ring(float(i)/STEPS).distance_to(ring(float(i-1)/STEPS))
			gone.append(length)
		for i in STEPS+1:
			var p := ring(float(i)/STEPS)
			line.append(Vector3(p.x,LOW+(TOP-LOW)*gone[i]/length,p.y))
		for k in PILGRIMS.size()-1:
			var n := ceili(PILGRIMS[k].distance_to(PILGRIMS[k+1])/2.)
			for i in n:
				stairs.append(PILGRIMS[k].lerp(PILGRIMS[k+1],float(i)/n))
		stairs.append(PILGRIMS[-1])

static func ring(t: float,aside:=0.) -> Vector2:
	var a := FIRST+TURN*t
	var r := 1.-NARROW*t
	return MIDDLE+Vector2(cos(a)*(WIDE.x*r+aside),-sin(a)*(WIDE.y*r+aside))

static func tall(t: float) -> float:
	var at := clampf(t,0.,1.)*STEPS
	var i := mini(int(at),STEPS-1)
	return lerpf(line[i].y,line[i+1].y,at-i)

static func within(p: Vector3) -> bool:
	return p.x<EDGE and p.x> -614. and p.z> -42. and p.z<118.

# "ground" is what the lands would be here without the mountain.
func height(x: float,z: float,ground: float) -> float:
	var away := Vector2((x-MIDDLE.x)/WIDE.x,-(z-MIDDLE.y)/WIDE.y)
	var r := away.length()
	var turn := fposmod(away.angle()-FIRST,TAU)/TURN
	var lap := TAU/TURN
	var h := TOP
	# From outside inwards: between which two turns of the path are we?
	for k in range(-1,3):
		var t := turn+k*lap
		if r>=1.-NARROW*t or t>1.:
			var outer := t-lap
			var a: float = tall(outer) if outer>=0. else ground
			var b := tall(minf(t,1.))
			var r1 := 1.-NARROW*outer
			var r2 := 1.-NARROW*minf(t,1.)
			if k==-1 or r>r1:
				h = ground
			else:
				var f := clampf((r1-r)/maxf(.001,r1-r2),0.,1.)
				var g := smoothstep(.15,.72,f)
				var rough := noise.get_noise_2d(x,z)
				h = lerpf(a,b,g)+rough*26.*g*(1.-g)
				# The rock stands in steps.
				h += 1.6*sin(h*.9+rough*5.)*4.*g*(1.-g)
			break
	h = gorge(x,z,h)
	for i in range(0,stairs.size(),1):
		var gap := Vector2(stairs[i].x-x,stairs[i].z-z).length()
		if gap<7.:
			best_gap = minf(best_gap,gap)
	if best_gap<7.:
		h = lerpf(step_height(x,z),h,smoothstep(2.4,7.,best_gap))
	best_gap = 99.
	return h

var best_gap := 99.

func step_height(x: float,z: float) -> float:
	var sum := 0.
	var weight := 0.
	for p in stairs:
		var d := Vector2(p.x-x,p.z-z).length()
		if d<8.:
			var w := 1./(.3+d*d)
			sum += p.y*w
			weight += w
	return sum/weight

# Where the water falls, the rock is cut straight down.
func gorge(x: float,z: float,h: float) -> float:
	if x<-420. or x>EDGE-4.:
		return h
	var gap := absf(z-FALL)
	if gap<11.:
		var floor_ := lerpf(-1.8,-.2,smoothstep(4.,8.,gap))
		if x>POOL:
			return lerpf(minf(h,floor_),h,smoothstep(6.5,11.,gap))
		# The lip keeps the height of the ledge behind it.
		if x> -396.:
			return lerpf(maxf(h,brim(x)),h,smoothstep(5.,11.,gap))
	return h

static func brim(x: float) -> float:
	return lerpf(56.,60.3,clampf((POOL-x)/22.,0.,1.))

# ---------------------------------------------------------------- the way

# Nearest place on one of the two paths: which, and where.
static func nearest(p: Vector3) -> Array:
	var best := INF
	var out := [0,0]
	for k in 2:
		var path := line if k==0 else stairs
		for i in path.size():
			var d := path[i].distance_squared_to(p)
			if d<best:
				best = d
				out = [k,i]
	return out+[sqrt(best)]

# Index on the main path where the pilgrims arrive.
static func meeting() -> int:
	var best := 0
	for i in line.size():
		if line[i].distance_squared_to(stairs[-1])<line[best].distance_squared_to(stairs[-1]):
			best = i
	return best

static func foot(near_: Vector3) -> Vector3:
	return stairs[0] if near_.z>FALL+4. else Vector3(-346,11.4,-6)

# The next point from here to goal, both on the mountain or one of them at
# its foot. The paths are followed; the last steps go straight.
static func way(here: Vector3,goal: Vector3) -> Vector3:
	var from := nearest(here)
	var to := nearest(goal)
	var meet := meeting()
	if not within(goal):
		# Down by the path that ends on the side of the goal.
		to = [1,0,0.] if goal.z>FALL and (from[0]==1 or from[1]>meet/2) else [0,0,0.]
		if from[0]==to[0] and from[1]<4:
			return goal if to[0]==1 else Vector3(-346,11.4,-6)
	elif here.distance_to(goal)<5. or from[0]==to[0] and absi(from[1]-to[1])<4:
		return goal
	var path := line if from[0]==0 else stairs
	var target: int = to[1] if from[0]==to[0] else (meet if from[0]==0 else stairs.size()-1)
	if from[0]!=to[0] and absi(target-from[1])<3:
		# Change from one path to the other.
		if from[0]==0:
			return stairs[-6]
		return line[clampi(to[1],meet-3,meet+3)]
	if from[2]>4.5:
		return path[from[1]]
	return path[clampi(target,from[1]-3,from[1]+3)]
