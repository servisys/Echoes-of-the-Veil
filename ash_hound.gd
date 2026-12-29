extends "res://stride.gd"

# The hound of ash: the great wolf of beasts.gd in a burnt coat, with embers at
# the roots of its hairs and a crest of charred bone. Local forward is -Z. The
# contact patch stays at the simulated feet.
const Beasts = preload("res://beasts.gd")
const SIZE := 1.25
# Shoulder and hip of the wolf, over the origin of the chest.
const HIP := .85
# Where the leg of the wolf folds: elbow or stifle, wrist or hock, sole.
const JOINTS := [.10,-.27,-.60,-.84]
static var cuts := {}
static var crest: ArrayMesh
var fur := coat()
var limbs_fur := coat()
var short_fur := coat()
var chest: Node3D
var skull: Node3D
var tail: Node3D
var limbs := []
var landing := 0.
var airborne := false

static func coat() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://cinder.gdshader")
	return m

func build(land):
	land.add_child(self)
	fur.set_shader_parameter("head",1.)
	limbs_fur.set_shader_parameter("reach",.042)
	short_fur.set_shader_parameter("reach",.012)
	$Contact.scale = Vector3(.84,1.,1.62)
	chest = Node3D.new()
	add_child(chest)
	var trunk := Node3D.new()
	chest.add_child(trunk)
	trunk.position.y = .05-HIP*SIZE
	trunk.scale = Vector3.ONE*SIZE
	Beasts.fleece(trunk,Beasts.form("WolfBody"),fur)
	var ridge := MeshInstance3D.new()
	ridge.mesh = spikes()
	ridge.material_override = bone()
	trunk.add_child(ridge)
	# What does not bend with the skin turns with the head.
	skull = Node3D.new()
	trunk.add_child(skull)
	skull.position = Vector3(0,1.16,-.70)
	for side in [-1,1]:
		Beasts.eye(skull,Vector3(side*.088,.185,-.425),.034,Color("ff8a2a"))
	var fangs := MeshInstance3D.new()
	fangs.mesh = teeth()
	fangs.material_override = bone()
	skull.add_child(fangs)
	tail = Node3D.new()
	trunk.add_child(tail)
	tail.position = Vector3(0,.98,.62)
	Beasts.fleece(tail,Beasts.form("WolfTail"),limbs_fur)
	for end in [-1,1]:
		for s in [-1,1]:
			var leg := [s,end]
			for i in 4:
				var joint := Node3D.new()
				add_child(joint)
				# The links are stretched to their length, the paw is not.
				var skin := Beasts.fleece(joint,cut("WolfHind" if end==1 else "WolfFore",i),limbs_fur if i<1 else short_fur)
				skin.scale = Vector3(SIZE,1. if i<3 else SIZE,SIZE)
				leg.append(joint)
			limbs.append(leg)
	pose(0.,0.,0.,0.,0.)

# A piece of the leg between two joints, straightened along its own middle and
# one long, so that a link can stretch it. The last one is the paw, from the
# sole up. Pieces overlap: the fur hides the joint.
static func cut(id: String,part: int) -> ArrayMesh:
	var key := id+str(part)
	if cuts.has(key):
		return cuts[key]
	var a := Beasts.form(id).surface_get_arrays(0)
	var points: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var middle := []
	for j in JOINTS:
		var sum := Vector3.ZERO
		var n := 0
		for p in points:
			if absf(p.y-j)<.05:
				sum += p
				n += 1
		middle.append(sum/maxi(1,n))
	var foot := part==3
	var top: float = JOINTS[part] if not foot else -.64
	var low: float = JOINTS[part+1] if not foot else -2.
	if part==2:
		low = -.76
	var kept := PackedInt32Array()
	var index: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for i in range(0,index.size(),3):
		var y := (points[index[i]].y+points[index[i+1]].y+points[index[i+2]].y)/3.
		if y<top+([.4,.06,.02,.06][part]) and y>low-[.06,.0,.02,.06][part]:
			kept.append_array([index[i],index[i+1],index[i+2]])
	for i in points.size():
		var p := points[i]
		if foot:
			points[i] = Vector3(p.x-middle[3].x,p.y+.84,p.z-middle[2].z)
			continue
		var t: float = (JOINTS[part]-p.y)/(JOINTS[part]-low)
		var c: Vector3 = middle[part].lerp(middle[part+1],clampf(t,-.3,1.3))
		points[i] = Vector3(p.x-c.x,-t,p.z-c.z)
	a[Mesh.ARRAY_VERTEX] = points
	a[Mesh.ARRAY_INDEX] = kept
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	cuts[key] = mesh
	return mesh

static func bone() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = .6
	m.emission_enabled = true
	m.emission = Color("ff5a1c")
	m.emission_energy_multiplier = .16
	return m

# Fangs over the lip, from the neck the head turns on.
static func teeth() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base := 0
	for side in [-1,1]:
		for j in 5:
			var from := Vector3(side*lerpf(.030,.062,j/4.),lerpf(.028,.045,j/4.),lerpf(-.70,-.52,j/4.))
			var tall: float = [.085,.045,.04,.055,.04][j]
			for i in 5:
				var u := i/4.
				for k in 7:
					var angle := TAU*k/6.
					var out := Vector3(cos(angle),0.,sin(angle))
					tool.set_normal(out)
					tool.set_color(Color("8a7458").lerp(Color("efe2c4"),u))
					tool.add_vertex(from+Vector3(side*.008*u,-tall*u,.018*u*u)+out*(.012*(1.-u)+.0006))
					if i<4 and k<6:
						for n in [0,7,1,1,7,8]:
							tool.add_index(base+i*7+k+n)
			base += 35
	return tool.commit()

# Curved thorns of burnt bone down the back, long at the withers.
static func spikes() -> ArrayMesh:
	if crest:
		return crest
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base := 0
	for row in [[0,11],[-1,7],[1,7]]:
		for j in row[1]:
			var t: float = float(j)/(row[1]-1.)
			var z := lerpf(-.62,.50,t)+.04*absf(row[0])
			var tall: float = (.34*(1.-t*.62)+.05*sin(j*4.1))*(.62 if row[0] else 1.)
			var from := Vector3(row[0]*.115,lerpf(1.30,1.10,smoothstep(0.,.5,t))-.035*absf(row[0]),z)
			for i in 7:
				var u := i/6.
				var c := from+Vector3(row[0]*.13*u,tall*u*(1.-.22*u),tall*.75*u*u)
				var r := .046*(1.-u)*(1.-.25*u)+.001
				for k in 9:
					var angle := TAU*k/8.
					var out := Vector3(cos(angle),0.,sin(angle))
					tool.set_normal((out+Vector3.UP*.25).normalized())
					tool.set_color(Color("1c1514").lerp(Color("a48f78"),smoothstep(.15,1.,u)))
					tool.add_vertex(c+out*r)
					if i<6 and k<8:
						var q := base+i*9+k
						for n in [0,1,9,1,10,9]:
							tool.add_index(q+n)
			base += 63
	crest = tool.commit()
	return crest

func segment(node: Node3D,a: Vector3,b: Vector3):
	var delta := b-a
	node.position = a
	node.rotation.x = atan2(-delta.z,-delta.y)
	node.scale.y = delta.length()

func pose(dt: float,travel: float,_strike: float,_echo: float,_rush: float,_jump:=0.,_roll:=0.,_pace:=0.):
	animate(dt,travel,0.)

func bound(dt: float,t: float):
	animate(dt,0.,0.)
	var hop := .23*sin(PI*t)
	chest.position.y += hop
	for leg in limbs:
		for i in range(2,6):
			leg[i].position.y += hop

func animate(dt: float,travel: float,t: float):
	phase = fmod(phase+travel*4.8,TAU)
	breathing += dt
	weight = move_toward(weight,1. if travel>.0001 else 0.,dt*10.)
	recoil = maxf(0.,recoil-dt)
	var spring := smoothstep(.49,1.,t)
	var air := 4.*spring*(1.-spring)
	if airborne and (t==0. or t>=1.):
		landing = .2
	airborne = air>0.
	landing = maxf(0.,landing-dt)
	var crouch := smoothstep(.04,.44,t)*(1.-smoothstep(.44,.62,t))+.68*sin(PI*landing/.2)
	var flinch := sin(PI*recoil/.3)
	var rise := 1.16*air
	var bob := .021*sin(breathing*3.2)+.052*weight*absf(sin(phase))
	chest.position = Vector3(0,1.03+rise+bob-.31*crouch,.18*crouch+.08*flinch)
	chest.rotation.x = -.155*crouch+.16*air*(1.-2.*spring)
	skull.rotation.x = -.06-.22*crouch+.16*flinch+.052*sin(phase)*weight
	fur.set_shader_parameter("nod",skull.rotation.x)
	fur.set_shader_parameter("gape",.10+.42*air+.24*crouch+.045*sin(breathing*4.))
	fur.set_shader_parameter("heat",.55+.75*crouch+.75*air)
	tail.rotation.y = .28*sin(breathing*3.)+.13*sin(phase)
	tail.rotation.x = .24*air-.29*crouch
	for leg in limbs:
		var side: int = leg[0]
		var end: int = leg[1]
		var step := fmod(phase+(PI if end*side==1 else 0.),TAU)
		# In stance, cancel the root travel so the toe stays planted.
		var stride := (PI*.5-absf(step-PI))/4.8
		var x := side*(.267 if end<0 else .226)
		var hip := chest.position+Vector3(x,.05,.59*end)
		var foot := Vector3(x,rise+.16*weight*maxf(0.,sin(step))+.4*air,
			.69*end-stride*weight+.43*air*end)
		var ankle := foot+Vector3(0,.24,.055 if end<0 else .17)
		# Two equal links fold at the elbow or stifle in opposite directions.
		var bone := .497 if end<0 else .542
		var axis := ankle-hip
		var bend := sqrt(maxf(0.,bone*bone-.25*axis.length_squared()))
		var knee := hip.lerp(ankle,.5)+Vector3.RIGHT.cross(axis).normalized()*end*bend
		segment(leg[2],hip,knee)
		segment(leg[3],knee,ankle)
		segment(leg[4],ankle,foot+Vector3.UP*.1)
		leg[5].position = foot
		leg[5].rotation.x = -.52*air-.32*weight*maxf(0.,sin(step))
