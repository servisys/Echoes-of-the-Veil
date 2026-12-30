extends "res://reame_terra.gd"

# The Nevi Mute: a bowl under the mountain that came down. The lake lies in
# the middle, the gully climbs to the north, the choir stands to the east.
const LANDING := Vector2(-176,112)
const TOWN := Vector2(-96,60)
const LAKE := Vector2(20,34)
const LAKE_SIZE := Vector2(42,31)
const PIPES := Vector2(104,-84)
const FOOT := Vector2(-50,-46)
const WHISTLE := Vector2(-62,-136)
const CHOIR := Vector2(156,26)
# The quarry of voices, see nevi_vita.gd.
const QUARRY := Vector2(108,84)
const ICE := 1.2

func _init():
	super(1,2207)
	fixed = {0:0.,2:9.}
	paths = [
		[LANDING,Vector2(-150,100),Vector2(-124,80),TOWN],
		[TOWN,Vector2(-66,52),Vector2(-42,58),Vector2(-24,74),Vector2(18,78),Vector2(58,66),Vector2(84,42),Vector2(116,30),CHOIR+Vector2(-10,-1)],
		[TOWN,Vector2(-88,26),Vector2(-68,-6),FOOT,Vector2(-46,-68),Vector2(-58,-90),Vector2(-52,-112),WHISTLE],
		[Vector2(-68,-6),Vector2(-34,-14),Vector2(14,-16),Vector2(56,-30),Vector2(84,-58),PIPES+Vector2(-4,9)],
		[Vector2(84,42),Vector2(82,6),Vector2(56,-30)],
		[Vector2(18,78),Vector2(24,106),Vector2(48,130),Vector2(96,132),Vector2(148,112)],
		[TOWN,Vector2(-104,96),Vector2(-88,126),Vector2(-40,138),Vector2(24,106)],
		[Vector2(-88,26),Vector2(-128,14),Vector2(-160,-22),Vector2(-168,-70),Vector2(-140,-112)],
		[PIPES+Vector2(-4,9),Vector2(140,-86),Vector2(172,-118)],
		[Vector2(116,30),Vector2(134,-14),Vector2(140,-86)],
		[Vector2(14,-16),Vector2(22,-60),Vector2(30,-104),Vector2(26,-142)],
		[Vector2(84,42),Vector2(94,62),QUARRY,Vector2(98,108),Vector2(96,132)],
	]
	level = [Vector3(LANDING.x,LANDING.y,10),Vector3(TOWN.x,TOWN.y,30),Vector3(PIPES.x,PIPES.y,17),Vector3(WHISTLE.x,WHISTLE.y,7),Vector3(CHOIR.x,CHOIR.y,24),
		Vector3(FOOT.x,FOOT.y,6),Vector3(148,112,10),Vector3(-140,-112,10),Vector3(172,-118,9),Vector3(26,-142,9),Vector3(-88,126,9),
		Vector3(-168,-70,7),Vector3(96,132,7),Vector3(22,-60,7),Vector3(134,-14,7),Vector3(-160,-22,7),Vector3(-34,-14,6),Vector3(184,92,8),Vector3(-190,46,7),Vector3(66,-138,7),Vector3(-40,138,7),Vector3(QUARRY.x,QUARRY.y,16)]

func raw(x: float,z: float) -> float:
	var h := 4.+noise.get_noise_2d(x,z)*7.+detail.get_noise_2d(x,z)*.9+rim(x,z)
	# The mountain that came down, and the gully in its side.
	var up := Vector2(x+70.,(z+168.)*.85).length()
	h += 46.*pow(maxf(0.,1.-up/128.),1.5)
	var middle := gully(z)
	h -= 7.*exp(-pow((x-middle)/11.,2.))*smoothstep(-44.,-62.,z)*smoothstep(-134.,-118.,z)
	var ring := lake(x,z)
	return lerpf(ICE,h,smoothstep(1.,1.55,ring))

static func gully(z: float) -> float:
	return -52.-6.*sin((z+68.)*.07)

# Under 1 on the ice.
static func lake(x: float,z: float) -> float:
	var way := Vector2((x-LAKE.x)/LAKE_SIZE.x,(z-LAKE.y)/LAKE_SIZE.y)
	return way.length()+.07*sin(way.angle()*3.+1.)+.04*sin(way.angle()*7.)

func tint(x: float,z: float,walked: float) -> Color:
	return Color(walked*float(lake(x,z)>1.),0,1.-smoothstep(.96,1.05,lake(x,z)))
