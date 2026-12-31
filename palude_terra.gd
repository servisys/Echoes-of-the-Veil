extends "res://reame_terra.gd"

# The Bassa dei Lumi: a bog under a night that does not end. Islands of moss
# in black water, a village on stilts, and mushrooms that give the only light.
const PIER := Vector2(-160,112)
const TOWN := Vector2(-86,72)
const WISPS := [Vector2(-112,-26),Vector2(-132,-56),Vector2(-108,-84),Vector2(-128,-118)]
const FLAMES := [Vector2(14,-62),Vector2(38,-78),Vector2(60,-98),Vector2(86,-108),Vector2(110,-96)]
const RING := Vector2(98,78)
const STAGE := Vector2(160,-18)
# The still-house, see palude_vita.gd.
const STILL := Vector2(64,-26)
const PLANKS := .75

func _init():
	super(2,3911)
	fixed = {0:-1.6,1:.35,2:.3,3:.4}
	paths = [
		[PIER+Vector2(8,0),Vector2(-136,104),Vector2(-114,88),TOWN],
		[TOWN,Vector2(-54,58),Vector2(-20,50),Vector2(20,44),Vector2(58,58),RING+Vector2(-9,-4)],
		[TOWN,Vector2(-90,40),Vector2(-104,8),WISPS[0],WISPS[1],WISPS[2],WISPS[3]],
		[Vector2(20,44),Vector2(18,10),Vector2(4,-26),FLAMES[0],FLAMES[1],FLAMES[2],FLAMES[3],FLAMES[4]],
		[Vector2(58,58),Vector2(84,26),Vector2(116,0),STAGE+Vector2(-12,3)],
		[Vector2(4,-26),Vector2(-48,-20),Vector2(-104,8)],
		[Vector2(116,0),Vector2(118,-50),FLAMES[4],Vector2(150,-122)],
		[RING+Vector2(-9,-4),Vector2(118,112),Vector2(160,132)],
		[Vector2(-20,50),Vector2(-16,92),Vector2(-34,132),Vector2(-84,140),TOWN],
		[Vector2(-16,92),Vector2(34,118),Vector2(64,142)],
		[Vector2(-104,8),Vector2(-150,14),Vector2(-148,-34)],
		[FLAMES[0],Vector2(-20,-96),Vector2(-34,-142)],
		[Vector2(84,26),Vector2(74,0),STILL,Vector2(38,-40),Vector2(4,-26)],
	]
	level = [Vector3(TOWN.x,TOWN.y,24),Vector3(RING.x,RING.y,13),Vector3(STAGE.x,STAGE.y,20)]
	level.append(Vector3(FLAMES[0].x,FLAMES[0].y,6))
	for p in WISPS:
		level.append(Vector3(p.x,p.y,10))
	for p in FLAMES.slice(1)+[Vector2(150,-122),Vector2(160,132),Vector2(-34,132),Vector2(64,142),Vector2(-148,-34),Vector2(-34,-142),Vector2(-48,-20),Vector2(18,10),Vector2(118,-50),Vector2(180,56),Vector2(-60,-128),Vector2(176,-150),Vector2(-150,14)]:
		level.append(Vector3(p.x,p.y,7))
	level.append(Vector3(STILL.x,STILL.y,15))
	for i in range(4,level.size()):
		fixed[i] = .4

func raw(x: float,z: float) -> float:
	var h := .12+noise.get_noise_2d(x*1.7,z*1.7)*2.6+detail.get_noise_2d(x,z)*.7
	h = maxf(h,-.8)+rim(maxf(x,0.),z)
	# Open water under the pier.
	h = lerpf(minf(h,-1.3),h,maxf(smoothstep(3.,9.,absf(z-PIER.y)),smoothstep(-152.,-147.,x)))
	# The river that brings the boat, to the west.
	return lerpf(h,-3.4,smoothstep(-160.,-178.,x+4.*sin(z*.05)))

func along(_x: float,_z: float,h: float,walked: float) -> float:
	return lerpf(h,maxf(h,.26),smoothstep(.1,.6,walked)) if h>-1.2 else h

func bound(p: Vector2) -> Vector2:
	if absf(p.y-PIER.y)<1.3 and p.x<PIER.x+10.:
		return Vector2(maxf(p.x,PIER.x-5.),p.y)
	return super.bound(Vector2(maxf(p.x,-158.-4.*sin(p.y*.05)),p.y))

func deck(x: float,z: float,h: float) -> float:
	var d := Vector2(x,z).distance_to(TOWN)
	if d<29.:
		return lerpf(PLANKS,maxf(h,-.3),smoothstep(25.2,29.,d))
	if absf(z-PIER.y)<1.5 and x<PIER.x+13. and x>PIER.x-7.:
		return maxf(h,.32)
	return h

func tint(x: float,z: float,walked: float) -> Color:
	return Color(walked,smoothstep(-.05,.3,noise.get_noise_2d(x*1.4+800.,z*1.4)),0)
