extends RefCounted

# Ground of the newer lands, those far from the road: nevi_terra.gd and
# palude_terra.gd say how high it is, where the tracks run and what is level.
# The mechanics are those of alba_terra.gd. All of them have the same size, so
# maps, saves and grass need no special case. Each is worked out in pieces
# while somebody travels there.
const WIDE := 220.
const LONG := 180.
const CELL := 2.
const COLUMNS := 221
const ROWS := 181
const CHUNK := 20
# How far one can walk from the middle.
const EAST := 206.
const FAR := 166.
# Middle of each land, in the order of "realms" in valley.gd. They lie far
# north of everything else, one every six hundred metres; Fondocorvo lies
# where the fourth and the fifth would be.
const MIDDLES := [Vector3(0,0,-2700),Vector3(0,0,-3300),Vector3(0,0,-3900),Vector3(0,0,-5700),Vector3(0,0,-6300)]
const NAMES := ["Terre dell’Alba","Nevi Mute","Bassa dei Lumi","Il Largo","Le Affiorate"]
var C := Vector3.ZERO
# Lines of points and level places (x, z, radius), from the middle of the land.
var paths := []
var level := []
var heights := PackedFloat32Array()
var tracks := PackedFloat32Array()
var walls := {}
var chart: ImageTexture
var pads := []
# Heights given to some of the level places instead of their own.
var fixed := {}
var noise := FastNoiseLite.new()
var detail := FastNoiseLite.new()

func _init(index: int,seed_value: int):
	C = MIDDLES[index]
	noise.seed = seed_value
	noise.frequency = .011
	noise.fractal_octaves = 3
	detail.seed = seed_value+5
	detail.frequency = .05
	detail.fractal_octaves = 2
	heights.resize(COLUMNS*ROWS)
	tracks.resize(COLUMNS*ROWS)

# Which of the lands a point belongs to, -1 for none.
static func which(at: Vector3) -> int:
	for i in MIDDLES.size():
		if absf(at.z-MIDDLES[i].z)<LONG+20. and absf(at.x)<WIDE+30.:
			return i
	return -1

# ----------------------------------------------- said by each of the lands

func raw(_x: float,_z: float) -> float:
	return 0.

# What a track does to the ground it crosses.
func along(_x: float,_z: float,h: float,_walked: float) -> float:
	return h

# Red, green and blue of the corners, for the shader of the ground.
func tint(_x: float,_z: float,walked: float) -> Color:
	return Color(walked,0,0)

# The last word on where one can stand, from the middle of the land.
func bound(p: Vector2) -> Vector2:
	return Vector2(clampf(p.x,-EAST,EAST),clampf(p.y,-FAR,FAR))

# What is laid over the ground: planks, ice.
func deck(_x: float,_z: float,h: float) -> float:
	return h

# Hills that close the horizon, the same for all.
static func rim(x: float,z: float) -> float:
	var h := maxf(0.,absf(x)-178.)*.18+maxf(0.,absf(x)-EAST-3.)*.9
	return h+maxf(0.,absf(z)-142.)*.18+maxf(0.,absf(z)-FAR-3.)*.9

# -------------------------------------------------- worked out in pieces

func trace():
	for line in paths:
		for k in line.size()-1:
			var a: Vector2 = line[k]
			var b: Vector2 = line[k+1]
			var box := Rect2(a,Vector2.ZERO).expand(b).grow(4.)
			for j in range(maxi(0,int((box.position.y+LONG)/CELL)),mini(ROWS,int((box.end.y+LONG)/CELL)+2)):
				for i in range(maxi(0,int((box.position.x+WIDE)/CELL)),mini(COLUMNS,int((box.end.x+WIDE)/CELL)+2)):
					var p := Vector2(i*CELL-WIDE,j*CELL-LONG)
					var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))
					tracks[j*COLUMNS+i] = maxf(tracks[j*COLUMNS+i],1.-smoothstep(1.1,3.8,d))
	for i in level.size():
		pads.append(fixed.get(i,raw(level[i].x,level[i].y)))

func rise(first: int,last: int):
	var close := []
	for j in range(first,mini(last,ROWS)):
		var z := j*CELL-LONG
		close.clear()
		for i in level.size():
			if absf(level[i].y-z)<level[i].z+11.:
				close.append(i)
		for i in COLUMNS:
			var x := i*CELL-WIDE
			var h := raw(x,z)
			for k in close:
				var p: Vector3 = level[k]
				var d := Vector2(x-p.x,z-p.y).length()
				if d<p.z+11.:
					h = lerpf(pads[k],h,smoothstep(p.z,p.z+11.,d))
			heights[j*COLUMNS+i] = along(x,z,h,tracks[j*COLUMNS+i])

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
	return deck(x-C.x,z-C.z,h)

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

func hold(_before: Vector3,p: Vector3) -> Vector3:
	var free := bound(Vector2(p.x-C.x,p.z-C.z))
	p = Vector3(C.x+free.x,0,C.z+free.y)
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
		for line in paths:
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

# Height, track, density of the grass and its kind, for the shaders. In
# pieces too, and with the last row the picture is ready.
var plate: Image

func survey(grass: Callable,first:=0,last:=ROWS):
	if not plate:
		plate = Image.create_empty(COLUMNS,ROWS,false,Image.FORMAT_RGBAH)
	for j in range(first,mini(last,ROWS)):
		for i in COLUMNS:
			var slot := j*COLUMNS+i
			var g: Vector2 = grass.call(i*CELL-WIDE,j*CELL-LONG,heights[slot],tracks[slot])
			plate.set_pixel(i,j,Color(heights[slot],tracks[slot],g.x,g.y))
	if last>=ROWS:
		chart = ImageTexture.create_from_image(plate)
		plate = null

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
			colors.append(tint(x,z,tracks[slot]))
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
