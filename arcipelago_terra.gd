extends "res://reame_terra.gd"

# Le Affiorate: islands that came up north of the lake the year the sea went
# away. The water of that sea is here. One walks from island to island on
# tongues of sand, knee-deep at most; where it is deeper nobody passes.
const PIER := Vector2(-176,110)
const LANDING := Vector2(-160,108)
const TOWN := Vector2(-84,60)
# The wreckers' place, see arcipelago_vita.gd.
const FALSE_LIGHT := Vector2(112,-58)
const TRUE_LIGHT := Vector2(154,96)
# An island that is a back.
const SHELL := Vector2(-122,-66)
const HEAD := Vector2(-163,-80)
const RING := Vector2(-18,-112)
const ROCK := Vector2(-52,122)
# The level of the water, and how deep one can wade.
const SEA := -.3
const WADE := -.72
const BED := -3.2
# Middle, radius, height.
const ISLES := [[LANDING,25.,1.4],[TOWN,42.,1.9],[Vector2(28,16),56.,5.2],[TRUE_LIGHT,36.,4.6],[FALSE_LIGHT,35.,2.2],[SHELL,42.,6.4],[RING,33.,2.8],
	[Vector2(166,-132),32.,3.2],[Vector2(16,128),34.,2.8],[Vector2(98,144),22.,1.8],[Vector2(-184,12),23.,2.4],[Vector2(187,10),23.,2.6],[Vector2(64,-118),23.,2.],
	[Vector2(-60,-10),22.,1.6],[Vector2(-142,-140),25.,3.],[ROCK,9.,1.5],[HEAD,9.,.9],
	# Banks where the tongues of sand widen.
	[Vector2(-28,29),12.,.9],[Vector2(-51,36),11.,.9],[Vector2(60,-10),12.,.9],[Vector2(83,-33),11.,.9],[Vector2(114,-125),13.,.9],[Vector2(-91,-35),12.,.9],[Vector2(-40,-60),11.,.9],[Vector2(161,-25),11.,.9],[Vector2(-20,123),12.,.9]]
# Those that touch the row being worked out.
var row_z := INF
var close_ := []

func _init():
	super(4,6311)
	fixed = {0:1.2,1:1.9,2:2.2,3:4.2,4:2.4,5:1.3,6:.7}
	paths = [
		[LANDING,Vector2(-136,98),Vector2(-114,64),TOWN],
		[TOWN,Vector2(-56,38),Vector2(-28,30),Vector2(4,28),Vector2(28,16)],
		[Vector2(28,16),Vector2(58,-8),Vector2(82,-34),FALSE_LIGHT+Vector2(-13,3)],
		[Vector2(28,16),Vector2(64,42),Vector2(104,68),TRUE_LIGHT+Vector2(-13,-6)],
		[TRUE_LIGHT+Vector2(-2,-14),Vector2(172,50),Vector2(187,10),Vector2(162,-26),FALSE_LIGHT+Vector2(12,6)],
		[TOWN,Vector2(-78,92),ROCK+Vector2(-9,-6)],
		[ROCK+Vector2(-9,-6),ROCK+Vector2(-1,-14),Vector2(-20,122),Vector2(16,128),Vector2(56,140),Vector2(98,144),Vector2(130,124),TRUE_LIGHT+Vector2(-13,-6)],
		[Vector2(4,28),Vector2(12,56),Vector2(18,92),Vector2(16,128)],
		[Vector2(4,28),Vector2(-30,4),Vector2(-60,-10),Vector2(-92,-36),SHELL,Vector2(-134,-104),Vector2(-142,-140)],
		[SHELL,Vector2(-146,-74),HEAD+Vector2(7,3)],
		[Vector2(-60,-10),Vector2(-40,-60),RING,Vector2(24,-120),Vector2(64,-118),Vector2(114,-126),Vector2(166,-132)],
		[Vector2(166,-132),Vector2(152,-96),FALSE_LIGHT+Vector2(12,-13)],
		[Vector2(-92,-36),Vector2(-142,-10),Vector2(-184,12)],
		[LANDING,Vector2(-176,62),Vector2(-184,12)],
		# So that every way is one with the others.
		[TRUE_LIGHT+Vector2(-13,-6),TRUE_LIGHT+Vector2(-2,-14)],
		[FALSE_LIGHT+Vector2(-13,3),FALSE_LIGHT+Vector2(12,6),FALSE_LIGHT+Vector2(12,-13)],
	]
	level = [Vector3(LANDING.x,LANDING.y,9),Vector3(TOWN.x,TOWN.y,26),Vector3(FALSE_LIGHT.x,FALSE_LIGHT.y,17),Vector3(TRUE_LIGHT.x,TRUE_LIGHT.y,9),Vector3(RING.x,RING.y,15),Vector3(ROCK.x,ROCK.y,5),Vector3(HEAD.x+8.,HEAD.y+4.,5)]
	for p in [Vector2(16,128),Vector2(98,144),Vector2(-184,12),Vector2(187,10),Vector2(64,-118),Vector2(-60,-10),Vector2(-142,-140),Vector2(166,-132),Vector2(40,-4),Vector2(4,28)]:
		fixed[level.size()] = 1.5
		level.append(Vector3(p.x,p.y,8))
	fixed[level.size()-1] = 2.4
	fixed[level.size()-2] = 3.6

func raw(x: float,z: float) -> float:
	var n := noise.get_noise_2d(x*1.6,z*1.6)
	var fine := detail.get_noise_2d(x,z)
	var h := BED+n*.6
	if z!=row_z:
		row_z = z
		close_ = ISLES.filter(func(one): return absf(one[0].y-z)<one[1]*1.4+2.)
	for one in close_:
		var d: float = Vector2(x,z).distance_to(one[0])/one[1]+n*.34+fine*.05
		if d>1.25:
			continue
		var top: float = .75+(one[2]-.75)*(1.-smoothstep(.12,.86,d))+n*1.1*(1.-smoothstep(.3,.9,d))+fine*.35
		h = maxf(h,lerpf(top,BED,smoothstep(.72,1.22,d)))
	return h

# Tongues of sand, wide enough for two.
func along(_x: float,_z: float,h: float,walked: float) -> float:
	return lerpf(h,maxf(h,.12),smoothstep(.02,.4,walked))

func deck(x: float,z: float,h: float) -> float:
	if absf(z-PIER.y)<1.5 and x<PIER.x+13. and x>PIER.x-7.:
		return maxf(h,.32)
	return h

# Whoever would go too deep goes along the shore instead.
func hold(before: Vector3,target: Vector3) -> Vector3:
	var p := super.hold(before,target)
	if p.y>=WADE:
		return p
	for q in [Vector3(p.x,0,before.z),Vector3(before.x,0,p.z)]:
		if at(q.x,q.z)>=WADE:
			q = super.hold(before,q)
			if q.y>=WADE:
				return q
	if at(before.x,before.z)>=WADE:
		# Along a stone at the edge of the water, on the dry side.
		var step := (target-before).slide(Vector3.UP)
		for turn in [.8,-.8,1.6,-1.6]:
			var q := super.hold(before,before+step.rotated(Vector3.UP,turn))
			if q.y>=WADE:
				return q
		return on(before.x,before.z)
	# Out of the water by the shortest way.
	var here := Vector2(p.x-C.x,p.z-C.z)
	var near := nearest(here)
	while at(C.x+here.x,C.z+here.y)<WADE and here.distance_to(near[0])>1.:
		here = here.move_toward(near[0],.5)
	return spot(here)

# Track, moss, and the plates of the great shell.
func tint(x: float,z: float,walked: float) -> Color:
	return Color(walked,smoothstep(-.2,.25,noise.get_noise_2d(x*1.4+800.,z*1.4)),1.-smoothstep(30.,44.,Vector2(x,z).distance_to(SHELL)))

func nearest(p: Vector2) -> Array:
	var best: Array = ISLES[0]
	for one in ISLES:
		if p.distance_to(one[0])-one[1]<p.distance_to(best[0])-best[1]:
			best = one
	return best

# Whether one can go straight there without swimming.
func dry(a: Vector2,b: Vector2) -> bool:
	var n := ceili(a.distance_to(b)/2.)
	for i in n+1:
		var p := a.lerp(b,float(i)/maxi(1,n))
		if at(C.x+p.x,C.z+p.y)<WADE:
			return false
	return true

# Between islands nobody cuts a corner: first onto the nearest track, then
# along it to the end that is closer to the goal.
func way(here: Vector3,goal: Vector3) -> Vector3:
	var a := Vector2(here.x-C.x,here.z-C.z)
	var b := Vector2(goal.x-C.x,goal.z-C.z)
	if a.distance_to(b)<60. and dry(a,b):
		return goal
	if nodes.is_empty():
		super.way(C,C+Vector3(0,0,60))
	var last := 0
	for i in nodes.size():
		if nodes[i].distance_to(b)<nodes[last].distance_to(b):
			last = i
	# This works out how far every corner is from the goal, "left_".
	if last!=goal_node:
		super.way(spot(nodes[last]+Vector2(40,0)),spot(nodes[last]))
	var least := INF
	var end := last
	var foot := a
	for i in nodes.size():
		for k in links[i]:
			var q := Geometry2D.get_closest_point_to_segment(a,nodes[i],nodes[k])
			var far: float = 3.*a.distance_to(q)+left_[i]+q.distance_to(nodes[i])
			if far<least and (a.distance_to(q)<4. or dry(a,q)):
				least = far
				end = i
				foot = q
	if is_inf(least):
		# Inside a bend of the shore: back onto the island first.
		return spot(nearest(a)[0])
	if a.distance_to(foot)>3.:
		return spot(foot)
	if a.distance_to(nodes[end])<2.6:
		if end==last:
			return goal
		end = ahead[end]
	return spot(nodes[end])
