extends Node

# Which colours the sky has. The lands say only their hour, with the parameters
# they always gave to the material of the sky (age, hour, far_*, daylight, ember,
# beyond); here each becomes a row of colours, and the water gets the same row,
# so that it repeats the sky that is really above it.
# low, mid, top: the air from the horizon up. blaze: the light on the clouds.
# wool: the clouds without it. west: where the light is.
const WEST := Vector3(-.44,.14,-1.)
const EAST := Vector3(1.,.13,-.12)
const SAID := ["age","hour","daylight","ember","beyond","far_low","far_mid","far_top","far_silk","far_way","far_signs"]
const PLAIN := {"stars":0.,"silk":0.,"silk_high":.33,"silk_hue":Vector3(.10,.62,.42),"disc":0.,"much":1.}
# The road: the eclipse, then the three endings.
const AGES := [
	{"low":Vector3(.215,.088,.066),"mid":Vector3(.078,.046,.072),"top":Vector3(.013,.018,.046),"blaze":Vector3(1.30,.37,.155),"wool":Vector3(.062,.062,.098),"disc":-1.},
	{"low":Vector3(.06,.16,.17),"mid":Vector3(.03,.115,.13),"top":Vector3(.010,.035,.062),"blaze":Vector3(.24,1.10,.92),"wool":Vector3(.035,.075,.095),"disc":-.35,"silk":.55,"silk_hue":Vector3(.06,.62,.54),"stars":.3},
	{"low":Vector3(.10,.135,.235),"mid":Vector3(.045,.066,.135),"top":Vector3(.012,.018,.052),"blaze":Vector3(.40,.50,.80),"wool":Vector3(.036,.044,.080),"stars":1.,"much":.7},
	{"low":Vector3(.86,.47,.24),"mid":Vector3(.46,.33,.31),"top":Vector3(.17,.22,.36),"blaze":Vector3(1.65,.88,.40),"wool":Vector3(.30,.25,.30),"disc":.6}]
# Under wool, never blue: a day of living Valbruma, at noon and near its ends.
const NOON := {"low":Vector3(.37,.37,.39),"mid":Vector3(.25,.265,.30),"top":Vector3(.115,.135,.18),"blaze":Vector3(.78,.75,.68),"wool":Vector3(.205,.220,.255)}
const DUSK := {"low":Vector3(.52,.32,.22),"mid":Vector3(.29,.22,.22),"top":Vector3(.105,.115,.165),"blaze":Vector3(1.55,.62,.20),"wool":Vector3(.170,.145,.165)}
# The eastern shore: before dawn, the sun, the hour kept for ever, a morning.
const HOURS := [
	{"low":Vector3(.80,.43,.30),"mid":Vector3(.37,.25,.32),"top":Vector3(.10,.115,.225),"blaze":Vector3(1.35,.62,.34),"wool":Vector3(.17,.125,.185),"stars":.7},
	{"low":Vector3(.98,.62,.31),"mid":Vector3(.55,.47,.47),"top":Vector3(.20,.30,.48),"blaze":Vector3(1.75,1.02,.50),"wool":Vector3(.30,.27,.32),"disc":1.},
	{"low":Vector3(.56,.29,.41),"mid":Vector3(.21,.14,.31),"top":Vector3(.040,.044,.135),"blaze":Vector3(1.00,.46,.62),"wool":Vector3(.10,.075,.17),"stars":.9},
	{"low":Vector3(.76,.70,.62),"mid":Vector3(.45,.55,.66),"top":Vector3(.17,.32,.53),"blaze":Vector3(1.45,1.22,.95),"wool":Vector3(.36,.38,.43),"disc":.9}]
const BEYOND := {"low":Vector3(.07,.11,.21),"mid":Vector3(.03,.055,.145),"top":Vector3(.012,.017,.075),"blaze":Vector3(.10,.62,.66),"wool":Vector3(.075,.050,.135),"silk":.75,"silk_high":.30,"silk_hue":Vector3(.055,.74,.62),"stars":.4}
var sky: ShaderMaterial
var waters := []
var row := {}
var said := []

func setup(land):
	name = "Heavens"
	sky = land.atmosphere.sky.sky_material
	sky.set_shader_parameter("clouds",preload("res://assets/materials/clouds.webp"))
	land.add_child(self)
	look()

# A water that repeats the sky: its material includes clouds.gdshaderinc.
func water(paint: ShaderMaterial):
	paint.set_shader_parameter("clouds",preload("res://assets/materials/clouds.webp"))
	waters.append(paint)
	give(paint)

func _process(_dt):
	look()

func look():
	var now := []
	for one in SAID:
		now.append(sky.get_shader_parameter(one))
	if now==said:
		return
	said = now
	row = read(now)
	give(sky)
	for one in waters:
		give(one)

func give(paint: ShaderMaterial):
	for key in row:
		paint.set_shader_parameter({"low":"air_low","mid":"air_mid","top":"air_top"}.get(key,key),row[key])

static func blend(a: Dictionary,b: Dictionary,t: float) -> Dictionary:
	var out := {}
	for key in a:
		out[key] = lerp(a[key],b.get(key,PLAIN.get(key,a[key])),t)
	return out

static func read(now: Array) -> Dictionary:
	var hour: int = now[1] if now[1] else 0
	var out := PLAIN.duplicate()
	out.west = WEST.normalized()
	if now[4]:
		out.merge(BEYOND,true)
	elif hour==5:
		var low: Vector3 = now[5] if now[5]!=null else Vector3.ONE*.3
		var mid: Vector3 = now[6] if now[6]!=null else low*.6
		var top: Vector3 = now[7] if now[7]!=null else mid*.4
		var signs: Vector4 = now[10] if now[10]!=null else Vector4(0,0,0,.6)
		out.merge({"low":low,"mid":mid,"top":top,"stars":signs.x,"silk":signs.y,"disc":signs.z,"much":clampf(.25+signs.w,0.,1.),
			"blaze":low.lerp(Vector3.ONE*low.length()*.62,.35)*1.75,"wool":(mid*.55+top*.35)},true)
		if now[8]!=null:
			out.silk_hue = now[8]
		if now[9]!=null:
			out.west = now[9].normalized()
	elif hour>0:
		out.merge(HOURS[hour-1],true)
		out.west = EAST.normalized()
	else:
		out.merge(AGES[clampi(now[0] if now[0] else 0,0,3)],true)
		var day: float = now[2] if now[2] else 0.
		if day>0.:
			out = blend(out,blend(NOON,DUSK,now[3] if now[3] else 0.),day)
			out.west = WEST.normalized()
	return out
