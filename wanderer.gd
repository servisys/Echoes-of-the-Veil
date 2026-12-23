extends RefCounted

# A ring profile describes the changing width, depth and slope of a piece of armour.
const CLOTH = ["79232a","443658","67212c","285055","ab936d","452445"]
const TRIM = ["edb859","91eaff","cc946a","e2ae53","ffbf57","bde895"]
var fitting := false
var shaping_leg := false
var surface := SurfaceTool.new()
var iron := ShaderMaterial.new()
var paint := StandardMaterial3D.new()

func _init():
	iron.shader = preload("res://tempered.gdshader")
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.roughness = .88

func point(p: Vector3,n: Vector3,c: Color):
	# Bake the boot proportions into the mesh. Joints need uniform scale
	# so knee flexion does not shear the shin or lift the planted foot.
	if shaping_leg:
		var taper := Vector3(.78/1.07,1.,.87/1.07)
		p *= taper
		n = (n/taper).normalized()
	if fitting and p.y>1.61:
		# Keep the gorget fixed while tapering the helm and headgear.
		var shrink := 1.-.094*smoothstep(1.61,1.79,p.y)
		p = Vector3(p.x*shrink,1.61+.825*(p.y-1.61),p.z*shrink)
		n = (n/Vector3(shrink,.825,shrink)).normalized()
	surface.set_normal(n)
	surface.set_color(c)
	surface.add_vertex(p)

func at(row,angle) -> Vector3:
	return Vector3(row[3]+row[1]*sin(angle),row[0],row[4]+row[2]*cos(angle))

# Tangents run along elliptical sections. Share their normals across
# facets and blend the vertical slope only across shallow bends.
func loft(rows, count:=12):
	count = maxi(count,12) if count<12 else 18
	var rings := []
	for row in rows:
		var ring := PackedVector3Array()
		for j in count:
			ring.append(at(row,TAU*j/count))
		rings.append(ring)
	for i in range(1,rows.size()):
		var shade := Color(rows[i][5])
		var shadows := shade.darkened(.075)
		var lights := shade.lerp(Color.WHITE,.031)
		var lower := PackedVector3Array()
		var upper := PackedVector3Array()
		for j in count:
			var tangent: Vector3 = rings[i][(j+1)%count]-rings[i][j-1]
			var normal := tangent.cross(rings[i][j]-rings[i-1][j]).normalized()
			var down := normal
			var up := normal
			if i>1:
				var prior := tangent.cross(rings[i-1][j]-rings[i-2][j]).normalized()
				if prior.dot(normal)>.52:
					down = (normal+prior).normalized()
			if i+1<rings.size():
				var next := tangent.cross(rings[i+1][j]-rings[i][j]).normalized()
				if next.dot(normal)>.52:
					up = (normal+next).normalized()
			lower.append(down)
			upper.append(up)
		for j in count:
			var k := (j+1)%count
			point(rings[i-1][j],lower[j],shadows)
			point(rings[i][j],upper[j],lights)
			point(rings[i][k],upper[k],lights)
			point(rings[i][k],upper[k],lights)
			point(rings[i-1][k],lower[k],shadows)
			point(rings[i-1][j],lower[j],shadows)

func finish(parent,id,origin):
	if parent.has_node(id):
		var current = parent.get_node(id)
		current.mesh = surface.commit()
		return current
	var node := MeshInstance3D.new()
	node.mesh = surface.commit()
	node.material_override = paint if id=="Resident" else iron
	if id in ["Armour","Cloak"]:
		node.scale = Vector3(.765,1.065,.97)
	elif id in ["Leg-1","Leg1","Arm-1","Arm1"]:
		node.scale = Vector3.ONE*1.07 if id.begins_with("Leg") else Vector3(.76,1.045,.84)
	node.name = id
	parent.add_child(node)
	node.position = origin
	return node

func cape(actor,tint,job):
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cloth := Color(tint)
	for i in 14:
		for j in 24:
			for corner in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(1,0),Vector2(1,1),Vector2(0,1)]:
				var x: float = (j+corner.x)/12.0-1.0
				var t: float = (i+corner.y)/14.0
				var fold := sin(x*14+t*1.6)
				var p := Vector3(x*(0.279+t*0.215),1.58-t*(1.24-0.09*absf(x)),0.302+0.123*t*t+fold*0.035+.016*cos(x*24.-t*3.))
				# Frayed, uneven cloth with a split at the lower hem.
				p.y += pow(t,6.)*(.041*sin(x*37.)+.11*maxf(0.,1.-absf(x+.24)*13.))
				match job:
					1: p.y -= t*t*.22*(1.-absf(x))
					2: p.y += t*t*(.3+.16*(1.-absf(x)))
					3: p.y += t*t*.15*absf(sin(x*5.))
					4: p.y -= t*t*.28
					5: p.y -= t*t*(.13+.16*cos(x*9.))
				var n := Vector3(-cos(x*14+t*1.6)*0.68,0.16,1).normalized()
				var c := cloth.darkened(0.21+0.13*fold+0.18*t)
				if j in [0,23] or i==13:
					c = Color("cda153").darkened(0.15+0.1*fold)
				elif j in [1,22] or i==12:
					c = Color("153635")
				surface.set_uv(Vector2(x,t))
				point(p,n,c)
	var cloak = finish(actor,"Cloak",Vector3.ZERO)
	var fabric := ShaderMaterial.new()
	fabric.shader = preload("res://cloth.gdshader")
	cloak.material_override = fabric
	# A raised gold star and a split diamond clasp.
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rays: int = [4,6,3,5,8,7][maxi(0,job)]
	for i in rays*2:
		var a := PI*i/rays
		var b := PI*(i+1)/rays
		var center := Vector3(0,1.14,0.381)
		var gold := Color("ffe299") if i%2 else Color("b88643")
		point(center+Vector3.BACK*0.04,Vector3.BACK,gold)
		point(center+Vector3(sin(a)*0.107,cos(a)*0.205,0)*(1.0 if i%2==0 else 0.38),Vector3.BACK,gold)
		point(center+Vector3(sin(b)*0.107,cos(b)*0.205,0)*(1.0 if (i+1)%2==0 else 0.38),Vector3.BACK,gold)
	finish(cloak,"Sun",Vector3.ZERO)

static func dress_class(actor,job: int,seat_color: String=""):
	if actor.outfit==job:
		return
	var tint: String = seat_color if seat_color!="" else CLOTH[job]
	new().torso(actor,tint,"79fff1",job)

func torso(actor,tint,eyes,job):
	actor.outfit = job
	fitting = job>=0
	var trim: String = TRIM[maxi(job,0)]
	var plate: String = ["496984","493b75","483343","336960","a48149","3e3051"][maxi(job,0)]
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	loft([[0.72,0.35,0.225,0,0],[0.8,0.34,0.22,0,0,"402934"],[0.98,0.256,0.18,0,0,"35465c"],[1.05,0.28,0.205,0,0,"955c35"],[1.085,0.285,0.216,0,0,"f4c160"],[1.29,0.324,0.22,0,0,"263849"],[1.45,0.427,0.256,0,-0.01,"527088"],[1.57,0.38,0.21,0,0,"8097a4"],[1.63,0.215,0.18,0,0,"bd9257"]])
	loft([[1.46,0.255,0.235,0,0],[1.55,0.335,0.27,0,0,"153837"],[1.62,0.292,0.255,0,0,tint],[1.67,0.253,0.208,0,0,"d5a856"]])
	loft([[1.59,0.185,0.163,0,-0.03],[1.74,0.219,0.204,0,-0.034,"242234"],[1.84,0.213,0.21,0,-0.02,"313048"],[1.87,0.233,0.225,0,-0.02,"bc8945"],[2,0.175,0.18,0,0,"465a6d"],[2.056,0.083,0.095,0,0.03,"263341"],[2.061,0.001,0.001,0,0.03,"deb360"]])
	# Overlapping lames taper into the belt. The ridge follows the breastplate.
	for i in 3:
		var y := 1.098+i*.069
		var r := .296+i*.018
		var d := .216+i*.009
		loft([[y,r,d,0,0],[y+.011,r+.004,d+.006,0,0,"b99a69"],
			[y+.023,r+.004,d+.006,0,0,"4b4d52"],[y+.081,r-.014,d-.01,0,0,"303542"]])
	loft([[1.25,.012,.008,0,-.238],[1.44,.038,.023,0,-.264,"979790"],
		[1.53,.014,.006,0,-.265,"535664"]])
	for s in [-1,1]:
		for i in 3:
			var x: float = s*(.138+i*.061)
			loft([[1.283,.009,.009,x*.37,-.226],
				[1.42,.022,.021,x,-.266+i*.024,"687a84"],
				[1.524,.004,.008,x*1.16,-.254+i*.033,"aa9576"]],8)
	# Hammered bevor below the eye slit and a projecting brow.
	loft([[1.645,.135,.16,0,-.045],[1.69,.184,.198,0,-.081,"424956"],
		[1.748,.224,.236,0,-.053,"737982"],[1.758,.224,.238,0,-.053,"b29769"],
		[1.766,.209,.198,0,-.035,"252732"]])
	loft([[1.803,.214,.199,0,-.035],[1.816,.235,.243,0,-.052,"24242b"],
		[1.844,.231,.23,0,-.047,"818893"],[1.88,.209,.209,0,-.023,"464c55"]])
	loft([[1.71,.008,.01,0,-.28],[1.81,.023,.02,0,-.28,"908270"],
		[1.86,.014,.017,0,-.241,"b6a582"]])
	if job>=0:
		# A leather baldric sits over the ribs and under the shoulder trim.
		var strap := []
		for row in [[1.094,-.207,-.166],[1.21,-.105,-.23],[1.36,.033,-.266],
				[1.46,.125,-.284],[1.505,.169,-.261],[1.518,.183,-.257],[1.58,.266,-.19]]:
			strap.append([row[0],.053,.014,row[1],row[2],"ceac77" if row[0]==1.518 else "593930"])
		loft(strap,8)
		for s in [-1,1]:
			# Hinged cheek guards and paired visor pivots.
			loft([[1.645,.014,.025,s*.142,-.142],[1.709,.034,.079,s*.179,-.114,"525666"],
				[1.808,.029,.048,s*.205,-.081,"79818a"],[1.84,.016,.028,s*.208,-.061,trim]],8)
			loft([[1.79,.018,.009,s*.221,-.084],[1.816,.033,.031,s*.225,-.084,trim],
				[1.84,.011,.009,s*.218,-.084,"917858"]],8)
	# Belt boss and paired brass fasteners.
	loft([[1.002,.067,.028,0,-.196],[1.021,.086,.036,0,-.203,"ad8651"],
		[1.087,.086,.038,0,-.205,"49352a"],[1.104,.065,.03,0,-.202,"c19960"]])
	for s in [-1,1]:
		for i in 3:
			var x: float = s*(.052+.042*i)
			var z: float = -.282+.014*i
			loft([[1.708,.009,.009,x,z],[1.741,.009,.009,x,z-.004,"14171b"]],6)
		loft([[1.375,.024,.016,s*.232,-.208],[1.412,.026,.025,s*.232,-.214,"c9a673"],
			[1.427,.006,.008,s*.232,-.208,"e3cc95"]],6)
		loft([[1.777,0.045,0.012,s*0.081,-0.223],[1.790,0.044,0.011,s*0.08,-0.224,"6c7d82"]],6)
		# Raised, swept crests share the armour mesh and follow the torso.
		for j in (2 if job in [-1,0,3,5] else 0):
			var start: float = s*(.42+j*.06)
			var lift := 1.65-j*.046
			var reach: float = start+s*(.065+j*.032)
			loft([[lift-.084,.072,.16,start,0],
				[lift,.079,.13,start,.012,"b07836"],
				[lift+.03,.072,.126,start,.016,"ffcf78"],
				[lift+.104,.047,.085,reach,.035,"244553"],
				[lift+.158,.011,.036,reach+s*.032,.074,"5e9996"],
				[lift+.19,.001,.001,reach+s*.042,.088,"eaba60"]],7)
		for j in 3:
			var x: float = s*(0.39+j*0.012)
			var y := 1.27+j*0.108
			var r := (.12 if job in [1,2] else .145)+j*.011
			loft([[y,r,0.223,x,0],[y+0.034,r+0.012,0.234,x,0,trim],[y+0.09,r,0.222,x,0,plate],[y+0.147,r*0.83,0.221,x,0,"839eb6"],[y+0.21,r*0.45,0.124,x,0,"455775"],[y+0.23,0.001,0.001,x,0,"d5ae63"]],10)
	match job:
		0:
			# Ribbed sallet and overlapping nape guards.
			loft([[1.86,.015,.029,0,-.224],[1.957,.021,.081,0,-.146,"bc956a"],
				[2.065,.017,.127,0,-.043,"95724d"],[2.128,.01,.079,0,.033,"cfb885"],
				[2.137,.002,.025,0,.062,"715d50"]],8)
			loft([[1.83,.225,.218,0,0],[1.89,.217,.22,0,0,"51463b"],
				[2.03,.15,.152,0,.03,"58616b"],[2.112,.045,.054,0,.045,"99917c"]],16)
			for i in 3:
				var y := 1.65+i*.07
				loft([[y,.22,.109,0,.168],[y+.018,.216,.105,0,.16,"a38759"],
					[y+.11,.198,.09,0,.132,"434b53"]],12)
		1:
			# A bent velvet cap with two narrow bands and a wide brim.
			loft([[1.87,.48,.43,0,0],[1.9,.51,.46,0,0,trim],[1.94,.26,.26,0,0,tint],
				[2.05,.23,.22,0,0,"30275d"],[2.09,.22,.21,0,0,trim],
				[2.33,.16,.15,.035,.01,tint],[2.5,.095,.1,.15,.06,"514592"],
				[2.56,.055,.06,.27,.12,tint],[2.51,.002,.003,.43,.17,trim]])
		2:
			loft([[1.59,.31,.29,0,.03],[1.82,.28,.26,0,.042,"522336"],
				[1.9,.29,.29,0,0,trim],[2.05,.246,.245,0,.02,tint],
				[2.16,.11,.14,0,.14,"69293c"],[2.2,.001,.001,0,.27,"391d32"]])
			for side in [-1,1]:
				loft([[1.51,.08,.08,side*.18,.18],[1.64,.13,.12,side*.22,.31,tint],
					[1.66,.018,.02,side*.48,.52,"9f263c"]],7)
		3:
			for side in [-1,1]:
				loft([[1.84,.086,.093,side*.14,0],[2.03,.078,.073,side*.29,.02,"815337"],
					[2.2,.057,.058,side*.48,.06,trim],[2.38,.033,.039,side*.54,.09,"bb8141"],
					[2.54,.002,.002,side*.48,.16,"fff0c3"]],8)
				for k in 2:
					loft([[2.+.16*k,.047,.05,side*(.29+.17*k),.04],
						[2.15+.16*k,.036,.03,side*(.33+.31*k),.06,trim],
						[2.31+.16*k,.002,.002,side*(.29+.44*k),.04,"ffe9be"]],7)
		4:
			for i in 24:
				var a := TAU*i/24
				var b := TAU*(i+1)/24
				var c := Vector3(0,1.97,.28)
				var u := Vector3(sin(a),cos(a),0)
				var v := Vector3(sin(b),cos(b),0)
				for p in [u*.39,u*.44,v*.39,v*.39,u*.44,v*.44]:
					point(c+p,Vector3.BACK,Color(trim))
				if i%2==0:
					for p in [u*.44,(u+v)*.29,v*.44]:
						point(c+p,Vector3.BACK,Color("ffe5a0"))
		5:
			for i in 9:
				var a := TAU*i/9
				var h := 2.26+.2*cos(3*a)
				loft([[1.85,.082,.08,sin(a)*.17,cos(a)*.17],
					[1.97,.084,.085,sin(a)*.21,cos(a)*.21,"4b3953"],
					[2.04,.066,.059,sin(a)*.24,cos(a)*.24,trim],
					[h,.001,.001,sin(a)*.34,cos(a)*.34,"eee3c5"]],6)
		_:
			loft([[2.01,.094,.1,0,.03],[2.067,.096,.11,0,.032,"c99651"],
				[2.103,.069,.083,0,.045,"f9d487"],[2.19,.079,.122,0,.092,tint],
				[2.25,.057,.142,0,.167,"216259"],[2.28,.001,.001,0,.31,"173947"]],9)
	fitting = false
	finish(actor,"Armour",Vector3.ZERO)
	cape(actor,tint,job)

func build(parent,pos,tint,eyes):
	var actor := preload("res://stride.gd").new()
	parent.add_child(actor)
	actor.position = pos
	torso(actor,tint,eyes,-1)
	for s in [-1,1]:
		shaping_leg = true
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var leg_rows := [[-.916,.001,.001,0,-.054],[-.91,.12,.187,0,-.054,"241916"],[-.9,0.12,0.187,0,-0.054,"33242a"],[-0.863,0.121,0.201,0,-0.052,"251e24"],[-0.784,0.118,0.178,0,-0.053,"4e382d"],[-0.7,0.087,0.106,0,0,"654535"],[-0.55,0.135,0.157,0,0.012,"33475b"],[-0.47,0.145,0.152,0,0,"b38147"],[-0.39,0.139,0.163,0,-0.032,"526980"],[-0.33,0.141,0.168,0,0,"263347"],[-0.08,0.171,0.185,0,0,"4b3935"],[0.05,0.13,0.151,0,0,"2a2a3c"]]
		# A fluted knee cop and a leather edge wrap the joint.
		loft([[-.47,.05,.024,0,-.161],[-.424,.119,.047,0,-.159,"c19966"],
			[-.378,.131,.058,0,-.157,"6e7981"],[-.305,.084,.023,0,-.144,"434f61"],
			[-.282,.001,.001,0,-.147,"a98659"]],8)
		loft(leg_rows.slice(7),10)
		var leg = finish(actor,"Leg"+str(s),Vector3(.158*s,.988,0))
		var foot := leg_rows.slice(0,5).duplicate(true)
		joint(leg,"Knee",leg_rows.slice(4,8),10)
		for row in foot:
			row[0] += .784
		foot.append([.058,.083,.101,0,-.015,"513427"])
		foot.append([.086,.001,.001,0,0,"49312b"])
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		loft(foot,10)
		finish(leg.get_node("Knee"),"Ankle",Vector3.DOWN*.314)
		shaping_leg = false
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var arm_rows := [[-0.78,0.046,0.057,0,-0.092],[-0.72,0.121,0.145,0,-0.115,"36252a"],[-0.594,0.124,0.149,0,-0.097,"654438"],[-0.568,0.145,0.152,0,-0.078,"e2a443"],[-0.405,0.16,0.159,0,-0.012,"506780"],[-0.36,0.161,0.153,0,0,"c4955c"],[-0.25,0.128,0.143,0,0.01,"393843"],[0,0.163,0.184,-s*0.06,0,"43566d"]]
		loft(arm_rows.slice(5),9)
		var arm = finish(actor,"Arm"+str(s),Vector3(.397*s,1.501,.014))
		joint(arm,"Elbow",arm_rows.slice(0,6),9)
	return actor

func joint(parent,id,rows,count):
	var pivot: float = rows[-1][0]
	for row in rows:
		row[0] -= pivot
	# Round the exposed end so flexion never reveals the open mesh.
	rows.append([.076,.13,.137,0,0,"334659"])
	rows.append([.136,.069,.074,0,0,"526980"])
	rows.append([.15,.001,.001,0,0,"334659"])
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	loft(rows,count)
	if id=="Elbow":
		# The gauntlet narrows into four articulated knuckle plates.
		for i in 4:
			var y := -.385+i*.039
			loft([[y,.061,.041,0,-.211],[y+.012,.082,.046,0,-.21,"95846b"],
				[y+.037,.076,.044,0,-.206,"535964"]],8)
		for s in [-1,1]:
			loft([[-.196,.012,.01,s*.091,-.19],[-.11,.03,.021,s*.108,-.14,"867c69"],
				[-.018,.021,.015,s*.118,-.103,"b09b77"]],8)
	else:
		loft([[-.326,.111,.134,0,-.053],[-.293,.116,.14,0,-.047,"51555a"],
			[-.274,.105,.126,0,-.036,"ab8b5a"],[-.24,.088,.109,0,-.012,"3f4750"]])
	finish(parent,id,Vector3.UP*pivot)
