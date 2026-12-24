extends Control

# Draws the solo interface: life and Echo globes, quest tracker, key hints.
# The original labels and buttons keep their state and input; on desktop the
# action cluster stays in place but invisible, since the keys replace it.
const TITLE = preload("res://assets/fonts/cinzel-latin-700-normal.woff2")
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const GOLD := Color("e3bd7c")
const BONE := Color("eee3cf")
const ASH := Color("a89a86")
const TINTS := ["1fa6bd","6a4be0","c23a5c","2fa866","d6a233","49b894"]
const CLUSTER := [KEY_J,KEY_K,KEY_L,KEY_V,KEY_SPACE,KEY_C]
var g
var touch := false
var arranged := -1
var life := globe(Color(.62,.03,.035))
var veil := globe(Color("1fa6bd"))
var peak := 0.
var shown_life := 1.
var wound := 0.
var peril := ColorRect.new()

# Symbols missing from the Latin subsets come from the engine font.
static func complete_fonts():
	for id in ["alegreya","cinzel"]:
		var face: FontFile = load("res://assets/fonts/%s-latin-700-normal.woff2"%id)
		if face.fallbacks.is_empty():
			face.fallbacks = [ThemeDB.fallback_font]
	ThemeDB.get_default_theme().default_font = BOLD

static func globe(tint: Color) -> ColorRect:
	var orb := ColorRect.new()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://liquid.gdshader")
	mat.set_shader_parameter("tint",tint)
	orb.material = mat
	orb.show_behind_parent = true
	orb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return orb

func setup(game):
	g = game
	name = "HudSkin"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	g.hud.add_child(self)
	g.hud.move_child(self,1)
	peril.name = "Peril"
	peril.material = ShaderMaterial.new()
	peril.material.shader = preload("res://peril.gdshader")
	peril.mouse_filter = Control.MOUSE_FILTER_IGNORE
	peril.show_behind_parent = true
	peril.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(peril)
	add_child(life)
	add_child(veil)
	touch = DisplayServer.is_touchscreen_available()

func seat(control: Control,x: float,y: float,w: float,h: float,ax: float,ay: float):
	control.anchor_left = ax
	control.anchor_right = ax
	control.anchor_top = ay
	control.anchor_bottom = ay
	control.offset_left = x
	control.offset_right = x+w
	control.offset_top = y
	control.offset_bottom = y+h

static func plate(color: String,radius: int,border: String) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(color)
	box.border_color = Color(border)
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.set_content_margin_all(6)
	return box

func dress(b: Button,radius: int,size: int):
	b.add_theme_stylebox_override("normal",plate("0b0a0ccc",radius,"6e5637"))
	b.add_theme_stylebox_override("hover",plate("2a1d18e6",radius,"c79b5c"))
	b.add_theme_stylebox_override("pressed",plate("5a2318e6",radius,"f0c581"))
	b.add_theme_stylebox_override("disabled",plate("0b0a0c99",radius,"3d3226"))
	b.add_theme_font_size_override("font_size",size)

# 0 desktop, 1 touch, 2 co-op, which keeps the original arrangement.
func arrange():
	var mode := 2 if g.party else (1 if touch else 0)
	if arranged==mode:
		return
	arranged = mode
	visible = mode<2
	for label in [g.status,g.task,g.vitals]:
		label.self_modulate.a = 1. if mode==2 else 0.
	if mode==2:
		return
	for key in g.buttons:
		dress(g.buttons[key],30 if key in CLUSTER+[KEY_E,KEY_F,KEY_R] else 4,19)
	seat(life,-296 if mode==0 else -286,-120,112,112,.5,1.)
	seat(veil,184,-120,112,112,.5,1.)
	veil.visible = mode==0
	if mode==1:
		return
	for key in CLUSTER:
		g.buttons[key].modulate.a = 0.
		g.buttons[key].mouse_filter = Control.MOUSE_FILTER_IGNORE
	for key in [KEY_E,KEY_F,KEY_R]:
		dress(g.buttons[key],4,19)
	seat(g.buttons[KEY_P],14,14,92,34,0.,0.)
	seat(g.buttons[KEY_B],112,14,92,34,0.,0.)
	seat(g.buttons[KEY_Z],-150,150,68,28,1.,0.)
	seat(g.buttons[KEY_N],-78,150,68,28,1.,0.)
	for key in [KEY_P,KEY_B,KEY_Z,KEY_N]:
		g.buttons[key].custom_minimum_size.y = 0.
		dress(g.buttons[key],3,16)
	seat(g.buttons[KEY_R],310,-60,114,44,.5,1.)
	g.buttons[KEY_R].custom_minimum_size.y = 0.
	for key in [KEY_E,KEY_F]:
		g.buttons[key].custom_minimum_size.y = 0.

# A finger on the glass brings the full cluster back.
func fingers():
	if touch or g.party:
		return
	touch = true
	arranged = 1
	veil.hide()
	for key in g.buttons:
		var b: Button = g.buttons[key]
		b.modulate.a = 1.
		b.mouse_filter = Control.MOUSE_FILTER_STOP
		dress(b,30 if key in CLUSTER+[KEY_E,KEY_F,KEY_R] else 4,19)
	for spec in g.SEATS:
		seat(g.buttons[spec[0]],spec[2],spec[3],114,68 if spec[5] else 54,spec[4],spec[5])
	seat(life,-286,-120,112,112,.5,1.)

func refresh(dt: float):
	arrange()
	if arranged==2:
		return
	wound = maxf(0.,wound-dt*2.6)
	visible = not g.panel
	if not visible:
		return
	var fill: float = g.health*.01
	shown_life = move_toward(shown_life,fill,dt*1.6)
	life.material.set_shader_parameter("level",shown_life)
	life.material.set_shader_parameter("pulse",1. if g.health<=30 else 0.)
	peril.visible = g.health<=35 or wound>0.
	peril.material.set_shader_parameter("low",clampf((35.-g.health)/25.,0.,1.))
	peril.material.set_shader_parameter("wound",wound)
	peak = maxf(peak,g.echo) if g.echo>0. else 0.
	veil.material.set_shader_parameter("level",1.-g.echo/peak if peak>0. else (1. if g.echo_available() else 0.))
	veil.material.set_shader_parameter("tint",Color(TINTS[maxi(0,g.path.job)]))
	if arranged==0:
		context()
	queue_redraw()

# Offer the two context keys only where they do something.
func context():
	var use: Button = g.buttons[KEY_E]
	var other: Button = g.buttons[KEY_F]
	var a := use.visible and not use.text.ends_with("Agisci")
	var b := other.visible and not other.text.ends_with("Scelta")
	for pair in [[use,a],[other,b]]:
		pair[0].modulate.a = 1. if pair[1] else 0.
		pair[0].mouse_filter = Control.MOUSE_FILTER_STOP if pair[1] else Control.MOUSE_FILTER_IGNORE
	seat(use,-120 if b else -57,-150,114,42,.5,1.)
	seat(other,6 if a else -57,-150,114,42,.5,1.)

func letters(font: Font,at: Vector2,text: String,align: int,width: float,size_px: int,color: Color):
	draw_string_outline(font,at,text,align,width,size_px,6,Color(0,0,0,.75))
	draw_string(font,at,text,align,width,size_px,color)

func _draw():
	if not g or arranged==2:
		return
	var orb := life.position+Vector2(56,62)
	letters(BOLD,orb-Vector2(50,0),str(g.health),HORIZONTAL_ALIGNMENT_CENTER,100,25,BONE)
	if arranged==0:
		orb = veil.position+Vector2(56,62)
		letters(BOLD,orb-Vector2(50,0),"Eco" if g.echo_available() else ("%.1f"%g.echo if g.echo>0. else "—"),HORIZONTAL_ALIGNMENT_CENTER,100,22,BONE)
	tracker()
	boons()

func tracker():
	var q = g.quest
	var parts: PackedStringArray = g.task.text.split("   •   ")
	var way := ""
	if not q.ready_here and parts.size()>1:
		way = parts[0]
		parts.remove_at(0)
	var body := " • ".join(parts)
	var w := 262.
	var right := arranged==0
	var x := size.x-w-14. if right else 16.
	var y := 208. if right else 160.
	var side := HORIZONTAL_ALIGNMENT_RIGHT if right else HORIZONTAL_ALIGNMENT_LEFT
	var tall := BOLD.get_multiline_string_size(body,side,w-14.,18).y
	var shade := Color(.02,.02,.03,.62)
	var clear := Color(shade,0.)
	var box := Rect2(x-24,y-24,w+38,tall+(58. if way else 38.))
	draw_polygon([box.position,box.position+Vector2(box.size.x,0),box.end,box.position+Vector2(0,box.size.y)],
		[clear,shade,shade,clear] if right else [shade,clear,clear,shade])
	letters(TITLE,Vector2(x,y),q.chapter,side,w,16,GOLD)
	var edge := x+w+5. if right else x-7.
	draw_line(Vector2(edge,y-14),Vector2(edge,y+tall+(28. if way else 10.)),Color(GOLD,.7),2.)
	draw_multiline_string_outline(BOLD,Vector2(x,y+23),body,side,w,18,-1,5,Color(0,0,0,.7))
	draw_multiline_string(BOLD,Vector2(x,y+23),body,side,w,18,-1,BONE)
	if way:
		letters(BOLD,Vector2(x,y+tall+22),way,side,w,16,ASH)

# Temporary effects reported after the main line of the status text.
func boons():
	var tail: String = g.status.text.split("     •     ")[-1]
	var list := tail.split("   •   ")
	list.remove_at(0)
	if list.is_empty():
		return
	letters(BOLD,Vector2(size.x*.5-200,size.y-98),"   ".join(list),HORIZONTAL_ALIGNMENT_CENTER,400,18,Color("9fe8ff"))
