extends Control

# What the class lives on: its resource above the action bar, the state worth
# knowing beside it, and the art whose moment has come. It only reads the
# rules (craft.gd), in the journey alone and in company.
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const Emblem = preload("res://emblem.gd")
const INK := Color("0b090c")
# Rules slot to the slot of the keys 5, 6, 8 and 9.
const KEYS := [0,1,3,4]
var g
# Slot of the keys to press now, -1 for a blow.
var hint := -1
var due := 0.
var shown := []

func setup(game):
	g = game
	name = "PoolBar"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	g.hud.add_child(self)
	g.hud.move_child(self,2)

func active() -> bool:
	return g.craft.active and (not g.party or g.duel.on) and not g.panel and not g.spirit and not g.archive.inside(g) and not g.forms.beast() and not (g.duel.tactical and (g.duel.few(g) or g.duel.neat(g)))

func _process(dt):
	visible = active()
	if not visible:
		hint = -1
		return
	due -= dt
	if due>0.:
		return
	due = .1
	var c = g.craft.c
	var n: int = c.advise() if c.fighting() else -1
	hint = KEYS[n] if n>=0 and c.ready(n) else -1
	var now := [int(c.pool),c.cap,int(c.shield),c.status(),hint,size,g.skin.arranged,g.duel.on]
	if now!=shown:
		shown = now
		queue_redraw()

func letters(at: Vector2,text: String,align: int,wide: float,pixels: int,tint: Color):
	draw_string_outline(BOLD,at,text,align,wide,pixels,6,Color(0,0,0,.8))
	draw_string(BOLD,at,text,align,wide,pixels,tint)

func _draw():
	if not g or not g.craft.active:
		return
	var c = g.craft.c
	var plan: Dictionary = c.trade.data().pool
	var phone: bool = g.skin.arranged==1
	var wide: float = g.duel.WIDE if phone else g.duel.NARROW
	var tall := 13. if phone else 9.
	var at := Vector2((size.x-wide)*.5-(40. if phone else 0.),size.y-(20. if phone else g.battle_bar.TALL+(72. if g.duel.tactical else 25.)))
	var tint := Color(plan.tint)
	var pixels := 19 if phone else 15
	var base := at.y+tall*.5+pixels*.34
	var word: String = c.status()
	if c.shield>=1.:
		word = "Scudo %d"%int(c.shield)+("   " if word else "")+word
	if g.duel.tactical and g.duel.pooled(g):
		# The great bar above already shows it: see war_hud.gd.
		if word:
			letters(Vector2(at.x,base),word,HORIZONTAL_ALIGNMENT_CENTER,wide,pixels,tint.lightened(.35))
		return
	draw_texture_rect_region(Emblem.SHEET,Rect2(at+Vector2(-28,tall*.5-13),Vector2(26,26)),Emblem.piece(plan.icon),tint)
	if plan.get("pips",false):
		var n := int(c.cap)
		var step := minf(30.,wide/n)
		for i in n:
			var middle := at+Vector2((wide-step*n)*.5+step*(i+.5),tall*.5)
			var r := minf(9. if phone else 7.,step*.42)
			draw_circle(middle,r+3.,INK,true,-1,true)
			draw_circle(middle,r+1.5,Color("8a6a3f"),true,-1,true)
			draw_circle(middle,r,tint if c.pool>=i+1 else Color("332b2a"),true,-1,true)
	else:
		draw_rect(Rect2(at,Vector2(wide,tall)).grow(2.),INK)
		draw_rect(Rect2(at,Vector2(wide,tall)).grow(2.),Color("6e5637"),false,1.)
		draw_rect(Rect2(at,Vector2(wide*clampf(c.pool/c.cap,0.,1.),tall)),tint.darkened(.12))
	letters(Vector2(at.x-230.,base),"%s %d"%[plan.name,int(c.pool)],HORIZONTAL_ALIGNMENT_RIGHT,196,pixels,Color("e8dcc4"))
	if word:
		letters(Vector2(at.x+wide+10.,base),word,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,tint.lightened(.35))
