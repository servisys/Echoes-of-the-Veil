extends RefCounted

# The salt lands on both sides of the Passo del Sale: dead salt works to the
# west, badlands of clay to the east. They lie behind the cliffs of the pass and
# are reached through its four breaches, once the wind has dropped.
const NEAR := 129.
const FAR := 187.
const REACH := 326.
# South of this line one is no longer in the green lands.
const MIDDLE := 121.
# Half breadth of a breach, and how far the cliffs reach from the road.
const BREACH := 3.
const CLIFF := 27.
const GATES := [Vector2(-1,138),Vector2(1,138),Vector2(-1,162),Vector2(1,162)]
const TRACKS := [
	[Vector2(-13,138),Vector2(-29,138),Vector2(-46,141),Vector2(-64,150),Vector2(-88,157),Vector2(-112,158),Vector2(-138,162),Vector2(-164,160),Vector2(-186,156)],
	[Vector2(-13,162),Vector2(-29,162),Vector2(-50,159),Vector2(-64,150)],
	[Vector2(-64,150),Vector2(-71,162)],
	[Vector2(-112,158),Vector2(-113,150)],
	[Vector2(-112,158),Vector2(-117,168)],
	[Vector2(-138,162),Vector2(-148,173)],
	[Vector2(-164,160),Vector2(-190,166),Vector2(-222,167)],
	[Vector2(-222,167),Vector2(-246,158),Vector2(-279,153)],
	[Vector2(-279,153),Vector2(-296,164),Vector2(-310,175)],
	[Vector2(13,138),Vector2(29,138),Vector2(50,142),Vector2(72,150),Vector2(96,155),Vector2(122,154),Vector2(148,156),Vector2(174,154),Vector2(200,150)],
	[Vector2(13,162),Vector2(29,162),Vector2(40,163)],
	[Vector2(40,163),Vector2(48,152),Vector2(50,142)],
	[Vector2(96,155),Vector2(101,165)],
	[Vector2(122,154),Vector2(131,148)],
	[Vector2(148,156),Vector2(152,172)],
	[Vector2(174,154),Vector2(189,165)],
	[Vector2(200,150),Vector2(228,156),Vector2(254,153),Vector2(282,149)],
	[Vector2(228,156),Vector2(240,168)],
	[Vector2(254,153),Vector2(284,164),Vector2(310,175)],
]
const PADS := [
	Vector3(-44,150,7),Vector3(-76,171,10),Vector3(-113,143,7),Vector3(-119,176,8),Vector3(-152,180,7),
	Vector3(-196,150,9),Vector3(-232,170,10),Vector3(-289,149,10),Vector3(-315,180,7),
	Vector3(62,137,7),Vector3(46,170,7),Vector3(106,173,10),Vector3(136,143,7),Vector3(153,180,7),
	Vector3(196,171,7),Vector3(247,176,9),Vector3(292,147,10),Vector3(316,180,7),
]

static func within(p: Vector3) -> bool:
	return absf(p.x)>13. and absf(p.x)<334. and p.z>NEAR-3. and p.z<FAR+1.

# Between the cliffs one passes only through a breach.
static func breach(z: float) -> bool:
	return absf(z-138.)<=BREACH or absf(z-162.)<=BREACH

static func height(x: float,z: float,n: float,small: float) -> float:
	var out := absf(x)
	var h: float
	if x<0.:
		# Pans as level as water, parted by low banks of earth.
		h = .5+2.*n
		var a := absf(fposmod(x*.96+z*.28,17.)-8.5)
		var b := absf(fposmod(z*.96-x*.28,13.)-6.5)
		h = lerpf(h,.6*roundf(h/.6),.85)+.75*smoothstep(1.7,.5,minf(a,b))*smoothstep(-.25,.05,small+.3)
	else:
		# Rain cut these hills into ribs, long before it stopped raining.
		var rib := .5+.5*sin(x*.115+n*7.+z*.06)
		var fine := .5+.5*sin(x*.41+z*.23+n*11.)
		h = .8+2.*maxf(0.,n)+(7.*rib*rib+1.1*fine*rib)*smoothstep(-.3,.25,n+.3*small)
	h = maxf(h,-.2)*smoothstep(24.,44.,out)*smoothstep(198.,184.,z)
	h += (maxf(0.,NEAR+2.-z)*1.15+maxf(0.,z-FAR+3.)*(.7+.5*sin(x*.047+4.*n)+.5*small))*smoothstep(26.,36.,out)
	return h+maxf(0.,out-REACH+3.)*.9
