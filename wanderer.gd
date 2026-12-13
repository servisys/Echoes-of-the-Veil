extends RefCounted

# A ring profile describes the changing width, depth and slope of a piece of armour.
var surface := SurfaceTool.new()
var paint := StandardMaterial3D.new()

func _init():
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.roughness = 0.74

func point(p: Vector3,n: Vector3,c: Color):
	surface.set_normal(n)
	surface.set_color(c)
	surface.add_vertex(p)

func at(row,angle) -> Vector3:
	return Vector3(row[3]+row[1]*sin(angle),row[0],row[4]+row[2]*cos(angle))

func loft(rows, count:=12):
	for i in range(1,rows.size()):
		var low = rows[i-1]
		var high = rows[i]
		var shade := Color(high[5])
		for j in count:
			var a := TAU*j/count
			var b := TAU*(j+1)/count
			var pa := at(low,a)
			var pb := at(low,b)
			var pc := at(high,a)
			var pd := at(high,b)
			var normal := (pb-pa).cross(pc-pa).normalized()
			var c := shade.darkened(0.055+0.055*sin(j*4.82))
			var light := shade.lerp(Color.WHITE,0.055)
			point(pa,normal,c)
			point(pc,normal,light)
			point(pd,normal,light)
			point(pd,normal,light)
			point(pb,normal,c)
			point(pa,normal,c)

func finish(parent,id,origin):
	var node := MeshInstance3D.new()
	node.mesh = surface.commit()
	node.material_override = paint
	node.name = id
	parent.add_child(node)
	node.position = origin
	return node

func cape(actor,tint):
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cloth := Color(tint)
	for i in 14:
		for j in 24:
			for corner in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(1,0),Vector2(1,1),Vector2(0,1)]:
				var x: float = (j+corner.x)/12.0-1.0
				var t: float = (i+corner.y)/14.0
				var fold := sin(x*14+t*1.6)
				var p := Vector3(x*(0.255+t*0.16),1.58-t*(1.12-0.09*absf(x)),0.302+0.123*t*t+fold*0.046)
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
	for i in 16:
		var a := PI*i/8
		var b := PI*(i+1)/8
		var center := Vector3(0,1.14,0.381)
		var gold := Color("ffe299") if i%2 else Color("b88643")
		point(center+Vector3.BACK*0.04,Vector3.BACK,gold)
		point(center+Vector3(sin(a)*0.158,cos(a)*0.267,0)*(1.0 if i%4==0 else 0.38),Vector3.BACK,gold)
		point(center+Vector3(sin(b)*0.158,cos(b)*0.267,0)*(1.0 if (i+1)%4==0 else 0.38),Vector3.BACK,gold)
	finish(cloak,"Sun",Vector3.ZERO)

func build(parent,pos,tint,eyes):
	var actor := preload("res://stride.gd").new()
	parent.add_child(actor)
	actor.position = pos
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	loft([[0.72,0.35,0.225,0,0],[0.8,0.34,0.22,0,0,"402934"],[0.98,0.256,0.18,0,0,"35465c"],[1.05,0.28,0.205,0,0,"955c35"],[1.085,0.285,0.216,0,0,"f4c160"],[1.29,0.324,0.22,0,0,"263849"],[1.45,0.427,0.256,0,-0.01,"527088"],[1.57,0.38,0.21,0,0,"8097a4"],[1.63,0.215,0.18,0,0,"bd9257"]])
	loft([[1.46,0.255,0.235,0,0],[1.55,0.335,0.27,0,0,"153837"],[1.62,0.292,0.255,0,0,tint],[1.67,0.253,0.208,0,0,"d5a856"]])
	loft([[1.59,0.185,0.163,0,-0.03],[1.74,0.219,0.204,0,-0.034,"242234"],[1.84,0.213,0.21,0,-0.02,"313048"],[1.87,0.233,0.225,0,-0.02,"bc8945"],[2,0.175,0.18,0,0,"465a6d"],[2.056,0.083,0.095,0,0.03,"263341"],[2.061,0.001,0.001,0,0.03,"deb360"]])
	for s in [-1,1]:
		loft([[1.765,0.062,0.019,s*0.081,-0.223],[1.796,0.061,0.018,s*0.08,-0.224,eyes]],6)
		# Raised, swept crests share the armour mesh and follow the torso.
		for j in 3:
			var start: float = s*(.48+j*.073)
			var lift := 1.65-j*.046
			var reach: float = start+s*(.065+j*.032)
			loft([[lift-.084,.072,.16,start,0],
				[lift,.079,.13,start,.012,"b07836"],
				[lift+.03,.072,.126,start,.016,"ffcf78"],
				[lift+.104,.047,.085,reach,.035,"244553"],
				[lift+.158,.011,.036,reach+s*.032,.074,"5e9996"],
				[lift+.19,.001,.001,reach+s*.042,.088,"eaba60"]],7)
		for j in 3:
			var x: float = s*(0.45+j*0.016)
			var y := 1.27+j*0.108
			var r := 0.22+j*0.014
			loft([[y,r,0.247,x,0],[y+0.034,r+0.012,0.262,x,0,"edb859"],[y+0.09,r,0.243,x,0,"496984"],[y+0.147,r*0.83,0.221,x,0,"839eb6"],[y+0.21,r*0.45,0.124,x,0,"455775"],[y+0.23,0.001,0.001,x,0,"d5ae63"]],10)
	loft([[2.01,.094,.1,0,.03],[2.067,.096,.11,0,.032,"c99651"],
		[2.103,.069,.083,0,.045,"f9d487"],[2.19,.079,.122,0,.092,tint],
		[2.25,.057,.142,0,.167,"216259"],[2.28,.001,.001,0,.31,"173947"]],9)
	finish(actor,"Armour",Vector3.ZERO)
	cape(actor,tint)
	for s in [-1,1]:
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var leg_rows := [[-0.91,0.12,0.187,0,-0.054],[-0.863,0.136,0.221,0,-0.062,"251e24"],[-0.784,0.132,0.188,0,-0.053,"4e382d"],[-0.7,0.102,0.13,0,0,"654535"],[-0.55,0.135,0.157,0,0.012,"33475b"],[-0.47,0.145,0.152,0,0,"b38147"],[-0.39,0.139,0.163,0,-0.032,"526980"],[-0.33,0.141,0.168,0,0,"263347"],[-0.08,0.171,0.185,0,0,"4b3935"],[0.05,0.13,0.151,0,0,"2a2a3c"]]
		loft(leg_rows.slice(5),10)
		var leg = finish(actor,"Leg"+str(s),Vector3(0.184*s,0.925,0))
		joint(leg,"Knee",leg_rows.slice(0,6),10)
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var arm_rows := [[-0.78,0.046,0.057,0,-0.092],[-0.72,0.121,0.145,0,-0.115,"36252a"],[-0.594,0.124,0.149,0,-0.097,"654438"],[-0.568,0.145,0.152,0,-0.078,"e2a443"],[-0.405,0.16,0.159,0,-0.012,"506780"],[-0.36,0.161,0.153,0,0,"c4955c"],[-0.25,0.128,0.143,0,0.01,"393843"],[0,0.163,0.184,-s*0.06,0,"43566d"]]
		loft(arm_rows.slice(5),9)
		var arm = finish(actor,"Arm"+str(s),Vector3(0.517*s,1.409,0.014))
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
	finish(parent,id,Vector3.UP*pivot)
