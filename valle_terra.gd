extends RefCounted

# Ground of the two living lands of the home valley beyond the first woods and
# fields: Ceppovivo in the Selva Alta, Nonaspiga in the plain. Added after
# everything else like that of living Valbruma, so that no older tree, stone
# or track moves.
const SELVA := Vector2(-184,-27)
const KILN := Vector2(-282,-27)
const PIANA := Vector2(219,-23.5)
# Place, radius, height (INF: the one it has).
const PADS := [
	[SELVA,12.,INF],[KILN,12.5,INF],[PIANA,12.,INF],
]
const TRACKS := [
	[Vector2(-194,-1),Vector2(-191,-11),Vector2(-185,-20),Vector2(-184,-27)],
	[Vector2(-185,-20),Vector2(-177,-22.6),Vector2(-170,-20)],
	[Vector2(-184,-27),Vector2(-194,-32),Vector2(-203,-31)],
	[Vector2(-296,-11),Vector2(-290,-17),Vector2(-284,-24)],
	[Vector2(222,2),Vector2(221,-8),Vector2(219,-15),Vector2(219,-24)],
	[Vector2(219,-24),Vector2(232,-20.4),Vector2(244,-14),Vector2(252,-15)],
]
# Nothing of the older scenery grows here.
const CLEAR := [
	[SELVA,14.5],[Vector2(-207,-30),6.5],[KILN,14.5],[PIANA,14.5],[Vector2(-168,-20),5.],
]

static func clear(p: Vector2) -> bool:
	for one in CLEAR:
		if p.distance_squared_to(one[0])<one[1]*one[1]:
			return true
	if absf(p.x)<150. or p.y>4.:
		return false
	for line in TRACKS:
		for k in line.size()-1:
			if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,line[k],line[k+1]))<4.:
				return true
	return false
