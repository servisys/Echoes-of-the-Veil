extends RefCounted

# What the years have left on the road: rubble, bones, fallen capitals, roots,
# candles, chains. Every shape is modelled here by code, in few flat faces and
# large forms, and goes into the batches of scenery.gd: no new material, no new
# pass, and a sector pays only for the kinds it holds. Nothing here can be
# bumped into: big things stand where something already stood.
const BONE := "c9bda0"
const OLD := "b3a585"
const IRON := "2b2a30"
const WAX := "d8c39a"
const STONES := ["646072","515164","676379"]
static var made := {}
var rng := RandomNumberGenerator.new()
var land

# ------------------------------------------------------------- the shapes

static func facet(st: SurfaceTool,a: Vector3,b: Vector3,c: Vector3):
	var n := (c-a).cross(b-a).normalized()
	for p in [a,b,c]:
		st.set_normal(n)
		st.add_vertex(p)

# Rings of points joined into a skin, open or closed at the ends.
static func skin(st: SurfaceTool,rings: Array):
	for i in rings.size()-1:
		var low: PackedVector3Array = rings[i]
		var high: PackedVector3Array = rings[i+1]
		for k in low.size():
			var j := (k+1)%low.size()
			facet(st,low[k],high[k],low[j])
			facet(st,low[j],high[k],high[j])
	for end in [0,rings.size()-1]:
		var ring: PackedVector3Array = rings[end]
		for k in range(1,ring.size()-1):
			if end:
				facet(st,ring[0],ring[k+1],ring[k])
			else:
				facet(st,ring[0],ring[k],ring[k+1])

static func ring(at: Vector3,along: Vector3,wide: float,deep: float,sides: int,turn:=0.) -> PackedVector3Array:
	var axis := along.normalized()
	var u := axis.cross(Vector3.BACK if absf(axis.z)<.9 else Vector3.RIGHT).normalized()
	var v := axis.cross(u)
	var out := PackedVector3Array()
	for k in sides:
		var a := TAU*k/sides+turn
		out.append(at+u*cos(a)*wide+v*sin(a)*deep)
	return out

# A rod through the given points, with a radius at each.
static func rod(st: SurfaceTool,points: Array,radii: Array,sides: int):
	var rings := []
	for i in points.size():
		var way: Vector3 = points[mini(i+1,points.size()-1)]-points[maxi(i-1,0)]
		rings.append(ring(points[i],way,radii[i],radii[i],sides))
	skin(st,rings)

static func shape(id: String) -> ArrayMesh:
	if made.has(id):
		return made[id]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := RandomNumberGenerator.new()
	r.seed = hash(id)
	match id:
		"chunk0","chunk1","chunk2":
			# A broken block: a box whose corners were knocked off.
			var rings := []
			for y in [-.5,-.32,.30,.5]:
				var tight: float = .74 if absf(y)==.5 else 1.
				var p := ring(Vector3(0,y,0),Vector3.UP,.62*tight,.56*tight,7,r.randf())
				for k in p.size():
					p[k] += Vector3(r.randf_range(-.11,.11),r.randf_range(-.09,.09),r.randf_range(-.11,.11))
				rings.append(p)
			skin(st,rings)
		"skull":
			# Cranium, brow, cheeks and jaw, then the dark of eyes and nose is
			# left to deep notches that the light cannot reach.
			var plan := [[-.44,.16,.15,-.20],[-.34,.25,.24,-.16],[-.20,.27,.27,-.12],[-.09,.35,.33,-.06],[.03,.31,.38,.0],[.14,.42,.47,.06],[.32,.39,.46,.10],[.46,.24,.30,.11],[.52,.06,.08,.11]]
			var rings := []
			for row in plan:
				var p := ring(Vector3(0,row[0],row[3]),Vector3.UP,row[1],row[2],12)
				for k in p.size():
					var front: bool = p[k].z<row[3]-row[2]*.55
					if front and absf(row[0]-.03)<.02:
						# Eye sockets.
						p[k].z += .20 if absf(p[k].x)>.08 else .02
					if front and absf(row[0]+.09)<.02 and absf(p[k].x)<.08:
						p[k].z += .13
				rings.append(p)
			skin(st,rings)
		"bone":
			rod(st,[Vector3(-.5,0,0),Vector3(-.44,.02,0),Vector3(-.34,0,0),Vector3(0,.02,.01),Vector3(.34,0,0),Vector3(.44,.02,0),Vector3(.5,0,0)],[.03,.095,.045,.036,.045,.10,.03],6)
			for s in [-1,1]:
				rod(st,[Vector3(s*.42,0,-.02),Vector3(s*.46,.01,.055),Vector3(s*.49,0,.09)],[.05,.075,.02],5)
		"ribs":
			rod(st,[Vector3(0,.10,-.6),Vector3(0,.13,-.2),Vector3(0,.12,.2),Vector3(0,.07,.62)],[.05,.065,.065,.04],6)
			for i in 6:
				for s in [-1,1]:
					var z := -.46+i*.18
					var big := 1.-.10*absf(i-2.)
					rod(st,[Vector3(0,.13,z),Vector3(s*.26*big,.30*big,z-.02),Vector3(s*.44*big,.24*big,z-.07),Vector3(s*.47*big,.02,z-.10),Vector3(s*.40*big,-.12,z-.12)],[.04,.034,.032,.026,.008],4)
		"root":
			rod(st,[Vector3(-.5,-.10,0),Vector3(-.36,.09,.05),Vector3(-.12,.13,-.04),Vector3(.12,.05,.07),Vector3(.34,.06,-.03),Vector3(.52,-.08,.05)],[.13,.115,.09,.07,.045,.008],6)
			rod(st,[Vector3(-.2,.10,0),Vector3(-.02,.13,.17),Vector3(.18,.02,.27),Vector3(.32,-.06,.34)],[.07,.055,.04,.008],5)
			rod(st,[Vector3(.02,.08,0),Vector3(.12,.10,-.16),Vector3(.30,-.05,-.27)],[.05,.04,.008],5)
		"candles":
			for row in [[0.,0.,.5,.085],[.17,.07,.31,.075],[-.13,.13,.22,.08],[.03,-.17,.36,.07],[-.17,-.09,.13,.085]]:
				var at := Vector3(row[0],0,row[1])
				# Wax that ran down and made a foot.
				rod(st,[at+Vector3.DOWN*.02,at+Vector3.UP*.03,at+Vector3.UP*.08,at+Vector3.UP*(row[2]-.03),at+Vector3.UP*row[2]],[row[3]*1.9,row[3]*1.5,row[3],row[3]*.92,row[3]*.7],7)
		"flames":
			for row in [[0.,0.,.5],[.17,.07,.31],[-.13,.13,.22],[.03,-.17,.36]]:
				var at := Vector3(row[0],row[2]+.02,row[1])
				rod(st,[at,at+Vector3.UP*.035,at+Vector3.UP*.08,at+Vector3.UP*.15],[.008,.03,.022,.002],5)
		"chain":
			for i in 9:
				var y := -i*.112
				var turn := Vector3.RIGHT if i%2 else Vector3.BACK
				var link := []
				for k in 7:
					var a := TAU*k/6.
					link.append(Vector3(0,y,0)+turn*cos(a)*.042+Vector3.UP*sin(a)*.075)
				rod(st,link,[.014,.014,.014,.014,.014,.014,.014],4)
		"capital":
			# The head of a gothic column, with leaves that still curl.
			var rings := []
			for row in [[-.5,.30],[-.38,.36],[-.30,.30],[.0,.34],[.22,.46],[.30,.56],[.5,.56]]:
				rings.append(ring(Vector3(0,row[0],0),Vector3.UP,row[1],row[1],8,PI/8.))
			skin(st,rings)
			for k in 8:
				var a := TAU*k/8.+PI/8.
				var out := Vector3(cos(a),0,sin(a))
				rod(st,[out*.30+Vector3.DOWN*.26,out*.42+Vector3.UP*.02,out*.60+Vector3.UP*.16,out*.58+Vector3.UP*.04],[.06,.085,.06,.012],4)
		"pinnacle":
			# A crocketed spire for the top of a pillar.
			var rings := []
			for row in [[0.,.50],[.10,.50],[.13,.40],[.30,.40],[.34,.47],[.38,.33],[1.,.03]]:
				rings.append(ring(Vector3(0,row[0],0),Vector3.UP,row[1],row[1],4,PI/4.))
			skin(st,rings)
			for i in 4:
				var y := .46+i*.125
				var wide := .33*(1.-(y-.38)/.66)
				for k in 4:
					var a := TAU*k/4.+PI/4.
					var out := Vector3(cos(a),0,sin(a))
					rod(st,[out*wide*.8+Vector3.UP*y,out*(wide+.085)+Vector3.UP*(y+.035),out*(wide+.07)+Vector3.UP*(y+.075)],[.03,.032,.006],4)
			rod(st,[Vector3(0,.97,0),Vector3(0,1.02,0),Vector3(0,1.07,0),Vector3(0,1.14,0)],[.03,.085,.075,.004],6)
		"springer":
			# A quarter of a pointed arch, from its column to the open sky.
			var rings := []
			for i in 7:
				var t := i/6.
				var a := t*.98
				var at := Vector3(1.-cos(a),sin(a)*1.05,0)
				var way := Vector3(sin(a),cos(a),0)
				var worn := 1. if i<5 else (.86 if i==5 else .45)
				rings.append(ring(at,way,.17*worn,.13*worn,6,PI/6.))
			skin(st,rings)
	made[id] = st.commit()
	return made[id]

# ------------------------------------------------------------ the places

func put(id: String,at: Transform3D,tint: String,light:=false):
	land.scenery.add(shape(id),at,Color(tint),light,not id in ["capital","pinnacle","springer"])

func turned(at: Vector3,size: Vector3,tilt:=.25) -> Transform3D:
	var b := Basis.from_euler(Vector3(rng.randf_range(-tilt,tilt),rng.randf()*TAU,rng.randf_range(-tilt,tilt)))
	return Transform3D(b.scaled_local(size),at)

func ground(x: float,z: float) -> Vector3:
	return Vector3(x,land.terra.at(x,z),z)

# Nothing where one walks into a house, on the bridge, or in the water.
func open(p: Vector3) -> bool:
	if p.z>23.5 and p.z<39.5 or absf(p.x)>14. and land.terra.track(p.x,p.z)>0.:
		return false
	for box: AABB in land.buildings:
		if box.grow(-.35).has_point(p+Vector3.UP):
			return false
	return true

# A handful of stones, small ones around a large one.
func heap(at: Vector3,count: int,reach: float,size: float):
	for i in count:
		var away := Vector2.from_angle(rng.randf()*TAU)*reach*sqrt(rng.randf())
		var p := ground(at.x+away.x,at.z+away.y)
		if not open(p):
			continue
		var s := size*(1. if i==0 else rng.randf_range(.18,.55))
		put("chunk%d"%(i%3),turned(p+Vector3.UP*s*.16,Vector3(s,s*rng.randf_range(.55,.9),s*rng.randf_range(.7,1.1)),.5),STONES[rng.randi()%3])

func grave(at: Vector3,whole: bool):
	var turn := Basis(Vector3.UP,rng.randf()*TAU)
	if whole:
		put("ribs",Transform3D(turn.scaled_local(Vector3.ONE*.62),at+Vector3.UP*.05),OLD)
	var head := at+turn*Vector3(rng.randf_range(-.1,.1),0,-.66 if whole else .1)
	put("skull",Transform3D((turn*Basis.from_euler(Vector3(-.35,rng.randf_range(-.6,.6),rng.randf_range(-.4,.4)))).scaled_local(Vector3.ONE*.27),head+Vector3.UP*.10),BONE)
	for i in rng.randi_range(2,5):
		put("bone",turned(at+Vector3(rng.randf_range(-.7,.7),.035,rng.randf_range(-.6,.6)),Vector3.ONE*rng.randf_range(.3,.5),.12),BONE if i%2 else OLD)

func candles(at: Vector3,size: float):
	var t := Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled_local(Vector3.ONE*size),at)
	put("candles",t,WAX)
	put("flames",t,"ffcb78",true)

func build(valley):
	land = valley
	rng.seed = 91744
	# At the foot of whatever stands: stones, roots under the trees.
	for spot: Vector3 in land.blockers:
		if spot.y>1.5 or spot.z>121. or spot.z< -145. or absf(spot.x)>30.:
			continue
		var at := Vector3(spot.x,0,spot.z)
		if spot.y<.9:
			for i in 3:
				if rng.randf()<.62:
					var a := rng.randf()*TAU
					var out := Vector3(cos(a),0,sin(a))
					var p := ground(at.x+out.x*.72,at.z+out.z*.72)
					if open(p):
						put("root",Transform3D(Basis(Vector3.UP,-a).scaled_local(Vector3.ONE*rng.randf_range(1.,1.7)),p),"392b30")
		elif rng.randf()<.8:
			heap(at+Vector3(-signf(spot.x)*rng.randf_range(.2,.9),0,rng.randf_range(-1.,1.)),rng.randi_range(3,6),1.3,.42)
	# Along the verges of the road, thicker towards the abbey and the graves.
	for z in range(-140,120,3):
		var gloom := 1. if z< -14 else .45
		for side in [-1,1]:
			if rng.randf()>gloom*.62:
				continue
			var p := ground(side*rng.randf_range(2.5,8.5)+.62*sin(z*.27),z+rng.randf_range(-1.4,1.4))
			if not open(p):
				continue
			match rng.randi()%6:
				0,1,2: heap(p,rng.randi_range(3,7),1.1,rng.randf_range(.22,.5))
				3: grave(p,true)
				4: grave(p,false)
				5:
					put("capital",turned(p+Vector3.UP*.2,Vector3.ONE*rng.randf_range(.6,.85),1.1),"646072")
					heap(p,4,1.2,.3)
	# The pillars before the abbey and beyond the river were part of a nave:
	# they get back their capitals, the birth of the arches and their spires.
	for side in [-1,1]:
		for z in [-24,-30,-36,51,59]:
			var x: float = side*(5 if z<0 else 9)
			var tall: float = land.pillars.get(Vector2i(int(x),z),0.)
			if tall<2.4:
				continue
			var top := Vector3(x,tall,z)
			land.shape(land,Vector3(x,.24,z),Vector3(1.95,.48,1.95),"515164")
			land.shape(land,Vector3(x,.56,z),Vector3(1.66,.2,1.66),"646072")
			if z==-36:
				continue
			put("capital",Transform3D(Basis.from_scale(Vector3(1.55,1.1,1.55)),top+Vector3.UP*.4),"646072")
			put("pinnacle",Transform3D(Basis.from_scale(Vector3(1.05,2.7,1.05)),top+Vector3.UP*.92),"515164")
			put("springer",Transform3D(Basis(Vector3.UP,0. if side<0 else PI).scaled_local(Vector3(2.3,1.9,2.3)),top+Vector3(-side*.35,.75,0)),"646072")
			put("chain",Transform3D(Basis.from_scale(Vector3.ONE*1.5),top+Vector3(-side*1.1,2.2,0)),IRON)
			candles(Vector3(x-side*.78,.02,z+1.),.8)
	# Votive candles on the steps of the abbey and by the doors of the houses.
	for side in [-1,1]:
		for i in 3:
			candles(Vector3(side*(2.7+i*.45),.02,-33.6-i*.35),rng.randf_range(.7,1.))
		for z in [4,14]:
			candles(Vector3(side*4.25,.02,z-.95),.6)
	# Chains under the hoods of the lamps.
	for at: Vector3 in land.lamps:
		if at.z>-60. and at.z<120. and absf(at.x)<4.:
			var way := signf(at.x)
			put("chain",Transform3D(Basis.from_scale(Vector3.ONE*.55),at+Vector3(way*.27,1.98,0)),IRON)
