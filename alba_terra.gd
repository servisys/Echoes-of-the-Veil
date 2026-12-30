extends RefCounted

# The eastern shore of the lake, where it has been the same hour for a
# hundred years. Height of the ground, tracks and what stands in the way. It
# lies far north of everything else and is worked out in pieces while the
# black boat crosses the lake, so whoever never sails there waits for nothing.
const C := Vector3(0,0,-2700)
const WIDE := 220.
const LONG := 180.
const CELL := 2.
const COLUMNS := 221
const ROWS := 181
const CHUNK := 20
# How far one can walk from the middle.
const EAST := 206.
const FAR := 166.
const PIER := Vector2(-186,14)
# Everything below is measured from the middle of the land.
const TOWN := Vector2(-82,6)
const DIAL := Vector2(10,-112)
const GLASS := Vector2(28,118)
const NAVE := Vector2(130,-92)
const FACE := Vector2(150,22)
const HIVES := Vector2(-112,-92)
const BLOCK := Vector2(-56,106)
const HUT := Vector2(58,84)
const FARM := Vector2(176,98)
const STABLE := Vector2(-130,90)
const POND := Vector2(76,50)
# Where minutes are pawned, see alba_vita.gd.
const BANK := Vector2(-46,-92)
const TRACKS := [
	[Vector2(-184,14),Vector2(-150,12),Vector2(-118,8),Vector2(-82,6)],
	[Vector2(-82,6),Vector2(-50,0),Vector2(-22,-24),Vector2(0,-60),Vector2(10,-92),Vector2(10,-104)],
	[Vector2(-50,0),Vector2(-10,4),Vector2(40,-8),Vector2(90,2),Vector2(126,18),Vector2(140,20)],
	[Vector2(90,2),Vector2(100,-40),Vector2(104,-74),Vector2(106,-92),Vector2(112,-92)],
	[Vector2(-82,6),Vector2(-78,34),Vector2(-70,52),Vector2(-62,84),Vector2(-30,104),Vector2(8,113)],
	[Vector2(-62,84),Vector2(-58,98)],
	[Vector2(-62,84),Vector2(-98,88),Vector2(-122,88)],
	[Vector2(8,113),Vector2(40,92),Vector2(58,90),Vector2(100,88),Vector2(140,98),Vector2(170,100)],
	[Vector2(170,100),Vector2(182,66),Vector2(170,42),Vector2(158,32)],
	[Vector2(-82,6),Vector2(-92,-22),Vector2(-104,-58),Vector2(-110,-84),Vector2(-92,-118),Vector2(-64,-138)],
	[Vector2(10,-92),Vector2(46,-118),Vector2(70,-134),Vector2(120,-138),Vector2(178,-134)],
	[Vector2(-92,-22),Vector2(-126,-40),Vector2(-152,-56)],
	[Vector2(40,-8),Vector2(58,-26)],
	[Vector2(100,88),Vector2(100,118),Vector2(102,138)],
	[Vector2(-98,88),Vector2(-128,112),Vector2(-148,128)],
	[Vector2(-30,104),Vector2(-10,92),Vector2(-4,80)],
	[Vector2(100,-40),Vector2(140,-44),Vector2(176,-44)],
	[Vector2(0,-60),Vector2(-20,-80),BANK,Vector2(-76,-84),Vector2(-104,-58)],
]
# Level ground: place and radius.
const PADS := [
	Vector3(-82,6,31),Vector3(10,-112,16),Vector3(28,118,17),Vector3(130,-92,20),Vector3(150,22,21),
	Vector3(-112,-92,10),Vector3(-56,106,8),Vector3(58,84,8),Vector3(176,98,11),Vector3(-130,90,12),
	Vector3(-152,-58,8),Vector3(62,-32,8),Vector3(-4,80,6),Vector3(72,-138,9),Vector3(180,-46,9),Vector3(-150,130,9),
	Vector3(-60,-144,7),Vector3(184,-136,7),Vector3(102,144,7),Vector3(-176,-104,7),
	Vector3(-26,-66,6),Vector3(44,-70,7),Vector3(20,34,7),Vector3(120,58,7),Vector3(-140,-16,6),Vector3(-90,132,6),Vector3(-20,142,7),Vector3(150,136,7),
	Vector3(-46,-92,15),
]
var heights := PackedFloat32Array()
var tracks := PackedFloat32Array()
var walls := {}
var chart: ImageTexture
var pads := []
var noise := FastNoiseLite.new()
var detail := FastNoiseLite.new()

func _init():
	noise.seed = 1909
	noise.frequency = .011
	noise.fractal_octaves = 3
	detail.seed = 44
	detail.frequency = .05
	detail.fractal_octaves = 2
	heights.resize(COLUMNS*ROWS)
	tracks.resize(COLUMNS*ROWS)

static func within(at: Vector3) -> bool:
	return absf(at.z-C.z)<LONG+20. and absf(at.x)<WIDE+30.

# The line of the water, in the west.
static func shore(z: float) -> float:
	return -187.+7.*sin(z/29.+.4)+4.*sin(z/11.)-9.*exp(-pow((z-PIER.y)/17.,2.))

static func brook(x: float) -> float:
	return 56.+10.*sin(x/38.)

# -------------------------------------------------- worked out in pieces

func trace():
	for line in TRACKS:
		for k in line.size()-1:
			var a: Vector2 = line[k]
			var b: Vector2 = line[k+1]
			var box := Rect2(a,Vector2.ZERO).expand(b).grow(4.)
			for j in range(maxi(0,int((box.position.y+LONG)/CELL)),mini(ROWS,int((box.end.y+LONG)/CELL)+2)):
				for i in range(maxi(0,int((box.position.x+WIDE)/CELL)),mini(COLUMNS,int((box.end.x+WIDE)/CELL)+2)):
					var p := Vector2(i*CELL-WIDE,j*CELL-LONG)
					var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))
					tracks[j*COLUMNS+i] = maxf(tracks[j*COLUMNS+i],1.-smoothstep(1.1,3.8,d))
	for p in PADS:
		pads.append(raw(p.x,p.y))

func rise(first: int,last: int):
	var close := []
	for j in range(first,mini(last,ROWS)):
		var z := j*CELL-LONG
		close.clear()
		for i in PADS.size():
			if absf(PADS[i].y-z)<PADS[i].z+11.:
				close.append(i)
		for i in COLUMNS:
			var x := i*CELL-WIDE
			var h := raw(x,z)
			for k in close:
				var p: Vector3 = PADS[k]
				var d := Vector2(x-p.x,z-p.y).length()
				if d<p.z+11.:
					h = lerpf(pads[k],h,smoothstep(p.z,p.z+11.,d))
			heights[j*COLUMNS+i] = h

func raw(x: float,z: float) -> float:
	var n := noise.get_noise_2d(x,z)
	var small := detail.get_noise_2d(x,z)
	var h := 1.9+5.2*n+.35*small
	# The hill of the sundial, the dunes around the hourglass.
	h += 9.*exp(-Vector2(x-DIAL.x,z-DIAL.y).length_squared()/1500.)
	h += 4.*exp(-Vector2(x-NAVE.x,z-NAVE.y).length_squared()/1900.)
	var sand := dune(x,z)
	h = lerpf(h,2.+1.5*absf(sin((x+.6*z)*.085+2.4*n))+.2*small,sand)
	h = maxf(h,.25+.15*small)
	# Hills all around, but for the water.
	h += maxf(0.,x-176.)*.16+maxf(0.,x-EAST-3.)*.9
	h += (maxf(0.,absf(z)-140.)*.16+maxf(0.,absf(z)-FAR-3.)*.9)*smoothstep(-196.,-172.,x)
	# A brook that does not run, and the pond where it comes from.
	var wet := absf(z-brook(x))-1.6
	if x>POND.x-8.:
		wet = 90.
	wet = minf(wet,Vector2(x-POND.x,z-POND.y).length()-13.)
	h = lerpf(-.62,h,smoothstep(0.,9.,wet))
	var coast := x-shore(z)
	return lerpf(-2.6,h,smoothstep(-7.,13.,coast)) if coast<13. else h

static func dune(x: float,z: float) -> float:
	return 1.-smoothstep(20.,46.,Vector2(x-GLASS.x,(z-GLASS.y)*1.15).length())

# ------------------------------------------------------------- questions

# In the measures of the world, like every other ground.
func at(x: float,z: float) -> float:
	var u := clampf((x-C.x+WIDE)/CELL,0.,COLUMNS-1.001)
	var v := clampf((z-C.z+LONG)/CELL,0.,ROWS-1.001)
	var i := int(u)
	var j := int(v)
	u -= i
	v -= j
	var a := heights[j*COLUMNS+i]
	var b := heights[j*COLUMNS+i+1]
	var c := heights[(j+1)*COLUMNS+i]
	var h := 0.
	if u+v<1.:
		h = a+(b-a)*u+(c-a)*v
	else:
		var d := heights[(j+1)*COLUMNS+i+1]
		h = d+(c-d)*(1.-u)+(b-d)*(1.-v)
	return maxf(h,.32) if on_pier(x-C.x,z-C.z) else h

static func on_pier(x: float,z: float) -> bool:
	return absf(z-PIER.y)<1.35 and x<PIER.x+9. and x>PIER.x-17.

func on(x: float,z: float) -> Vector3:
	return Vector3(x,at(x,z),z)

# From a place of this land to the world.
func spot(p: Vector2) -> Vector3:
	return on(C.x+p.x,C.z+p.y)

func slope(x: float,z: float) -> Vector3:
	return Vector3(at(x-1.2,z)-at(x+1.2,z),2.4,at(x,z-1.2)-at(x,z+1.2)).normalized()

func track(x: float,z: float) -> float:
	x -= C.x
	z -= C.z
	if absf(x)>WIDE or absf(z)>LONG:
		return 0.
	return tracks[roundi((z+LONG)/CELL)*COLUMNS+roundi((x+WIDE)/CELL)]

func block(p: Vector3,radius: float):
	var slot := Vector2i(floori(p.x/6.),floori(p.z/6.))
	if not walls.has(slot):
		walls[slot] = PackedVector3Array()
	walls[slot].append(Vector3(p.x,radius,p.z))

func hold(before: Vector3,p: Vector3) -> Vector3:
	var x := p.x-C.x
	var z := p.z-C.z
	if on_pier(before.x-C.x,before.z-C.z) and x<PIER.x:
		# On the planks, over the water.
		z = clampf(z,PIER.y-1.3,PIER.y+1.3)
		x = maxf(x,PIER.x-15.)
	else:
		z = clampf(z,-FAR,FAR)
		var edge := shore(z)+(3.5 if absf(z-PIER.y)>1.3 else -15.)
		x = clampf(x,edge,EAST)
	p = Vector3(C.x+x,0,C.z+z)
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
	p.y = at(p.x,p.z)
	return p

# ---------------------------------------------------------------- the way

var nodes := []
var links := []
var goal_node := -1
var ahead := []
var left_ := PackedFloat32Array()

# Along the tracks when it is far, straight when it is near.
func way(here: Vector3,goal: Vector3) -> Vector3:
	var a := Vector2(here.x-C.x,here.z-C.z)
	var b := Vector2(goal.x-C.x,goal.z-C.z)
	if a.distance_to(b)<26.:
		return goal
	if nodes.is_empty():
		for line in TRACKS:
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
		if nodes[i].distance_to(b)<nodes[last].distance_to(b):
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
	if best==last and (nodes[last].distance_to(a)<4.5 or a.distance_to(b)<nodes[last].distance_to(b)):
		return goal
	return spot(nodes[best])

# ---------------------------------------------------------------- drawing

# Height, track, density of the grass and its kind, for the shaders.
func survey(grass: Callable):
	var img := Image.create_empty(COLUMNS,ROWS,false,Image.FORMAT_RGBAH)
	for j in ROWS:
		for i in COLUMNS:
			var slot := j*COLUMNS+i
			var g: Vector2 = grass.call(i*CELL-WIDE,j*CELL-LONG,heights[slot],tracks[slot])
			img.set_pixel(i,j,Color(heights[slot],tracks[slot],g.x,g.y))
	chart = ImageTexture.create_from_image(img)

func patch(left: int,top: int) -> ArrayMesh:
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var index := PackedInt32Array()
	for j in CHUNK+1:
		for i in CHUNK+1:
			var c := left+i
			var r := top+j
			var x := c*CELL-WIDE
			var z := r*CELL-LONG
			var slot := r*COLUMNS+c
			points.append(Vector3(x,heights[slot],z)+C)
			var w := heights[r*COLUMNS+maxi(0,c-1)]-heights[r*COLUMNS+mini(COLUMNS-1,c+1)]
			var n := heights[maxi(0,r-1)*COLUMNS+c]-heights[mini(ROWS-1,r+1)*COLUMNS+c]
			normals.append(Vector3(w,CELL*2.,n).normalized())
			colors.append(Color(tracks[slot],dune(x,z),1.-smoothstep(24.,33.,Vector2(x-TOWN.x,z-TOWN.y).length())))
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
