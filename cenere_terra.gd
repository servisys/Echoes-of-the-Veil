extends RefCounted

# The ash lands on both sides of the grave road, between the abbey and the
# walls of Senzavolto. lande_terra.gd draws them on its own grid; here is what
# is particular to them: edges, gates, tracks, level ground, height.
const FAR := -147.
const NEAR := -54.
# North of this line one is no longer in the green lands.
const MIDDLE := -46.
const REACH := 326.
# Where a guided walk leaves the road: side and z.
const GATES := [Vector2(-1,-66),Vector2(1,-72),Vector2(-1,-116),Vector2(1,-116)]
const TRACKS := [
	[Vector2(-13,-66),Vector2(-30,-68),Vector2(-46,-77),Vector2(-66,-85),Vector2(-90,-87),Vector2(-108,-82)],
	[Vector2(-46,-77),Vector2(-58,-73)],
	[Vector2(-46,-77),Vector2(-47,-92),Vector2(-44,-105)],
	[Vector2(-13,-116),Vector2(-26,-115),Vector2(-37,-112)],
	[Vector2(-90,-87),Vector2(-98,-102),Vector2(-118,-112),Vector2(-138,-124)],
	[Vector2(-108,-82),Vector2(-138,-76),Vector2(-164,-82),Vector2(-188,-88),Vector2(-210,-96),Vector2(-226,-106)],
	[Vector2(-210,-96),Vector2(-236,-88),Vector2(-262,-86),Vector2(-280,-86)],
	[Vector2(-262,-86),Vector2(-284,-106),Vector2(-302,-122),Vector2(-309,-129)],
	[Vector2(13,-72),Vector2(30,-76),Vector2(46,-81),Vector2(70,-86),Vector2(96,-92),Vector2(124,-90),Vector2(146,-87)],
	[Vector2(13,-116),Vector2(28,-117),Vector2(38,-116)],
	[Vector2(46,-81),Vector2(47,-98),Vector2(45,-110)],
	[Vector2(96,-92),Vector2(103,-102),Vector2(106,-110)],
	[Vector2(146,-87),Vector2(151,-106),Vector2(149,-126)],
	[Vector2(146,-87),Vector2(172,-92),Vector2(196,-98),Vector2(224,-100),Vector2(246,-88),Vector2(258,-79)],
	[Vector2(224,-100),Vector2(254,-108),Vector2(288,-115)],
	[Vector2(258,-79),Vector2(284,-76),Vector2(309,-71)],
]
const PADS := [
	Vector3(-60,-70,7),Vector3(-44,-112,8),Vector3(-112,-92,10),Vector3(-146,-131,7),Vector3(-186,-73,8),
	Vector3(-234,-116,10),Vector3(-290,-85,10),Vector3(-314,-134,7),
	Vector3(56,-72,8),Vector3(44,-118,8),Vector3(106,-120,10),Vector3(158,-77,8),Vector3(148,-132,7),
	Vector3(212,-103,11),Vector3(266,-71,9),Vector3(298,-119,10),Vector3(316,-68,7),
]

static func within(p: Vector3) -> bool:
	return absf(p.x)>13. and absf(p.x)<334. and p.z<NEAR+1. and p.z>FAR-1.

# "n" and "small" are the two noises of the open lands at this point.
static func height(x: float,z: float,n: float,small: float) -> float:
	var out := absf(x)
	var h: float
	if x<0.:
		# Dunes of ash, steep where the wind does not reach.
		var wave := .5+.5*sin(z*.13+x*.045+n*7.)
		h = 2.4+8.*n+2.6*wave*wave*smoothstep(26.,70.,out)
	else:
		# Plates of baked earth, one above the other.
		h = 2.6+6.*n+.4*small
		var t := h/1.5
		h = lerpf(h,1.5*(floorf(t)+smoothstep(.62,1.,t-floorf(t))),.8)
	if h<-.1:
		h = maxf(-.5,-.1+.3*(h+.1))
	h *= smoothstep(14.,42.,out)*smoothstep(-156.,-142.,z)
	# Hills close it to the south and to the north, rock at the far ends.
	h += (maxf(0.,z-NEAR+2.)*1.15+maxf(0.,FAR+4.-z)*(.62+.75*(.5+.5*sin(x*.052+3.*n))*(.7+.6*(.5+.5*small))))*smoothstep(18.,30.,out)
	return h+maxf(0.,out-REACH+3.)*.9
