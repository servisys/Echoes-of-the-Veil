extends RefCounted

# Light worked out once, when the valley is built. The world is made by code at
# every start, so the engine cannot bake a light map for it. This is the small
# version: a chart of the road seen from above, one value for the warmth that
# lamps and windows leave around them and one for the shade at the foot of
# whatever stands there. Two shaders read it, at the price of one sample, and
# it goes on where a phone has no more lamps to give to a piece of ground.
const CELL := .34
const FROM := Vector2(-17.,-51.)
const SIZE := Vector2i(100,530)
var warm := PackedFloat32Array()
var dark := PackedFloat32Array()

func _init():
	warm.resize(SIZE.x*SIZE.y)
	dark.resize(SIZE.x*SIZE.y)

func stamp(at: Vector2,reach: float,work: Callable):
	var low := Vector2i(((at-Vector2.ONE*reach-FROM)/CELL).floor()).clamp(Vector2i.ZERO,SIZE)
	var high := Vector2i(((at+Vector2.ONE*reach-FROM)/CELL).ceil()).clamp(Vector2i.ZERO,SIZE)
	for y in range(low.y,high.y):
		for x in range(low.x,high.x):
			work.call(y*SIZE.x+x,FROM+(Vector2(x,y)+Vector2.ONE*.5)*CELL)

func lamp(at: Vector3,reach: float,power: float):
	var spot := Vector2(at.x,at.z)
	stamp(spot,reach,func(i: int,p: Vector2):
		var fall := maxf(0.,1.-p.distance_to(spot)/reach)
		warm[i] += power*fall*fall)

func shade(at: Vector3,radius: float,width: float,power: float):
	var spot := Vector2(at.x,at.z)
	stamp(spot,radius+width,func(i: int,p: Vector2):
		dark[i] = maxf(dark[i],power*clampf(1.-(p.distance_to(spot)-radius)/width,0.,1.)))

func wall(box: AABB,width: float,power: float):
	var middle := Vector2(box.get_center().x,box.get_center().z)
	var half := Vector2(box.size.x,box.size.z)*.5
	stamp(middle,maxf(half.x,half.y)+width,func(i: int,p: Vector2):
		var out := ((p-middle).abs()-half).max(Vector2.ZERO).length()
		dark[i] = maxf(dark[i],power*clampf(1.-out/width,0.,1.)))

func build(land):
	for at in land.lamps:
		lamp(at,5.4,.34)
	for box: AABB in land.buildings:
		wall(box.grow(-.2),1.3,.85)
		# The windows of a house light the street before it.
		var middle := box.get_center()
		if middle.z<20.:
			for s in [-1,1]:
				lamp(Vector3(middle.x-signf(middle.x)*(box.size.x*.5+.5),0,middle.z+s*1.62),2.8,.26)
	for spot in land.blockers:
		if spot.y<1.5:
			shade(spot,spot.y*.55,1.,.7)
	var data := PackedByteArray()
	data.resize(SIZE.x*SIZE.y*2)
	for i in SIZE.x*SIZE.y:
		data[i*2] = int(clampf(warm[i],0.,1.)*255.)
		data[i*2+1] = int(clampf(dark[i],0.,1.)*255.)
	var chart := ImageTexture.create_from_image(Image.create_from_data(SIZE.x,SIZE.y,false,Image.FORMAT_RG8,data))
	var place := Vector4(FROM.x,FROM.y,SIZE.x*CELL,SIZE.y*CELL)
	for paint: ShaderMaterial in [land.scenery.lit,land.soil]:
		paint.set_shader_parameter("pools",chart)
		paint.set_shader_parameter("pools_at",place)
