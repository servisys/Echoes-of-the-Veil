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
	paint.albedo_texture = ImageTexture.create_from_image(image)

func point(p: Vector3,n: Vector3,c: Color):
	surface.set_uv(Vector2(p.x*3.,p.y*3.+p.z))
	var luma := c.r*.27+c.g*.59+c.b*.14
	super.point(p,n,c.lerp(Color(luma,luma,luma),.15))

func bead(x,y,z,w,h,d,color):
	loft([[y-h,.001,.001,x,z],[y-h*.48,w*.84,d*.84,x,z,color],
		[y+h*.37,w,d,x,z,color],[y+h,.001,.001,x,z,color]],8)

func dress(parent,pos,id):
	var actor := Node3D.new()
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
		loft([[.02,.124,.18,x,-.04],[.12,.13,.19,x,-.04,"33252a"],
			[.22,.094,.1,x,0,"573526"],[.53,.125,.12,x,0,"49312b"],
			[.56,.127,.123,x,0,trim],[.85,.15,.15,x,0,"383340"]],8)
		x = side*.348
		bead(x,.78,-.127,.084,.144,.09,skin)
		loft([[.84,.092,.096,x,-.10],[.89,.12,.12,x,-.1,trim],
			[1.04,.125,.122,x,-.054,cloth],[1.16,.104,.11,x,0,cloth],
			[1.33,.16,.164,x*.92,0,cloth],[1.43,.134,.15,x*.88,0,trim],
			[1.48,.01,.01,x*.81,0,cloth]],9)
	loft([[hem,radius,.297,0,.03],[hem+.05,radius,.295,0,.03,trim],
		[.87,.29,.208,0,0,cloth],[.94,.253,.207,0,0,"553328"],
		[.97,.252,.204,0,0,trim],[1.14,.242,.19,0,0,cloth],
		[1.34,.318,.222,0,0,cloth],[1.46,.304,.194,0,0,cloth],
		[1.53,.125,.134,0,0,"e4cc99"],[1.66,.102,.107,0,0,skin]])
	bead(0,.92,-.216,.066,.071,.02,trim)
	bead(0,1.37,-.231,.043,.066,.023,trim)
	bead(0,1.73,.062,.224,.279,.194,hair)
	loft([[1.525,.055,.086,0,-.071],[1.565,.099,.111,0,-.066,skin],[1.61,.145,.143,0,-.051,skin],
		[1.676,.174,.168,0,-.035,skin],[1.712,.179,.176,0,-.028,skin],[1.745,.176,.164,0,-.031,skin],[1.783,.18,.179,0,-.029,skin],[1.86,.186,.176,0,-.02,skin],
		[1.95,.116,.135,0,.01,skin]])
	bead(0,1.702,-.205,.024,.061,.043,skin)
	bead(0,1.62,-.186,.055,.011,.014,"88483a")
	for side in [-1,1]:
		var x: float = side*.072
		bead(x,1.735,-.196,.027,.009,.009,"ad927c")
		bead(x,1.736,-.204,.010,.009,.005,"271e25")
		bead(x,1.771,-.191,.046,.01,.014,hair)
		bead(side*.19,1.693,-.008,.034,.064,.03,skin)
		bead(side*.155,1.875,-.091,.074,.154,.102,hair)
	bead(0,1.928,-.028,.208,.117,.199,hair)
	match id:
		0,4:
			bead(.035,2.035,.112,.129,.135,.134,hair)
			for i in 6:
				bead(-.194-.065*sin(i*.53),1.806-i*.094,-.08-i*.031,.078,.099,.071,hair)
			bead(-.215,1.264,-.246,.05,.052,.04,trim)
			loft([[1.32,.391,.253,0,.02],[1.358,.397,.26,0,.02,trim],
				[1.487,.388,.244,0,0,"12454c"],[1.56,.174,.165,0,0,cloth]])
		1,5:
			bead(0,1.551,-.115,.162,.169,.132,hair)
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
	finish(actor,"Resident",Vector3.ZERO).scale = Vector3(.84,1.,.91)
	return actor
