extends RefCounted

# The ground of living Valbruma: where its places are, what was made level for
# them and the paths that join them. Kept apart from the scenery because
# lande_terra.gd needs it before anything is drawn.
#
# These pads and paths come after everything that existed already: woods, vines
# and rocks are drawn with the same dice as before, and whatever would stand
# inside one of these places is left out (clear).

# East quarter of the village.
const INN := Vector2(25,100)
const SMITHY := Vector2(23.5,87.5)
const MARKET := Vector2(18.4,94.2)
const STORE := Vector2(25.4,109)
const POST := Vector2(16.6,82.6)
# West quarter.
const HOME_A := Vector2(-22.5,99)
const HOME_B := Vector2(-22.5,109)
const LIME := Vector2(-16.6,103.6)
# The wood of the newborn, one tree for each child of the village.
const EDGE := Vector2(-30,84.4)
const OAK := Vector2(-40,101)
const NAMED := [Vector2(-49,110),Vector2(-78,105),Vector2(-73,87)]
const RUIN := Vector2(-94,104)
const HILL := Vector2(-64.5,109.5)
const HOLLOW := Vector2(-85,111.5)
const HATCH := Vector2(-107,99)
const LOGS := Vector2(-35,92.5)
# The red glade, for those who go looking for it.
const RED := Vector2(-127,106)
# The custom house of the toll men and the height it is watched from.
const CAMP := Vector2(133,97)
const GATE := Vector2(119.6,97)
const BREACH := Vector2(142.6,106.4)
const TENT := Vector2(139.5,95)
const SPY := Vector2(97,104.5)
const STORES := [Vector2(127.5,105.2),Vector2(136.5,87.4),Vector2(144,99.6)]
const DITCH := Vector2(147.5,111)
# The hut where somebody hides.
const HUT := Vector2(31.5,112)

# Place, radius and level. INF keeps the height the ground has there.
const PADS := [
	[Vector2(21,93),8.,.05],[Vector2(24,103),8.5,.05],[HUT,4.,INF],
	[Vector2(-20.5,104),8.5,.05],[LOGS,4.,.1],
	[OAK,8.,.3],[RUIN,8.5,.35],[RED,8.,.25],[HATCH,3.5,.3],
	[HILL,3.6,5.2],
	[CAMP,14.5,1.9],[SPY,4.,6.4],
]
const TRACKS := [
	[Vector2(13,79.5),Vector2(16.5,84),Vector2(17.6,91),Vector2(18.4,99),Vector2(20,106.5),Vector2(27,110.5)],
	[Vector2(13,90.5),Vector2(17.6,91)],[Vector2(13,101.5),Vector2(18.4,99)],
	[Vector2(-13,90.5),Vector2(-16,97),Vector2(-16.6,103.6),Vector2(-13,101.5)],
	[Vector2(-32,83),Vector2(-34,92),Vector2(-40,96),Vector2(-52,103),Vector2(-64,104),Vector2(-78,102),Vector2(-94,101)],
	[Vector2(-52,103),Vector2(-49,108)],[Vector2(-64,104),Vector2(-72,94),Vector2(-73,88)],
	[Vector2(-94,101),Vector2(-107,99)],
	[Vector2(100,90),Vector2(110,95),Vector2(120,97),Vector2(131,97)],[Vector2(100,90),Vector2(98,101)],
]
# Nothing of the older scenery grows here.
const CLEAR := [
	[Vector2(21,94),11.5],[Vector2(25,104),10.],[Vector2(-21,104),10.5],[Vector2(31.5,111.5),4.5],
	[OAK,9.],[RUIN,9.5],[RED,9.],[HILL,4.],[SPY,3.],[CAMP,17.],[HOLLOW,2.5],[HATCH,3.5],[LOGS,4.5],
	[Vector2(-49,110),3.],[Vector2(-78,105),3.],[Vector2(-73,87),3.],[DITCH,3.],[Vector2(116,96.5),4.],
]

# The region, for what lives by its clock.
static func within(p: Vector3) -> bool:
	return p.z>62. and p.z<118.5 and absf(p.x)<170.

static func clear(p: Vector2) -> bool:
	for one in CLEAR:
		if p.distance_squared_to(one[0])<one[1]*one[1]:
			return true
	if absf(p.x)>150. or p.y<80. or p.x>40. and p.x<95.:
		return false
	for line in TRACKS:
		for k in line.size()-1:
			if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,line[k],line[k+1]))<4.:
				return true
	return false
