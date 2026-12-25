extends Control

# Blood that reaches the glass: thrown outward along the edges, it dries off.
const SHEET = preload("res://assets/materials/lens.webp")
const LIFE := 2.6
const MOST := 10
var drops := []

func _ready():
	name = "Lens"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(false)
	hide()

func spatter(amount: int):
	for i in amount:
		# Around the fight, never on its middle.
		var a := randf()*TAU
		var way := Vector2(cos(a),sin(a)*.8)
		drops.append({"at":Vector2(.5,.48)+way*randf_range(.40,.56),"size":randf_range(.09,.24),"kind":randi()%6,"age":-randf()*.08,"turn":a+randf_range(-.3,.3),"slide":randf_range(.0,.02)})
	while drops.size()>MOST:
		drops.pop_front()
	show()
	set_process(true)

func clear():
	drops.clear()
	set_process(false)
	hide()

func _process(dt):
	dt /= maxf(.01,Engine.time_scale)
	for i in range(drops.size()-1,-1,-1):
		drops[i].age += dt
		if drops[i].age>LIFE:
			drops.remove_at(i)
	if drops.is_empty():
		clear()
	queue_redraw()

func _draw():
	for d in drops:
		if d.age<0.:
			continue
		var side: float = d.size*size.y*(.6+.4*minf(1.,d.age*18.))
		var fade: float = 1.-smoothstep(LIFE*.45,LIFE,d.age)
		draw_set_transform(Vector2(d.at.x*size.x,d.at.y*size.y+d.slide*size.y*d.age),d.turn)
		draw_texture_rect_region(SHEET,Rect2(-side,-side,side*2.,side*2.),Rect2(d.kind*192,0,192,192),Color(1,1,1,.9*fade))
