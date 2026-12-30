extends Button

# A bronze medallion with a symbol. The symbol says what it is, the card of
# the page tells the rest when it is touched.
const Loot = preload("res://loot.gd")
const Names = preload("res://emblem_names.gd")
const SHEET = preload("res://assets/icons/emblems_icons.webp")
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const CELL := 128.
const FACE := 192.
const LOW := Names.ROWS*CELL
const GOLD := Color("ffdf9e")
# Letters are this much larger on a small glass, see glass.gd. Read when a
# medallion or a text is made; world.close() puts it back.
static var big := 1.
var letters := roundi(15*big)
var symbol := "star"
# An object of the bag instead of a symbol.
var item := -1
# The portrait of a mount instead of a symbol: see mounts.gd.
var mount := -1
var portraits: Texture2D
var tint := Color("7a5a34")
var side := 76.
var lit := false
# In use, known or finished.
var on := false
var locked := false
var pips := [0,0]
var badge := ""
var caption := ""
# Shown under the medallion next to a coin. A caption may have two lines.
var price := 0

static func piece(name_: String) -> Rect2:
	var i: int = maxi(0,Names.NAMES.find(name_))
	return Rect2(i%Names.COLUMNS*CELL,i/Names.COLUMNS*CELL,CELL,CELL)

static func glyph(name_: String,pixels: float,color:=GOLD) -> TextureRect:
	var cut := AtlasTexture.new()
	cut.atlas = SHEET
	cut.region = piece(name_).grow(-12)
	var t := TextureRect.new()
	t.texture = cut
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.custom_minimum_size = Vector2(pixels,pixels)
	t.modulate = color
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return t

func _init():
	for state in ["normal","hover","pressed","disabled","focus"]:
		add_theme_stylebox_override(state,StyleBoxEmpty.new())
	focus_mode = Control.FOCUS_ALL

func _ready():
	var wide := side
	if caption:
		var long := 0.
		for part in caption.split("\n"):
			long = maxf(long,BOLD.get_string_size(part,HORIZONTAL_ALIGNMENT_LEFT,-1,letters).x+4.)
		wide = maxf(side,minf(side+(34. if letters==15 else 90.),long))
	var under := letters*caption.count("\n")*1.05
	custom_minimum_size = Vector2(wide,side+under+(letters+5. if caption or price else 0.)+(20. if caption and price else 0.))
	if item>=0:
		var picture = preload("res://pack_icon.gd").new(item)
		picture.bare = true
		picture.scale = Vector2.ONE*side*.7/48.
		picture.position = Vector2(wide*.5,side*.5)-Vector2(24,24)*picture.scale
		picture.modulate = Color(.35,.35,.4) if locked else Color.WHITE
		add_child(picture)
	for change in [mouse_entered,mouse_exited,focus_entered,focus_exited,button_down,button_up]:
		change.connect(queue_redraw)
	var over := Control.new()
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over.draw.connect(marks.bind(over))
	draw.connect(over.queue_redraw)
	add_child(over)

func disc(on_: CanvasItem,index: int,box: Rect2,color: Color):
	on_.draw_texture_rect_region(SHEET,box,Rect2(index*256.,LOW,256,256),color)

func _draw():
	var mid := Vector2(size.x*.5,side*.5)
	var half := side*(.5 if not button_pressed and get_draw_mode()!=DRAW_PRESSED else .47)
	var box := Rect2(mid-Vector2(half,half),Vector2(half,half)*2.)
	disc(self,0,box,Color(.55,.52,.5) if locked else (Color(1.12,1.06,.95) if on or is_hovered() else Color(.82,.78,.74)))
	disc(self,1,box,Color("2b272d") if locked else tint.darkened(.12 if on else .5))
	if mount>=0:
		# Loaded only where it is looked at, and held while it is drawn.
		if not portraits:
			portraits = load("res://assets/icons/mounts.webp")
		var r := half*.8
		draw_texture_rect_region(portraits,Rect2(mid-Vector2(r,r),Vector2(r,r)*2.),Rect2(mount%4*FACE,mount/4*FACE,FACE,FACE),Color(.4,.4,.45) if locked else Color.WHITE)
	elif item<0 and symbol:
		var r := half*.66
		var ink := Color("7d766d") if locked else (Color("fff3d6") if on else tint.lerp(Color("f3d9a4"),.72))
		draw_texture_rect_region(SHEET,Rect2(mid-Vector2(r,r),Vector2(r,r)*2.),piece(symbol).grow(-4),ink)

func marks(over: Control):
	var mid := Vector2(size.x*.5,side*.5)
	if lit or has_focus():
		var r := side*.545
		disc(over,2,Rect2(mid-Vector2(r,r),Vector2(r,r)*2.),Color("ffd27a") if lit else Color("ffd27a",.4))
	var low := mid+Vector2(side*.34,side*.34)
	if locked or on:
		var s := side*.17
		over.draw_circle(low,s,Color("120e12"),true,-1,true)
		over.draw_arc(low,s,0,TAU,24,Color("9a7a48") if locked else Color("7fe08a"),1.6,true)
		var g := s*.95
		over.draw_texture_rect_region(SHEET,Rect2(low-Vector2(g,g),Vector2(g,g)*2.),piece("lock" if locked else "check-bold"),Color("c9b48c") if locked else Color("a6f5ae"))
	if item>=100:
		Loot.stones(over,mid+Vector2(0,side*.47),Loot.FINDS[item-100][2],side*.05)
	if pips[1]:
		for i in pips[1]:
			var at := mid+Vector2.DOWN.rotated((float(pips[1]-1)*.5-i)*.34)*side*.46
			over.draw_circle(at,side*.065,Color("0b090c"),true,-1,true)
			over.draw_circle(at,side*.045,Color("ffce6b") if i<pips[0] else Color("4a4038"),true,-1,true)
	if badge:
		var w := BOLD.get_string_size(badge,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+12.
		var plate := Rect2(mid.x+side*.5-w+6.,-2,w,22)
		over.draw_rect(plate,Color("0d0a0dee"))
		over.draw_rect(plate,Color("a5814f"),false,1.)
		over.draw_string(BOLD,plate.position+Vector2(6,17),badge,HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("fff0cf"))
	if caption:
		var row := 0
		for part in caption.split("\n"):
			over.draw_string(BOLD,Vector2(-20,side+letters*(1.+row*1.05)),part,HORIZONTAL_ALIGNMENT_CENTER,size.x+40,letters,Color("ffe2a8") if lit or on else (Color("7f776c") if locked else Color("c9b998")))
			row += 1
	if price:
		var cost := str(price)
		var long := BOLD.get_string_size(cost,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+22.
		var from := Vector2(mid.x-long*.5,side+(letters*(1.+caption.count("\n")*1.05)+5 if caption else 1))
		over.draw_texture_rect_region(SHEET,Rect2(from,Vector2(20,20)),piece("circle-multiple"),Color("ffc659"))
		over.draw_string(BOLD,from+Vector2(23,16),cost,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("f3e6cb"))
