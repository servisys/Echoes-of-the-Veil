extends Control

# What the slow fight needs to be read at a glance: the chosen enemy and what
# it is preparing, a small plate over the others, and life and energy at the
# bottom, between the thumbs.
const TITLE = preload("res://assets/fonts/cinzel-latin-700-normal.woff2")
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const GOLD := Color("ffc94a")
const RED := Color("ff5a36")
const IRON := Color("7a6040")
const INK := Color("050406")
const AMBER := Color("f0b13c")
const WIDE := 430.
var g
var clock := 0.

func setup(game):
	g = game
	name = "DuelHud"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	g.hud.add_child(self)
	g.hud.move_child(self,2)

func _process(dt):
	clock += dt
	visible = not g.panel and not g.spirit
	# Sentences stand over the two bars, clear of the plates of the enemies.
	var rise := -154. if g.skin.arranged==1 else -196.
	if g.note.anchor_top!=1. or g.note.offset_top!=rise:
		var tall: float = g.note.size.y
		g.note.anchor_top = 1.
		g.note.anchor_bottom = 1.
		g.note.offset_top = rise
		g.note.offset_bottom = rise+tall
		if g.skin.arranged==1:
			# Two short lines, left of the thumb controls.
			g.note.offset_left = -300.
			g.note.offset_right = 220.
	if visible:
		queue_redraw()

# Larger on a phone, which is held at arm's length.
func big(mouse: int,phone: int) -> int:
	return phone if g.skin.arranged==1 else mouse

func letters(font: Font,at: Vector2,text: String,wide: float,pixels: int,tint: Color,align:=HORIZONTAL_ALIGNMENT_CENTER):
	draw_string_outline(font,at,text,align,wide,pixels,6,Color(0,0,0,.8))
	draw_string(font,at,text,align,wide,pixels,tint)

func bar(box: Rect2,fill: float,tint: Color):
	draw_rect(box.grow(2.),INK)
	draw_rect(box.grow(2.),IRON,false,1.)
	var full := box
	full.size.x *= clampf(fill,0.,1.)
	var low := tint.darkened(.45)
	if full.size.x>.5:
		draw_polygon([full.position,full.position+Vector2(full.size.x,0),full.end,full.position+Vector2(0,full.size.y)],[tint,tint,low,low])

func diamond(at: Vector2,r: float,tint: Color):
	draw_colored_polygon(PackedVector2Array([at-Vector2(r,0),at-Vector2(0,r),at+Vector2(r,0),at+Vector2(0,r)]),tint)

# What is being prepared, in the colour of its answer.
func chant(box: Rect2,f,wide: bool):
	var gold: bool = f.singing()
	var here: bool = gold or f.contains(g.hero.position)
	var tint := GOLD if gold else (RED if here else Color("8fae9c"))
	bar(box,1.-f.wind/f.duration,tint)
	if f.root>0.:
		draw_rect(box,Color(.5,.8,1.,.45))
	if not wide:
		return
	letters(BOLD,Vector2(box.position.x+10,box.end.y-5),f.move[0],box.size.x-20.,big(18,23),Color("fff3d8"),HORIZONTAL_ALIGNMENT_LEFT)
	letters(BOLD,Vector2(box.position.x+10,box.end.y-5),"%.1f"%f.wind,box.size.x-20.,big(18,23),Color("fff3d8"),HORIZONTAL_ALIGNMENT_RIGHT)
	var advice: String
	if gold:
		advice = "Interrompi!" if g.parry_wait<=0. else ("Stordiscilo, o schiva all’ultimo" if f.move[6] else "Stordiscilo con un’abilità")
	elif here:
		advice = f.cue().get_slice(" • ",1)
	else:
		advice = "Al sicuro"
	letters(BOLD,Vector2(box.position.x,box.end.y+big(25,29)),advice,box.size.x,big(22,29),tint.lightened(.25+.2*sin(clock*9.) if here else .2))

func _draw():
	if not g:
		return
	var chosen = g.battle_bar.current()
	if chosen and chosen.get("folk")==null:
		chosen = null
	if chosen:
		crown(chosen)
	for foe in g.foes.values():
		if foe!=chosen and foe.get("folk")!=null and foe.alert and foe.actor.visible:
			plate(foe)
	own()

func crown(f):
	var left := (size.x-WIDE)*.5
	var middle := size.x*.5
	var shade := Color(.02,.02,.03,.7)
	var clear := Color(shade,0.)
	var tall := 136. if f.wind>0. else 78.
	for side in [-1.,1.]:
		draw_polygon([Vector2(middle,0),Vector2(middle+side*WIDE*.62,0),Vector2(middle+side*WIDE*.62,tall),Vector2(middle,tall)],[shade,clear,clear,shade])
	letters(TITLE,Vector2(left,22),f.title,WIDE,big(19,23),Color("e3bd7c"))
	var life: float = float(g.remaining[f.key])/f.vital
	bar(Rect2(left+20,31,WIDE-40,15),life,Color("d0352c"))
	letters(BOLD,Vector2(left,46),"%d%%"%ceili(life*100.),WIDE,big(15,19),Color("ffeede"))
	# The three cracks, which Eco bursts.
	for i in 3:
		var at := Vector2(middle-24+24*i,60)
		diamond(at,9.,INK)
		diamond(at,7.,Color("ffb04a").lightened(.25*absf(sin(clock*5.)) if f.cracks==3 else 0.) if i<f.cracks else Color("3a3029"))
	if f.wind>0.:
		chant(Rect2(left+40,73,WIDE-80,26),f,true)
	elif f.root>0.:
		letters(BOLD,Vector2(left,96),"Scoperto • %.1f s"%f.root,WIDE,big(20,26),Color("9fe8ff"))

func plate(f):
	var top: Vector3 = f.actor.global_position+Vector3.UP*2.25*f.actor.scale.y
	if not g.camera.is_position_in_frustum(top):
		return
	var at: Vector2 = g.camera.unproject_position(top)
	at.y = maxf(at.y,160.)
	letters(BOLD,at+Vector2(-90,-6),f.title,180,big(15,20),Color("e8d3ab"))
	bar(Rect2(at.x-46,at.y,92,8),float(g.remaining[f.key])/f.vital,Color("c23a30"))
	if f.wind>0.:
		chant(Rect2(at.x-46,at.y+13,92,9),f,false)
		if f.singing():
			letters(BOLD,at+Vector2(-90,46),"Interrompi!" if g.parry_wait<=0. else f.move[0],180,big(17,25),GOLD)

func own():
	var wide := 270.
	var at := Vector2((size.x-wide)*.5-(40. if g.skin.arranged==1 else 0.),size.y-(66. if g.skin.arranged==1 else 146.))
	bar(Rect2(at,Vector2(wide,16)),g.skin.shown_life,Color("d0352c"))
	letters(BOLD,at+Vector2(0,14),"%d"%g.health,wide,big(16,19),Color("ffeede"))
	bar(Rect2(at+Vector2(0,22),Vector2(wide,14)),g.duel.energy/g.duel.FULL,AMBER)
	letters(BOLD,at+Vector2(0,35),"%d"%int(g.duel.energy),wide,big(15,18),Color("fff6df"))
	# Time to the next blow of the weapon.
	if g.duel.fighting:
		var part: float = 1.-g.duel.swing/g.duel.RHYTHM
		draw_rect(Rect2(at+Vector2(0,40),Vector2(wide*part,3)),Color("e9dcc0"))

func float_text(actor: Node3D,text: String,tint: Color):
	var label := Label3D.new()
	label.text = text
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 52
	label.outline_size = 12
	label.modulate = tint
	label.pixel_size = .008
	label.no_depth_test = true
	label.position = actor.position+Vector3(-.5,2.2*actor.scale.y,0)
	g.land.add_child(label)
	var tween := label.create_tween()
	tween.tween_property(label,"position:y",label.position.y+.9,.9)
	tween.tween_callback(label.queue_free)
