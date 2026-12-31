extends RefCounted

# Level ground that comes up later around an older place made of its own code:
# the island of the Six, the shore of the sea without water. It is a list of
# capsules [from, to, radius], written from the middle of the place; whatever
# was walkable before stays so (hold). The shape seen is a little wider than
# the one walked, so that nobody stands on the edge.
var C := Vector3.ZERO
var plots := []
var walls := {}

func _init(middle: Vector3,list: Array):
	C = middle
	plots = list

func at(_x: float,_z: float) -> float:
	return 0.

func on(x: float,z: float) -> Vector3:
	return Vector3(x,0,z)

func spot(p: Vector2) -> Vector3:
	return Vector3(C.x+p.x,0,C.z+p.y)

func track(_x: float,_z: float) -> float:
	return 0.

# How far outside: negative on the ground.
func far(p: Vector2) -> float:
	var best := INF
	for one in plots:
		best = minf(best,p.distance_to(Geometry2D.get_closest_point_to_segment(p,one[0],one[1]))-one[2])
	return best

# The same with a coast that is not drawn with a compass.
func coast(p: Vector2) -> float:
	return far(p)-.9-.8*sin(p.x*.31+.7*sin(p.y*.23))*cos(p.y*.27)

func block(p: Vector3,radius: float):
	var slot := Vector2i(floori(p.x/6.),floori(p.z/6.))
	if not walls.has(slot):
		walls[slot] = PackedVector3Array()
	walls[slot].append(Vector3(p.x,radius,p.z))

# The point asked for, the one the older place would give instead.
func hold(target: Vector3,older: Vector3) -> Vector3:
	var p := Vector2(target.x-C.x,target.z-C.z)
	var out := Vector3(target.x,0,target.z)
	if older.distance_squared_to(out)>1e-6 and far(p)>-.6:
		var near_ := older
		var least := older.distance_squared_to(out)
		for one in plots:
			var axis := Geometry2D.get_closest_point_to_segment(p,one[0],one[1])
			var q: Vector2 = axis+(p-axis).limit_length(one[2]-.6)
			var there := spot(q)
			if there.distance_squared_to(out)<least:
				least = there.distance_squared_to(out)
				near_ = there
		out = near_
	for i in range(floori((out.x-4.)/6.),floori((out.x+4.)/6.)+1):
		for j in range(floori((out.z-4.)/6.),floori((out.z+4.)/6.)+1):
			for w: Vector3 in walls.get(Vector2i(i,j),PackedVector3Array()):
				var away := Vector3(out.x-w.x,0,out.z-w.z)
				var room := w.y+.35
				if away.length()<room:
					out = Vector3(w.x,0,w.z)+(away.normalized() if away.length()>.001 else Vector3.BACK)*room
	return out

# "lay" says how high the ground stands at a distance from the coast (inside
# is negative); INF leaves a hole where the older ground is already seen.
func mesh(wide: float,long: float,cell: float,lay: Callable) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := int(wide*2./cell)+1
	var nz := int(long*2./cell)+1
	var heights := PackedFloat32Array()
	for j in nz:
		for i in nx:
			var p := Vector2(i*cell-wide,j*cell-long)
			var h: float = lay.call(p)
			heights.append(h)
			st.add_vertex(Vector3(p.x,h if h<1e6 else 0.,p.y))
	for j in nz-1:
		for i in nx-1:
			var q := j*nx+i
			if [q,q+1,q+nx,q+nx+1].any(func(k): return heights[k]>1e6):
				continue
			for k in [q,q+1,q+nx,q+1,q+nx+1,q+nx]:
				st.add_index(k)
	st.generate_normals()
	return st.commit()
