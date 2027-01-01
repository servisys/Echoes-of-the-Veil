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
# Side of the two globes beside the desktop bar.
const ORB := 84.
const CLUSTER := [KEY_J,KEY_K,KEY_L,KEY_V,KEY_SPACE,KEY_C]
var g
var touch := false
var drawn := []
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
	if control.offset_left==x and control.offset_top==y and control.offset_right==x+w and control.offset_bottom==y+h and control.anchor_left==ax and control.anchor_top==ay:
		return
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

# 0 desktop, 1 touch, 2 a group that is not reached: a reason and a way out.
func arrange():
	var mode := 2 if g.party and not g.duel.on else (1 if touch else 0)
	if arranged==mode:
		return
	arranged = mode
	visible = mode<2
	for label in [g.status,g.task,g.vitals]:
		label.self_modulate.a = 1. if mode==2 else 0.
	if mode==2:
		g.deck.hide()
		for key in g.buttons:
			var kept: bool = key in [KEY_E,KEY_B]
			g.buttons[key].modulate.a = 1. if kept else 0.
			g.buttons[key].mouse_filter = Control.MOUSE_FILTER_STOP if kept else Control.MOUSE_FILTER_IGNORE
		return
	for key in g.buttons:
		g.buttons[key].modulate.a = 1.
		g.buttons[key].mouse_filter = Control.MOUSE_FILTER_STOP
		dress(g.buttons[key],30 if key in CLUSTER+[KEY_E,KEY_F,KEY_R] else 4,19)
	veil.visible = mode==0
	g.deck.visible = mode==1
	if mode==1:
		g.note.enlarge()
		g.speaker.add_theme_font_size_override("font_size",28)
		return
	for key in g.deck.ARTS:
		g.buttons[key].modulate.a = 0.
		g.buttons[key].mouse_filter = Control.MOUSE_FILTER_IGNORE
	for key in CLUSTER:
		g.buttons[key].modulate.a = 0.
		g.buttons[key].mouse_filter = Control.MOUSE_FILTER_IGNORE
	for key in [KEY_E,KEY_F]:
		dress(g.buttons[key],4,19)
	for key in [KEY_R,KEY_H,KEY_U,KEY_X]:
		dress(g.buttons[key],4,16)
	seat(g.buttons[KEY_P],14,14,92,34,0.,0.)
	seat(g.buttons[KEY_B],112,14,92,34,0.,0.)
	seat(g.buttons[KEY_M],210,14,92,34,0.,0.)
	# On a second row: in one line they would cover the bar of the chosen enemy,
	# which on the narrowest screen starts 361 from the left.
	seat(g.buttons[KEY_O],14,54,186,34,0.,0.)
	seat(g.buttons[KEY_ESCAPE],206,54,96,34,0.,0.)
	seat(g.buttons[KEY_Z],-150,150,68,28,1.,0.)
	seat(g.buttons[KEY_N],-78,150,68,28,1.,0.)
	for key in [KEY_P,KEY_B,KEY_M,KEY_O,KEY_ESCAPE,KEY_Z,KEY_N]:
		g.buttons[key].custom_minimum_size.y = 0.
		dress(g.buttons[key],3,16)
	widen(g.battle_bar.wide)
	for key in [KEY_R,KEY_H,KEY_U,KEY_X]:
		g.buttons[key].custom_minimum_size.y = 0.
	for key in [KEY_E,KEY_F]:
		g.buttons[key].custom_minimum_size.y = 0.

# The ordered screen of fight_frames.gd: the two globes and the old bar give
# way, the keys of the pages lie in the corner below at the right.
var neat := false
func order():
	var now: bool = g.duel.on and g.duel.neat(g)
	if now==neat:
		return
	neat = now
	arranged = -1
	drawn = []
	arrange()
	# The whole word does not fit in the small key of the ordered screen.
	g.buttons[KEY_O].text = "C   Zaino" if neat else "C   Equipaggiamento"
	if neat and arranged==0:
		for key in [KEY_R,KEY_H,KEY_U,KEY_X]:
			g.buttons[key].modulate.a = 0.
			g.buttons[key].mouse_filter = Control.MOUSE_FILTER_IGNORE
		var i := 0
		for key in [KEY_O,KEY_B,KEY_P,KEY_M,KEY_ESCAPE]:
			dress(g.buttons[key],3,13)
			g.buttons[key].custom_minimum_size = Vector2.ZERO
			for look in ["normal","hover","pressed","disabled"]:
				var box: StyleBoxFlat = g.buttons[key].get_theme_stylebox(look).duplicate()
				box.set_content_margin_all(1)
				g.buttons[key].add_theme_stylebox_override(look,box)
			seat(g.buttons[key],-282.+i%3*92.,-66.+i/3*30.,88.,26.,1.,1.)
			i += 1

# The desktop bar grows with the arts of the path and of the evolution: the
# globes and the keys beside it step aside.
func widen(wide: int):
	if arranged!=0 or neat:
		return
	var half := wide*.5
	var tall: float = g.battle_bar.TALL
	seat(g.battle_bar,-half,-tall,wide,tall,.5,1.)
	seat(life,-half-ORB-6,-ORB-4,ORB,ORB,.5,1.)
	seat(veil,half+6,-ORB-4,ORB,ORB,.5,1.)
	seat(g.buttons[KEY_R],half+ORB+16,-44,92,36,.5,1.)
	seat(g.buttons[KEY_X],half+ORB+16,-86,106,36,.5,1.)
	seat(g.buttons[KEY_H],-half-ORB-126,-44,110,36,.5,1.)
	# With a long bar the weapon would leave a screen of common shape.
	seat(g.buttons[KEY_U],minf(half+ORB+116,g.get_viewport().get_visible_rect().size.x*.5-100),-44,92,36,.5,1.)
	drawn = []

# A finger on the glass brings the thumb controls.
func fingers():
	if touch or g.party and not g.duel.on:
		return
	touch = true
	arrange()
	thumbs(0.)
	g.battle_bar.refresh()
	g.quality.begin()

# Life above on the left, where neither thumb covers it.
func thumbs(dt: float):
	g.deck.follow(dt)
	var side: Vector2 = g.deck.margin
	seat(life,14+side.x,8,108,108,0.,0.)
	seat(g.battle_bar.loot_button,14+side.x,172 if not neat else 250,268,67,0.,0.)
	g.compass.offset_left = -150-side.y
	g.compass.offset_right = -10-side.y
	if g.pad.inset!=side.x:
		g.pad.inset = side.x
		if not g.pad.held:
			g.pad.release()

func refresh(dt: float):
	arrange()
	if arranged==2:
		return
	order()
	wound = maxf(0.,wound-dt*2.6)
	visible = not g.panel
	g.deck.visible = visible and arranged==1
	if not visible:
		return
	if arranged==1:
		thumbs(dt)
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
	life.visible = not (arranged==1 and g.deck.close()) and not neat
	veil.visible = arranged==0 and not neat
	g.compass.visible = life.visible or neat
	var now := [life.visible,arranged,neat,g.duel.fighting,g.battle_bar.current()!=null,size,g.health,g.path.xp(),ceili(g.echo*10.),g.echo_available(),g.battle_bar.notice_time>0,g.battle_bar.notice,g.quest.chapter,g.task.text,g.quest.ready_here,g.status.text,g.deck.margin,life.position]
	if now!=drawn:
		drawn = now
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
	if neat:
		# In a fight nothing stands under the map.
		for key in [KEY_Z,KEY_N]:
			g.buttons[key].modulate.a = 0. if g.duel.fighting else 1.
			g.buttons[key].mouse_filter = Control.MOUSE_FILTER_IGNORE if g.duel.fighting else Control.MOUSE_FILTER_STOP
	# Beside the bars of life and energy while they are shown, never over them.
	var y: float = -g.battle_bar.TALL-80.
	if neat:
		y = -152.
	var x: float = -120. if a and b else -57.
	if g.duel.on and not neat and g.duel.hud.vital():
		x = g.duel.hud.width()*.5+20.
	seat(use,x,y,114,42,.5,1.)
	seat(other,x+126. if a else x,y,114,42,.5,1.)

func letters(font: Font,at: Vector2,text: String,align: int,width: float,size_px: int,color: Color):
	draw_string_outline(font,at,text,align,width,size_px,6,Color(0,0,0,.75))
	draw_string(font,at,text,align,width,size_px,color)

func _draw():
	if not g or arranged==2:
		return
	if g.deck.visible and g.deck.close():
		# Life stands by the thumbs, and nothing else matters now.
		return
	if neat:
		# Portraits and slots say the rest. In a fight the story waits.
		if not g.duel.fighting and not g.battle_bar.current():
			tracker()
		return
	var orb := life.position+Vector2(56,62)
	if arranged==0:
		orb = life.position+Vector2(ORB*.5,ORB*.5+6.)
	letters(BOLD,orb-Vector2(50,0),str(g.health),HORIZONTAL_ALIGNMENT_CENTER,100,25 if arranged==1 else 20,BONE)
	if arranged==0:
		orb = veil.position+Vector2(ORB*.5,ORB*.5+6.)
		letters(BOLD,orb-Vector2(50,0),"Eco" if g.echo_available() else ("%.1f"%g.echo if g.echo>0. else "—"),HORIZONTAL_ALIGNMENT_CENTER,100,18,BONE)
	else:
		growth(orb)
	tracker()
	# In the slow fight duel_hud.gd lists them, each with its time.
	if not g.duel.on or not g.duel.hud.visible:
		boons()

# Level and experience around the life globe.
func growth(orb: Vector2):
	var bar = g.battle_bar
	var lv: int = g.path.level()
	var steps: Array = g.Path.THRESHOLDS
	var fill := 1.
	if lv<steps.size():
		fill = float(g.path.xp()-steps[lv-1])/(steps[lv]-steps[lv-1])
	var middle := orb-Vector2(2,8)
	draw_arc(middle,55,PI*.5,PI*2.5,64,Color("120d14"),6.,true)
	draw_arc(middle,55,PI*.5,PI*.5+TAU*fill,64,Color("a06be0"),3.4,true)
	var badge := middle+Vector2(38,40)
	draw_circle(badge,17,Color("1a1210"),true,-1,true)
	draw_arc(badge,17,0,TAU,28,GOLD,2.,true)
	letters(BOLD,badge+Vector2(-20,7),str(lv),HORIZONTAL_ALIGNMENT_CENTER,40,20,BONE)
	if bar.notice_time>0:
		letters(BOLD,Vector2(size.x*.5-260,size.y-(50 if g.pool.visible else 26)),bar.notice,HORIZONTAL_ALIGNMENT_CENTER,440,20,Color("ffe5a0"))

func tracker():
	var q = g.quest
	var words: String = g.task.text
	if arranged==1:
		words = g.deck.plain(words)
	var parts: PackedStringArray = words.split("   •   ")
	var way := ""
	if not q.ready_here and parts.size()>1:
		way = parts[0]
		parts.remove_at(0)
	var body := " • ".join(parts)
	# Clear of the life globe, whose ring ends at 126.
	var left: float = (164. if not neat else 282.)+g.deck.margin.x
	var w := 262. if arranged==0 else clampf(size.x*.5-(226. if not neat else 140.)-left,186.,340.)
	var right := arranged==0
	var x := size.x-w-14. if right else left
	var y := 208. if right else 34.
	var side := HORIZONTAL_ALIGNMENT_RIGHT if right else HORIZONTAL_ALIGNMENT_LEFT
	var tall := BOLD.get_multiline_string_size(body,side,w-14.,18).y
	var shade := Color(.02,.02,.03,.62)
	var clear := Color(shade,0.)
	var start := x-24. if right else x-7.
	var box := Rect2(start,y-24,x+w+14.-start,tall+(58. if way else 38.))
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
	letters(BOLD,Vector2(size.x*.5-200,size.y-g.battle_bar.TALL-(72 if g.pool.visible else 12) if arranged==0 else size.y-(76 if g.pool.visible else 52)),"   ".join(list),HORIZONTAL_ALIGNMENT_CENTER,400,18,Color("9fe8ff"))
