extends Control

# The name of a place, spoken once in large letters by whoever walks in.
const TITLE = preload("res://assets/fonts/cinzel-latin-700-normal.woff2")
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const LAST := 4.2
var words := ""
var under := ""
var left := 0.
# The sentence above, which may take two lines.
var note: Label
# When a fight begins the name gives way to it.
var duel

func _ready():
	name = "Herald"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(left>0.)

func proclaim(name_: String,line: String):
	words = name_
	under = line
	left = LAST
	show()
	set_process(true)

func _process(dt):
	left -= dt
	if duel and duel.fighting:
		left = minf(left,.5)
	if left<=0.:
		hide()
		set_process(false)
	# Behind a page the name would only be in the way.
	modulate.a = 0. if get_parent().get_node_or_null("CharacterSheet") or get_parent().get_node_or_null("Atlas") or get_parent().get_node_or_null("Tale") else smoothstep(0.,.9,left)*smoothstep(LAST,LAST-.7,left)
	queue_redraw()

func _draw():
	var y := size.y*.365
	if note and not (duel and duel.fighting) and note.visible and note.large:
		y = maxf(y,note.position.y+note.get_line_count()*note.get_line_height()+48.)
	var wide := TITLE.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,44).x
	var from := Vector2((size.x-wide)*.5,y)
	draw_string_outline(TITLE,from,words,HORIZONTAL_ALIGNMENT_LEFT,-1,44,12,Color(0,0,0,.55))
	draw_string(TITLE,from,words,HORIZONTAL_ALIGNMENT_LEFT,-1,44,Color("f3dcae"))
	# Two worn strokes that open with the name.
	var open_ := (60.+wide*.42)*smoothstep(LAST,LAST-1.3,left)
	var gold := Color("c79a52")
	for side in [-1.,1.]:
		var a := Vector2(size.x*.5+side*9.,y+16.)
		draw_polygon([a+Vector2(0,-1.4),a+Vector2(side*open_,0),a+Vector2(0,1.4)],[gold,Color(gold,0.),gold])
	var c := Vector2(size.x*.5,y+16.)
	draw_colored_polygon(PackedVector2Array([c+Vector2(0,-5),c+Vector2(5,0),c+Vector2(0,5),c+Vector2(-5,0)]),gold)
	draw_string_outline(BOLD,Vector2(0,y+42),under,HORIZONTAL_ALIGNMENT_CENTER,size.x,21,8,Color(0,0,0,.6))
	draw_string(BOLD,Vector2(0,y+42),under,HORIZONTAL_ALIGNMENT_CENTER,size.x,21,Color("d8c9ab"))
