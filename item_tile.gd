extends Button

# One square of the bag or of the hero: a picture on a rarity glow.
const Field = preload("res://loot.gd")
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
static var glow: GradientTexture2D
var id := -1
var slot := -1
var side := 72.
var tint := Color("5a4c3c")
# Quality from 0 to 4, none for what has no quality.
var grade := -1
var count := ""
var up := false
var lit := false
var faint := false

func _init():
	for state in ["normal","hover","pressed","disabled","focus"]:
		add_theme_stylebox_override(state,StyleBoxEmpty.new())
	if not glow:
		var fade := Gradient.new()
		fade.set_color(0,Color(1,1,1,.62))
		fade.set_color(1,Color(1,1,1,.05))
		glow = GradientTexture2D.new()
		glow.gradient = fade
		glow.fill = GradientTexture2D.FILL_RADIAL
		glow.fill_from = Vector2(.5,.55)
		glow.fill_to = Vector2(1.05,1.05)

func _ready():
	clip_contents = true
	if id>=0:
		var picture = preload("res://pack_icon.gd").new(id)
		picture.bare = true
		picture.scale = Vector2.ONE*side/(52. if id<100 else 50.)
		picture.position = Vector2.ONE*side*.5-Vector2(24,24)*picture.scale
		picture.show_behind_parent = false
		add_child(picture)
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	var over := Control.new()
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(over)
	over.draw.connect(marks.bind(over))
	draw.connect(over.queue_redraw)

func _draw():
	modulate.a = .32 if faint else 1.
	var box := Rect2(0,0,side,side)
	draw_rect(box,Color("0d0b0f"))
	if id>=0:
		draw_texture_rect(glow,box,false,Color(tint,1.))
	else:
		draw_rect(box.grow(-3),Color("17141a"))
	draw_rect(box.grow(-1),Color("050406"),false,2.)
	var edge := tint if id>=0 else Color("3b322a")
	draw_rect(box.grow(-2.5),edge.lightened(.25) if is_hovered() else edge,false,2.+maxi(0,grade-1)*.6)
	# Epic and legendary frames have iron corners, the legendary one also a second line.
	if grade>=3:
		var r := side*.15
		for corner in 4:
			var way := Vector2(1 if corner%2==0 else -1,1 if corner<2 else -1)
			var at := Vector2(side*(corner%2),side*(corner/2))+way*2.
			draw_colored_polygon([at,at+Vector2(way.x*r,0),at+Vector2(0,way.y*r)],edge.lightened(.2))
	if grade==4:
		draw_rect(box.grow(-side*.085),Color(edge,.75),false,1.4)
	if id<0 and slot>=0:
		hollow()

# Faded outline of what belongs in an empty slot.
func hollow():
	var c := Color("6d5f4c",.75)
	draw_set_transform(Vector2(side,side)*.5,0.,Vector2.ONE*side/60.)
	match slot:
		1:
			draw_arc(Vector2.ZERO,13,0,TAU,28,c,2.4,true)
			draw_polyline([Vector2(0,-8),Vector2(6,0),Vector2(0,8),Vector2(-6,0),Vector2(0,-8)],c,2.,true)
		2: draw_polyline([Vector2(-6,-13),Vector2(6,-13),Vector2(15,14),Vector2(-15,14),Vector2(-6,-13)],c,2.4,true)
		3: draw_polyline([Vector2(-9,-14),Vector2(3,-14),Vector2(2,3),Vector2(13,8),Vector2(13,13),Vector2(-8,13),Vector2(-9,-14)],c,2.4,true)
		4:
			draw_arc(Vector2(0,-10),13,.2,PI-.2,20,c,2.2,true)
			draw_polyline([Vector2(0,2),Vector2(6,9),Vector2(0,16),Vector2(-6,9),Vector2(0,2)],c,2.2,true)
		5,12:
			draw_arc(Vector2(0,4),10,0,TAU,28,c,3.,true)
			draw_polyline([Vector2(0,-15),Vector2(5,-10),Vector2(0,-5),Vector2(-5,-10),Vector2(0,-15)],c,2.2,true)
		6:
			draw_arc(Vector2(0,0),13,PI,TAU,20,c,2.4,true)
			draw_polyline([Vector2(-13,0),Vector2(-11,14),Vector2(-3,14),Vector2(-3,2),Vector2(3,2),Vector2(3,14),Vector2(11,14),Vector2(13,0)],c,2.4,true)
		8:
			# A glove: four fingers, a thumb and a cuff.
			draw_polyline([Vector2(-9,15),Vector2(-9,3),Vector2(-15,-4),Vector2(-12,-7),Vector2(-7,-3),Vector2(-7,-13),Vector2(-3,-13),Vector2(-3,-4),Vector2(-3,-16),Vector2(1,-16),Vector2(1,-4),Vector2(1,-15),Vector2(5,-15),Vector2(5,-4),Vector2(5,-12),Vector2(9,-12),Vector2(9,15),Vector2(-9,15)],c,2.2,true)
			draw_line(Vector2(-9,8),Vector2(9,8),c,2.,true)
		9: draw_polyline([Vector2(-10,-15),Vector2(10,-15),Vector2(12,15),Vector2(4,15),Vector2(0,-4),Vector2(-4,15),Vector2(-12,15),Vector2(-10,-15)],c,2.4,true)
		10,11:
			draw_arc(Vector2(0,-8),6,0,TAU,24,c,2.2,true)
			draw_polyline([Vector2(0,-1),Vector2(5,8),Vector2(0,15),Vector2(-5,8),Vector2(0,-1)],c,2.2,true)
		7: draw_polyline([Vector2(-15,-11),Vector2(-6,-14),Vector2(0,-9),Vector2(6,-14),Vector2(15,-11),Vector2(11,-1),Vector2(10,14),Vector2(-10,14),Vector2(-11,-1),Vector2(-15,-11)],c,2.4,true)
	draw_set_transform(Vector2.ZERO)

func marks(on: Control):
	if lit or has_focus():
		on.draw_rect(Rect2(1.5,1.5,side-3,side-3),Color("ffd98a") if lit else Color("c9a869"),false,3. if lit else 1.5)
	if up:
		var at := Vector2(side-15,15)
		on.draw_circle(at,10,Color("0c130c"),true,-1,true)
		on.draw_colored_polygon([at+Vector2(0,-6.5),at+Vector2(6.5,4.5),at+Vector2(-6.5,4.5)],Color("7fe08a"))
	if grade>=0:
		Field.stones(on,Vector2(side*.5,side-6.),grade,side*.042)
	if count:
		on.draw_string_outline(BOLD,Vector2(0,side-14),count,HORIZONTAL_ALIGNMENT_RIGHT,side-8,17,6,Color("0a080a"))
		on.draw_string(BOLD,Vector2(0,side-14),count,HORIZONTAL_ALIGNMENT_RIGHT,side-8,17,Color("fff0cf"))
