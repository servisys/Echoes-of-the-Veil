extends RefCounted

# Ground of the living lands of the home valley beyond the first woods and
# fields: Ceppovivo in the Selva Alta, Nonaspiga in the plain, Tornacqua in the
# delta, Buonriposo in the hills of the cypresses. Added after
# everything else like that of living Valbruma, so that no older tree, stone
# or track moves.
const SELVA := Vector2(-184,-27)
const KILN := Vector2(-282,-27)
const PIANA := Vector2(219,-23.5)
const DELTA := Vector2(-277,98)
const WEIR := Vector2(-222,98)
const COLLI := Vector2(274,98)
const PARLOUR := Vector2(309,61)
# Place, radius, height (INF: the one it has).
const PADS := [
	[SELVA,12.,INF],[KILN,12.5,INF],[PIANA,12.,INF],
	[DELTA,12.,.75],[WEIR,11.5,.7],[COLLI,12.,2.3],[PARLOUR,11.,1.9],
]
const TRACKS := [
	[Vector2(-194,-1),Vector2(-191,-11),Vector2(-185,-20),Vector2(-184,-27)],
	[Vector2(-185,-20),Vector2(-177,-22.6),Vector2(-170,-20)],
	[Vector2(-184,-27),Vector2(-194,-32),Vector2(-203,-31)],
	[Vector2(-296,-11),Vector2(-290,-17),Vector2(-284,-24)],
	[Vector2(222,2),Vector2(221,-8),Vector2(219,-15),Vector2(219,-24)],
	[Vector2(219,-24),Vector2(232,-20.4),Vector2(244,-14),Vector2(252,-15)],
	[Vector2(-246,98),Vector2(-256,97),Vector2(-266,97),Vector2(-277,98)],
	[Vector2(-277,98),Vector2(-289,95),Vector2(-304,89)],
	[Vector2(-276.6,98),Vector2(-275.6,87),Vector2(-275,82)],
	[Vector2(-242,92),Vector2(-235,95),Vector2(-222,98)],
	[Vector2(244,90),Vector2(252,94),Vector2(262,97),Vector2(274,98)],
	[Vector2(274,98),Vector2(283,90),Vector2(293,79)],
	[Vector2(290,76),Vector2(299,76),Vector2(306,69),Vector2(309,62)],
]
# Nothing of the older scenery grows here.
const CLEAR := [
	[SELVA,14.5],[Vector2(-207,-30),6.5],[KILN,14.5],[PIANA,14.5],[Vector2(-168,-20),5.],
	[DELTA,14.5],[WEIR,13.],[COLLI,14.5],[PARLOUR,13.],
]

static func clear(p: Vector2) -> bool:
	for one in CLEAR:
		if p.distance_squared_to(one[0])<one[1]*one[1]:
			return true
	if absf(p.x)<150.:
		return false
	for line in TRACKS:
		for k in line.size()-1:
			if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,line[k],line[k+1]))<4.:
				return true
	return false
