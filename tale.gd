extends Control

# The words of a story page. They scroll under a finger when they are longer
# than the page, and a fading edge with an arrow says that there is more.
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const TITLE = preload("res://assets/fonts/cinzel-latin-700-normal.woff2")
const EDGE := 54.
const PAGE := "120f10"
const BAR := 16.
const GAP := 8
const PAD := 18.
const FLAGS := TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
var scroll := ScrollContainer.new()
var text := Label.new()
var more := Control.new()
var below := false

# Sizes for a mouse and for a phone held at arm's length.
static func scale_of(g) -> Dictionary:
	if g.skin.arranged!=1:
		return {"width":780.,"tall":560.,"title":25,"story":23,"answer":21,"row":54.}
	var room: Vector2 = g.hud_size()
	var side: float = maxf(g.deck.margin.x,g.deck.margin.y)
	return {"width":minf(1060.,room.x-2.*side-24.),"tall":room.y-24.,"title":30,"story":31,"answer":27,"row":66.}

static func height(value: String,face: Font,width: float,pixels: int) -> float:
	var block := face.get_multiline_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,width,pixels,-1,FLAGS).y
	# Labels add three units between lines.
	return block+3.*block/face.get_height(pixels)

# A page of story with its answers. Rows hold a caption and what it does.
static func open(g,title: String,story: String,rows: Array):
	g.close()
	g.reset_touch()
	g.panel = PanelContainer.new()
	g.panel.name = "Tale"
	var page = g.style(PAGE+"fa")
	page.set_content_margin_all(PAD)
	page.border_color = Color("8a6a3f")
	g.panel.add_theme_stylebox_override("panel",page)
	var k := scale_of(g)
	var inner: float = k.width-2.*PAD
	# Three answers or more stand in two columns and leave room for the words.
	var columns := 2 if rows.size()>2 else 1
	var lines := ceili(rows.size()/float(columns))
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation",GAP)
	g.panel.add_child(list)
	var top := Label.new()
	top.text = title
	top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top.add_theme_font_override("font",TITLE)
	top.add_theme_font_size_override("font_size",k.title)
	top.add_theme_color_override("font_color",Color("f0d6a0"))
	list.add_child(top)
	var words := new()
	words.name = "Story"
	words.setup(story,k.story)
	list.add_child(words)
	var answers := GridContainer.new()
	answers.columns = columns
	answers.add_theme_constant_override("h_separation",GAP)
	answers.add_theme_constant_override("v_separation",GAP)
	list.add_child(answers)
	for row in rows:
		var b: Button = preload("res://folio.gd").answer(g,row[0],row[1])
		b.add_theme_font_size_override("font_size",k.answer)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_vertical = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = k.row
		answers.add_child(b)
	var need: float = height(title,TITLE,inner,k.title)+height(story,BOLD,inner-BAR,k.story)+lines*(k.row+GAP)+GAP+2.*PAD+14.
	var tall: float = minf(need,k.tall)
	g.place(g.panel,-k.width*.5,-tall*.5,k.width,tall,.5,.5)

func setup(story: String,pixels: int):
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	custom_minimum_size.y = 90.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	scroll.name = "Scroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	text.name = "Words"
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_font_size_override("font_size",pixels)
	text.add_theme_color_override("font_color",Color("efe3cb"))
	text.text = story
	scroll.add_child(text)
	more.mouse_filter = Control.MOUSE_FILTER_IGNORE
	more.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	more.draw.connect(hint)
	add_child(more)

func _process(_dt):
	var left := text.size.y-scroll.size.y-scroll.scroll_vertical
	if below!=(left>6.):
		below = not below
		more.queue_redraw()

func hint():
	if not below:
		return
	var w := size.x-BAR
	var dark := Color(PAGE)
	var clear := Color(dark,0.)
	more.draw_polygon([Vector2(0,size.y-EDGE),Vector2(w,size.y-EDGE),size-Vector2(BAR,0),Vector2(0,size.y)],[clear,clear,dark,dark])
	var at := Vector2(w*.5,size.y-15.)
	more.draw_circle(at,15.,Color("2a1a14"),true,-1,true)
	more.draw_arc(at,15.,0,TAU,32,Color("a5814f"),2.,true)
	more.draw_polyline(PackedVector2Array([at+Vector2(-7,-3),at+Vector2(0,5),at+Vector2(7,-3)]),Color("ffda78"),3.,true)
