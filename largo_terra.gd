extends "res://reame_terra.gd"

# Il Largo: the bottom of the open sea, beyond Secca, dry for a long time.
# Banks of sand combed by currents that are no longer there, a wood of dead
# coral, the ships that were passing when the water left, a trench where the
# last of it may still be. What was high under water is high now.
const LANDING := Vector2(-168,120)
const TOWN := Vector2(-92,66)
const WHALE := Vector2(104,56)
# The auction of the statues, see largo_vita.gd.
const MARKET := Vector2(84,-34)
const FLEET := [Vector2(16,96),Vector2(44,74),Vector2(34,122),Vector2(-8,72),Vector2(66,112),Vector2(6,130)]
const DEEP := -126.
# Half as wide as the floor of the trench.
const FLOOR := 7.

func _init():
	super(3,5701)
	fixed = {0:1.2,1:1.6,2:2.2,3:2.4}
	paths = [
		[LANDING,Vector2(-146,108),Vector2(-120,88),TOWN],
		[TOWN,Vector2(-62,62),Vector2(-36,58),Vector2(4,52),Vector2(48,48),Vector2(82,52)],
		[Vector2(82,52),Vector2(104,56),Vector2(126,60),Vector2(156,70),Vector2(168,104)],
		[TOWN,Vector2(-98,34),Vector2(-108,4),Vector2(-104,-30),Vector2(-118,-66),Vector2(-92,-98)],
		[Vector2(-108,4),Vector2(-60,-2),Vector2(-14,-8),Vector2(34,-16),MARKET+Vector2(-13,3)],
		[Vector2(4,52),Vector2(-4,20),Vector2(-14,-8),Vector2(-18,-48),Vector2(-20,-88)],
		[Vector2(-92,-98),Vector2(-54,-94),Vector2(-20,-88),Vector2(-14,-114),Vector2(18,-124),Vector2(70,-126),Vector2(124,-120),Vector2(170,-120)],
		[Vector2(4,52),Vector2(18,84),Vector2(24,110),Vector2(54,136)],
		[MARKET+Vector2(12,6),Vector2(128,-16),Vector2(134,18),Vector2(126,60)],
		[Vector2(128,-16),Vector2(172,-34)],
		[Vector2(-120,88),Vector2(-128,134),Vector2(-70,140),Vector2(-28,124),Vector2(18,84)],
		[Vector2(-118,-66),Vector2(-162,-58),Vector2(-176,-20)],
		[MARKET+Vector2(-13,3),MARKET+Vector2(12,6)],
	]
	level = [Vector3(LANDING.x,LANDING.y,8),Vector3(TOWN.x,TOWN.y,25),Vector3(WHALE.x,WHALE.y,15),Vector3(MARKET.x,MARKET.y,17)]
	for p in [Vector2(54,136),Vector2(168,104),Vector2(172,-34),Vector2(-92,-98),Vector2(-176,-20),Vector2(-70,140),Vector2(-54,-94),Vector2(-18,-48),Vector2(-60,-2),Vector2(134,18)]:
		level.append(Vector3(p.x,p.y,7))

# How much of the trench is there at a point.
static func trench(x: float,z: float) -> float:
	var d := absf(z-DEEP-7.*sin(x*.041))
	return (1.-smoothstep(FLOOR,31.,d))*smoothstep(-46.,18.,x)*(1.-smoothstep(170.,206.,x))

func raw(x: float,z: float) -> float:
	var h := 1.6+noise.get_noise_2d(x*1.1,z*1.1)*5.2+detail.get_noise_2d(x*.6,z*2.2)*.8
	# Banks combed by the currents, all in one direction.
	h += 1.1*pow(.5+.5*sin(x*.085+z*.16+2.4*noise.get_noise_2d(x*.7+400.,z*.7)),2.)
	h = maxf(h,-1.)+rim(x,z)
	return lerpf(h,-12.5+.6*detail.get_noise_2d(x*2.,z*2.),trench(x,z))

func along(_x: float,_z: float,h: float,_walked: float) -> float:
	return h

# Track, dead weed, and how deep one is.
func tint(x: float,z: float,walked: float) -> Color:
	return Color(walked,smoothstep(.02,.34,noise.get_noise_2d(x*1.5+700.,z*1.5)),trench(x,z))
