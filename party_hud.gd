extends Control

# The companions of a group at a glance: name, class and life of each one, who
# the Sentinel is after, and a line on top for the trials of the crypt and of
# the choir. The fight itself is drawn by duel_hud.gd.
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const INK := Color("050406")
const IRON := Color("7a6040")
const WIDE := 190.
var g
var group
var line := ""
var alarm := false
var shown := {}
var clock := 0.

func setup(game,party):
	g = game
	group = party
	name = "PartyHud"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	g.hud.add_child(self)
	g.hud.move_child(self,2)

func _process(dt):
	clock += dt
	visible = g.duel.on and not g.panel
	if visible:
		queue_redraw()

func letters(at: Vector2,text: String,wide: float,pixels: int,tint: Color,align:=HORIZONTAL_ALIGNMENT_LEFT):
	draw_string_outline(BOLD,at,text,align,wide,pixels,6,Color(0,0,0,.8))
	draw_string(BOLD,at,text,align,wide,pixels,tint)

func _draw():
	if not g or not group.players.has(group.slot):
		return
	var phone: bool = g.skin.arranged==1
	var at := Vector2(24.+g.deck.margin.x,148.) if phone else Vector2(24.,84.)
	var pixels := 21 if phone else 17
	var step := 54. if phone else 48.
	letters(at,"Compagnia %d/4  •  Raduno: %s"%[group.players.size(),group.PLACES[group.rally]],330.,17 if phone else 15,Color("b9ab95"))
	at.y += step*.55
	var seats: Array = group.players.keys()
	seats.sort()
	for seat in seats:
		if seat==group.slot:
			continue
		var p: Dictionary = group.players[seat]
		shown[seat] = move_toward(shown.get(seat,1.),p.hp*.01,get_process_delta_time()*1.6)
		var hunted: bool = g.duel.foe.prey==seat and g.duel.foe.alert and group.boss>0
		draw_circle(at+Vector2(6,-6),6.,INK,true,-1,true)
		draw_circle(at+Vector2(6,-6),4.5,Color(group.COLORS[seat-1]).lightened(.25),true,-1,true)
		letters(at+Vector2(18,0),group.called(seat),WIDE,pixels,Color("ffb59a") if hunted else Color("ffeede"))
		var box := Rect2(at+Vector2(0,7),Vector2(WIDE,14 if phone else 11))
		draw_rect(box.grow(2.),INK)
		draw_rect(box.grow(2.),Color("ff7452") if hunted else IRON,false,1.)
		var tint := Color("5fcf7a") if p.hp>66 else (Color("ffb13c") if p.hp>34 else Color("ff5a36").lerp(Color("ffb13c"),.5+.5*sin(clock*7.)))
		draw_rect(Rect2(box.position,Vector2(WIDE*clampf(shown[seat],0.,1.),box.size.y)),tint)
		letters(at+Vector2(WIDE+8.,18.),group.trade(p),170.,15 if phone else 13,Color("a99c88"))
		at.y += step
	g.duel.below = at.y-4.
	if g.duel.fighting and g.duel.foe.prey==group.slot and group.players.size()>1:
		letters(Vector2(size.x*.5-200.,142. if g.duel.foe.wind<=0. else 168.),"La Sentinella guarda te",400.,20 if phone else 16,Color("ffb59a"),HORIZONTAL_ALIGNMENT_CENTER)
	if line and not g.duel.fighting:
		letters(Vector2(size.x*.5-330.,34.),line,660.,26 if phone else 21,Color("ff6655") if alarm else Color("87f2dc"),HORIZONTAL_ALIGNMENT_CENTER)
