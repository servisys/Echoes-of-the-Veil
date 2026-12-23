extends "res://wanderer.gd"

# Clothing, hair and accessories share a single vertex-painted mesh per resident.
const COATS = ["294447","34404d","48394f","65352c","32473f","594933"]
const HAIR = ["5e3023","463126","b9afc9","523226","312335","b8aa94"]
const SKIN = ["e3a673","a56a45","c49278","b47555","e2ae7b","ac7450"]

func _init():
	super._init()
	var image := Image.create(64,64,false,Image.FORMAT_RGB8)
	for y in 64:
		for x in 64:
			var grain := .94+.025*sin(x*17.+y*31.)+.018*sin(x*3.)*cos(y*7.)
			image.set_pixel(x,y,Color(grain,grain,grain))
	image.generate_mipmaps()
	paint.albedo_texture = ImageTexture.create_from_image(image)

var arm := 0
var eyes := false
var oval_center := Vector3.ZERO
var oval_size := Vector3.ZERO
var pleats := false

func point(p: Vector3,n: Vector3,c: Color):
	if oval_size.x>0.:
		n = ((p-oval_center)/(oval_size*oval_size)).normalized()
	if pleats:
		var angle := atan2(p.x,p.z)
		var depth := 1.-smoothstep(.2,.94,p.y)
		var fold := sin(13.*angle+p.y*1.6)+.34*sin(19.*angle-p.y)
		p += Vector3(sin(angle),0,cos(angle))*fold*.019*depth
		n = (n-Vector3(cos(angle),0,-sin(angle))*.46*cos(13.*angle+p.y*1.6)*depth).normalized()
		c = c.darkened(.09*depth*(1.-fold*.7))
	# Tighten the silhouette above the collar, including hair and hats.
	var taper := smoothstep(1.48,1.63,p.y)
	p.x *= 1.-.13*taper
	p.z *= 1.-.13*taper
	p.y -= maxf(0.,p.y-1.49)*.16
	var shade := .32*(1.-smoothstep(.02,.31,p.y))
	shade += .15*exp(-absf(p.y-.91)*19.)+.2*exp(-absf(p.y-1.52)*28.)
	c = c.darkened(shade)
	# Blend the collar into the neck and the coat into the waist.
	var spine := smoothstep(.91,1.26,p.y)
	var head := smoothstep(1.47,1.6,p.y)
	if eyes:
		surface.set_bones(PackedInt32Array([9,0,0,0]))
		surface.set_weights(PackedFloat32Array([1.,0.,0.,0.]))
	elif arm:
		var sleeve := 1.-smoothstep(1.29,1.47,p.y)
		var forearm := 1.-smoothstep(1.06,1.23,p.y)
		var palm := 1.-smoothstep(.795,.89,p.y)
		surface.set_bones(PackedInt32Array([arm,1,arm+2,arm+4]))
		surface.set_weights(PackedFloat32Array([sleeve-forearm,1.-sleeve,forearm-palm,palm]))
	else:
		surface.set_bones(PackedInt32Array([0,1,2,0]))
		surface.set_weights(PackedFloat32Array([1.-spine,spine-head,head,0]))
	surface.set_uv(Vector2(p.x*3.,p.y*3.+p.z))
	var luma := c.r*.27+c.g*.59+c.b*.14
	super.point(p,n,c.lerp(Color(luma,luma,luma),.15))

func bead(x,y,z,w,h,d,color):
	oval_center = Vector3(x,y,z)
	oval_size = Vector3(w,h,d)
	loft([[y-h,.001,.001,x,z],[y-h*.68,w*.73,d*.73,x,z,color],
		[y,w,d,x,z,color],[y+h*.68,w*.73,d*.73,x,z,color],[y+h,.001,.001,x,z,color]],8)
	oval_size = Vector3.ZERO

func dress(parent,pos,id):
	var actor := Skeleton3D.new()
	for bone in ["Root","Spine","Head","Left","Right","LeftElbow","RightElbow","LeftHand","RightHand","Eyes"]:
		actor.add_bone(bone)
	var pivots := [Vector3.ZERO,Vector3.UP*.94,Vector3.UP*.59,Vector3(-.28,.44,0),Vector3(.28,.44,0),
		Vector3(-.012,-.24,0),Vector3(.012,-.24,0),Vector3(0,-.29,-.084),Vector3(0,-.29,-.084),Vector3(0,.166,-.16)]
	for i in range(1,pivots.size()):
		actor.set_bone_parent(i,[-1,0,1,1,1,3,4,5,6,2][i])
		var pivot: Vector3 = pivots[i]
		actor.set_bone_rest(i,Transform3D(Basis.IDENTITY,pivot))
	actor.reset_bone_poses()
	actor.set_meta("phase",float(id)*1.75+pos.z*.21)
	actor.set_meta("role",id)
	parent.add_child(actor)
	actor.position = pos
	var cloth: String = COATS[id]
	var hair: String = HAIR[id]
	var skin: String = SKIN[id]
	var trim := "a68450" if id<3 else "ad9164"
	var hem := .63 if id in [1,3,5] else .15
	var radius := .35 if hem>.5 else .46
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1,1]:
		var x: float = side*.146
		loft([[.012,.108,.178,x,-.05],[.046,.117,.19,x,-.05,"271e1d"],
			[.094,.115,.183,x,-.05,"412c26"],[.144,.098,.123,x,-.014,"49312b"],
			[.19,.093,.106,x,0,"392825"],[.22,.104,.11,x,0,"573526"],
			[.26,.096,.105,x,0,"46312b"],[.53,.117,.115,x,0,"49312b"],
			[.56,.127,.123,x,0,trim],[.85,.15,.15,x,0,"383340"]],8)
		arm = 3 if side<0 else 4
		x = side*.348
		# Palm, offset thumb and rounded fingertips.
		loft([[.733,.054,.053,x,-.13],[.756,.073,.064,x,-.132,skin],
			[.821,.078,.073,x,-.117,skin],[.865,.065,.063,x,-.092,skin]],8)
		for j in 4:
			var u: float = x+(j-1.5)*.032
			var low := .674+.015*absf(j-1.4)
			loft([[low,.006,.007,u,-.146],[low+.018,.016,.026,u,-.142,skin],
				[.761,.018,.032,u,-.149,skin]],8)
		bead(x-side*.062,.772,-.18,.026,.057,.032,skin)
		loft([[.84,.092,.096,x,-.10],[.89,.12,.12,x,-.1,trim],
			[1.04,.125,.122,x,-.054,cloth],[1.16,.104,.11,x,0,cloth],
			[1.33,.137,.144,x*.92,0,cloth],[1.37,.136,.142,x*.91,0,trim],
			[1.414,.12,.128,x*.88,0,cloth],[1.45,.089,.092,x*.85,0,cloth],
			[1.48,.01,.01,x*.81,0,cloth]],9)
		arm = 0
	pleats = true
	loft([[hem,radius,.297,0,.03],[hem+.05,radius,.295,0,.03,trim],
		[.87,.29,.208,0,0,cloth],[.94,.253,.207,0,0,"553328"],
		[.97,.252,.204,0,0,trim],[1.14,.242,.19,0,0,cloth],
		[1.34,.318,.222,0,0,cloth],[1.46,.304,.194,0,0,cloth],
		[1.53,.125,.134,0,0,"e4cc99"],[1.66,.102,.107,0,0,skin]],36)
	pleats = false
	bead(0,.92,-.216,.066,.071,.02,trim)
	for i in 4:
		bead(.022,1.004+i*.081,-.206,.013,.016,.018,trim)
	for side in [-1,1]:
		loft([[.993,.012,.014,.025*side,-.202],
			[1.31,.025,.02,.175*side,-.184,"53382a"],
			[1.446,.021,.022,.21*side,-.146,trim]],8)
	bead(0,1.37,-.231,.043,.066,.023,trim)
	bead(0,1.73,.062,.224,.279,.194,hair)
	loft([[1.525,.055,.086,0,-.071],[1.565,.099,.111,0,-.066,skin],[1.61,.145,.143,0,-.051,skin],
		[1.676,.174,.168,0,-.035,skin],[1.712,.179,.176,0,-.028,skin],[1.745,.176,.164,0,-.031,skin],[1.783,.18,.179,0,-.029,skin],[1.86,.186,.176,0,-.02,skin],
		[1.95,.116,.135,0,.01,skin]])
	loft([[1.655,.013,.012,0,-.209],[1.672,.029,.026,0,-.219,skin],
		[1.687,.019,.027,0,-.226,skin],[1.744,.016,.012,0,-.197,skin]])
	bead(0,1.62,-.19,.049,.008,.01,"864438")
	bead(0,1.612,-.187,.036,.007,.012,"b87360")
	for side in [-1,1]:
		var x: float = side*.072
		eyes = true
		bead(x,1.738,-.191,.039,.017,.011,"6b4334")
		bead(x,1.735,-.199,.029,.010,.006,"c7ab92")
		bead(x,1.736,-.204,.011,.009,.005,"271e25")
		eyes = false
		bead(x,1.766,-.197,.042,.008,.013,hair)
		loft([[1.769,.015,.014,side*.174,-.11],
			[1.857,.042,.046,side*.129,-.143,hair],
			[1.961,.073,.059,side*.063,-.123,hair]],8)
		bead(side*.19,1.693,-.008,.034,.064,.03,skin)
		if id in [1,5]:
			bead(side*.155,1.806,-.091,.058,.077,.081,hair)
		else:
			bead(side*.155,1.875,-.091,.074,.154,.102,hair)
	bead(0,1.928,-.028,.208,.117,.199,hair)
	match id:
		0,4:
			bead(.035,2.035,.112,.129,.135,.134,hair)
			for i in 6:
				var bx := -.194-.065*sin(i*.53)
				var by := 1.806-i*.094
				bead(bx,by,-.08-i*.031,.066,.099,.063,hair)
				bead(bx+.038*(1 if i%2 else -1),by,-.122-i*.031,.041,.067,.039,hair)
			bead(-.215,1.264,-.246,.05,.052,.04,trim)
			loft([[1.32,.368,.253,0,.02],[1.345,.375,.26,0,.02,trim],
				[1.415,.365,.249,0,0,"12454c"],[1.476,.312,.227,0,0,"194047"],
				[1.526,.221,.187,0,0,cloth],[1.56,.151,.15,0,0,cloth]])
		1,5:
			loft([[1.414,.023,.024,0,-.165],[1.468,.105,.069,0,-.149,hair],
				[1.571,.151,.093,0,-.126,hair],[1.614,.148,.061,0,-.102,hair]])
			for j in range(-4,5):
				var x := j*.031
				var rise := absf(x)*.79
				var shade := Color(hair).darkened(.13+.09*sin(j*4.)).to_html(false)
				loft([[1.409+rise,.003,.003,x*.79,-.193],
					[1.524+rise*.55,.031,.028,x,-.207+rise*.54,shade],
					[1.593+rise,.018,.021,x*1.13,-.182+rise,shade]],8)
			for s in [-1,1]:
				loft([[1.573,.007,.009,s*.106,-.188],
					[1.622,.036,.027,s*.069,-.212,hair],[1.65,.026,.021,s*.023,-.219,hair]],8)
			loft([[1.84,.381,.36,0,0],[1.885,.394,.364,0,0,"402820"],
				[1.9,.232,.235,0,0,"865537"],[1.946,.223,.227,0,0,trim],
				[2.069,.186,.188,0,0,"613922"],[2.071,.001,.001,0,0,"77462a"]])
			for i in 7:
				bead(-.263+i*.086,1.421-.078*i,-.192,.059,.069,.049,"9d6339")
			bead(.272,.865,-.182,.137,.16,.086,"794632")
		2:
			loft([[1.13,.345,.149,0,.162],[1.87,.261,.227,0,.065,cloth],
				[2.008,.215,.226,0,.02,cloth],[2.116,.01,.01,0,.032,"a18dba"]])
			for s in [-1,1]:
				bead(s*.204,1.628,-.094,.067,.378,.132,"aa90bc")
			bead(0,1.88,-.218,.041,.086,.023,trim)
		3:
			bead(0,1.96,0,.237,.16,.226,"eed9af")
			bead(0,.903,-.196,.239,.31,.053,"dbc292")
	var body = finish(actor,"Resident",Vector3.ZERO)
	body.scale = Vector3(.84,1.,.91)
	body.skeleton = NodePath("..")
	body.skin = actor.create_skin_from_rest_transforms()
	return actor

static func greet(actor: Skeleton3D,time: float,distance: float,look:=0.):
	var role: int = actor.get_meta("role")
	var t: float = time*(.94+.031*role)+actor.get_meta("phase")
	var near := 1.-smoothstep(2.4,5.5,distance)
	# Trigger once on approach. A wider exit radius avoids repeated greetings.
	if distance>5.2 and actor.has_meta("welcome"):
		actor.remove_meta("welcome")
	elif distance<4.2 and not actor.has_meta("welcome"):
		actor.set_meta("welcome",time)
	var elapsed := fposmod(time-float(actor.get_meta("welcome",time)),TAU*100.)
	var cycle := 1.96+elapsed*(.96+.037*role)
	var gesture := smoothstep(1.96,2.52,cycle)*(1.-smoothstep(3.35,4.24,cycle))*near
	var nod := sin(PI*clampf((cycle-2.1)/.78,0.,1.))*near
	nod += .41*near*pow(maxf(0.,cos(t*.87)),14.)
	var breath := sin(t*1.78)+.17*sin(t*3.56)
	var shift := sin(t*.87)+.28*sin(t*1.62)
	var glance := sin(t*.93)*(.23-.18*near)+clampf(look,-.61,.61)*near
	var blink := 1.-smoothstep(.014,.102,absf(fposmod(t+.25*sin(t*1.4),3.83)-2.94))
	actor.set_bone_pose_scale(9,Vector3(1.,1.-.94*blink,1.))
	actor.set_bone_pose_position(1,Vector3(.029*shift,.94+.009*breath,-.016*gesture))
	actor.set_bone_pose_rotation(1,Quaternion.from_euler(Vector3(.032*breath-.079*nod,.068*shift+.1*gesture,-.036*shift)))
	actor.set_bone_pose_rotation(2,Quaternion.from_euler(Vector3(-.175*nod+.036*sin(t*1.45),glance-.06*shift,.05*sin(t*.77)-.063*gesture)))
	# Mira waves, the merchants present their wares, the others gesture in conversation.
	var wave := gesture if role==0 else 0.
	var offer := gesture if role in [4,5] else 0.
	for i in 2:
		var side := 2.*i-1.
		var lead := i==int(role%2==0)
		var motion := gesture if lead else gesture*.19
		var drift := sin(t*1.46+side)*.052
		var reach := .34*motion+(.38*wave if lead else 0.)
		var spread := .08+.025*breath+.34*motion
		actor.set_bone_pose_rotation(3+i,Quaternion.from_euler(Vector3(-.085+drift+reach,-side*.14*motion,side*spread)))
		var bend := .24+.065*sin(t*1.52+side-.42)+.72*motion
		if lead:
			bend += 1.16*wave-.22*offer
		actor.set_bone_pose_rotation(5+i,Quaternion.from_euler(Vector3(bend,side*(.14+.24*motion),side*.054*shift)))
		var flick := .42*wave*sin(10.*elapsed) if lead else 0.
		var wrist := .06*breath-.36*motion+(.63*wave if lead else 0.)
		actor.set_bone_pose_rotation(7+i,Quaternion.from_euler(Vector3(wrist,side*(.13+offer*.52),flick+.08*drift)))
