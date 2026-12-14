extends RefCounted

const KEY := -23
const HEALTH := 320
var wings := []
var pattern := 0
var beat := 0
var enraged := false
var half_width := .95

func dress(actor):
	actor.scale *= 1.36
	var craft := preload("res://wanderer.gd").new()
	for side in [-1,1]:
		var elbow := Node3D.new()
		actor.get_node("Armour").add_child(elbow)
		elbow.position = Vector3(.28*side,1.58,.22)
		wings.append(elbow)
		craft.surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 12:
			var t := i/11.
			var x: float = side*(.15+1.05*t)
			var y := .12+.62*sin(t*1.77)
			var tip: float = side*(.46+1.67*t)
			craft.loft([[y-1.11+.95*t,.006,.007,tip,.2+.35*t],
				[y-.78+.8*t,.105,.055,lerpf(tip,x,.23),.24+.13*t,"97e4ed"],
				[y-.51+.57*t,.14,.071,lerpf(tip,x,.48),.19+.13*t,"494379"],
				[y-.13+.31*t,.12,.08,x,.11+.09*t,"222340"],
				[y+.11+.32*t,.061,.064,x,.055+.09*t,"a98250"],
				[y+.19+.38*t,.002,.003,x+.12*side,.02,"ffe3a2"]],6)
		craft.finish(elbow,"Plumes",Vector3.ZERO)
	craft.surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 7:
		var x := (i-3)*.104
		craft.loft([[1.81,.063,.071,x,-.16],[2.04,.068,.075,x,-.16,"ac7841"],
			[2.15+.23*absf(x),.049,.055,x*1.28,-.15,"ffe9af"],
			[2.28+.86*absf(x),.001,.002,x*1.56,-.11,"8debf4"]],7)
	craft.finish(actor.get_node("Armour"),"Crown",Vector3.ZERO)

func pose(clock: float,charge: float):
	for i in 2:
		var side := -1 if i==0 else 1
		var flutter := sin(clock*(4.8 if enraged else 2.5))
		wings[i].rotation.z = side*(-.21+.18*flutter+.47*charge)
		wings[i].rotation.y = side*(-.24+.18*cos(clock*2.5)-.28*charge)

func prepare(foe):
	pattern = [3,2,4,0][beat%4] if enraged else [3,2][beat%2]
	beat += 1
	foe.radius = 3.4 if pattern==0 else 7.
	foe.inner = 2.6 if pattern==2 else 0.
	foe.duration = 1.05 if enraged else 1.42
	foe.paint.set_shader_parameter("lane",half_width/foe.radius)

func hits(offset: Vector3):
	var axes := Vector2(offset.x,offset.z)
	if pattern==4:
		axes = axes.rotated(PI*.25)
	return minf(absf(axes.x),absf(axes.y))<=half_width

func cue():
	match pattern:
		3: return "Croce • Esci dalle strisce"
		4: return "X • Esci dalle strisce"
		2: return "Anello • Esci dalla fascia"
	return "Onda • Allontanati"

static func pin(hero):
	var armour = hero.get_node("Armour")
	if armour.has_node("Vesper"):
		return
	var craft := preload("res://wanderer.gd").new()
	craft.surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 3:
		var x := -.46-.085*i
		craft.loft([[1.56,.045,.045,x,.16],[1.68,.083,.073,x,.21,"b57e34"],
			[1.82,.073,.06,x-.04,.24,"30204b"],
			[1.98-.045*i,.062,.047,x-.11,.28,"705fbe"],
			[2.12-.07*i,.001,.003,x-.18,.35,"93ffff"]],7)
	craft.finish(armour,"Vesper",Vector3.ZERO)
