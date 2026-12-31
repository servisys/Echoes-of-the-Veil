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
const PINETA := Vector2(-79,13)
const SAWS := Vector2(-44,-17)
const CAMPI := Vector2(144,-17)
const OVEN := Vector2(72,-21)
const COLLI := Vector2(274,98)
const PARLOUR := Vector2(309,61)
# Place, radius, height (INF: the one it has).
const PADS := [
	[SELVA,12.,INF],[KILN,12.5,INF],[PIANA,12.,INF],
	[DELTA,12.,.75],[WEIR,11.5,.7],[COLLI,12.,2.3],[PARLOUR,11.,1.9],
	[PINETA,12.,1.5],[SAWS,11.,INF],[CAMPI,12.5,INF],[OVEN,11.,.4],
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
	[Vector2(-79,-1.6),Vector2(-79,5),Vector2(-79,13)],
	[Vector2(-79,9),Vector2(-88,10),Vector2(-96.6,14)],
	[Vector2(-79,9),Vector2(-70,8),Vector2(-60,4)],
	[Vector2(-60.4,-8),Vector2(-54,-11.6),Vector2(-44,-14)],
	[Vector2(138,8),Vector2(140,-2),Vector2(141.6,-9),Vector2(141,-14)],
	[Vector2(141,-14),Vector2(134,-19),Vector2(124,-15),Vector2(114,-10)],
	[Vector2(85,-6),Vector2(80,-11),Vector2(72,-17)],
]
# Nothing of the older scenery grows here.
const CLEAR := [
	[SELVA,14.5],[Vector2(-207,-30),6.5],[KILN,14.5],[PIANA,14.5],[Vector2(-168,-20),5.],
	[DELTA,14.5],[WEIR,13.],[COLLI,14.5],[PARLOUR,13.],
	[Vector2(24.5,19.6),4.6],[Vector2(33,20.4),4.6],[Vector2(41.5,20),4.6],[Vector2(23.6,7.6),4.6],[Vector2(39.6,6.2),4.6],[Vector2(30,12),5.],[Vector2(38,13),6.],[Vector2(46,14),4.],[Vector2(28.8,22),3.],[Vector2(37.3,21),3.],[Vector2(-28,50),12.5],[Vector2(22.6,-22.6),4.5],
	[PINETA,14.5],[SAWS,13.],[CAMPI,15.],[OVEN,13.],[Vector2(114,-31),4.],[Vector2(-104,14),4.],
]

# Goccialenta lies across the straight way west, with the river behind it:
# whoever only passes keeps to the old track north of the houses.
static func pass_by(here: Vector2,goal: Vector2) -> Vector2:
	var north := PINETA+Vector2(0,-14.5)
	if here.distance_to(PINETA)<12.5 or goal.distance_to(PINETA)<13. or here.distance_to(north)<3.:
		return goal
	var close := Geometry2D.get_closest_point_to_segment(PINETA,here,goal)
	return north if close.distance_to(PINETA)<12.5 else goal

static func clear(p: Vector2) -> bool:
	for one in CLEAR:
		if p.distance_squared_to(one[0])<one[1]*one[1]:
			return true
	for line in TRACKS:
		for k in line.size()-1:
			if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,line[k],line[k+1]))<4.:
				return true
	return false
