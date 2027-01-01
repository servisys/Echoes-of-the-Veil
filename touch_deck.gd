extends Control

# Thumb controls for phones and tablets: a round cluster under the right
# thumb, context pills that appear only when they do something, and a short
# menu beside the compass. The original buttons keep their state and stay
# invisible underneath, so guide, tests and co-op need no special case.
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const GOLD := Color("e3bd7c")
const BONE := Color("f3e9d6")
# Every control is as large as the others: the glow says which one to press,
# not its size. They lie in staggered rows, so that neighbours never touch.
const SIZE := 44.
# Key: centre from the bottom right corner, radius, colour, caption.
const RING := {
	KEY_J:[Vector2(-116,-148),SIZE,"eb984b","Colpo"],
	KEY_K:[Vector2(-213,-148),SIZE,"50d2ef","Eco"],
	KEY_U:[Vector2(-67,-64),SIZE,"d9c7a4","Arma"],
	KEY_L:[Vector2(-164,-64),SIZE,"85aeff","Schiva"],
	KEY_SPACE:[Vector2(-261,-64),SIZE,"d8cdb8","Salta"],
	KEY_H:[Vector2(-358,-64),SIZE,"e0503c",""],
	KEY_V:[Vector2(-67,-232),SIZE,"efc45c","Para"],
	KEY_5:[Vector2(-164,-232),SIZE,"",""],
	KEY_6:[Vector2(-261,-232),SIZE,"",""],
	KEY_7:[Vector2(-310,-148),SIZE,"",""],
	KEY_8:[Vector2(-358,-232),SIZE,"",""],
	KEY_9:[Vector2(-407,-148),SIZE,"",""],
	KEY_5+5:[Vector2(-455,-232),SIZE,"",""],
	KEY_5+6:[Vector2(-455,-64),SIZE,"",""],
	KEY_R:[Vector2(-213,-316),SIZE,"d25a74","Muta"],
	KEY_X:[Vector2(-116,-316),SIZE,"c89a62",""]}
# Two arts of the class, one of the origin, one of the path and one of the
# evolution: arts.gd names and paints them. These two appear once earned, like
# the two spells of the masters after them.
const ARTS := [KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_5+5,KEY_5+6]
# Centre from the top right corner.
const MENU := {KEY_O:[Vector2(-190,46),31.],KEY_B:[Vector2(-262,46),31.],KEY_P:[Vector2(-334,46),31.],KEY_ESCAPE:[Vector2(-406,46),31.],KEY_M:[Vector2(-80,184),31.]}
const PILLS := {KEY_E:Vector2(-316,-330),KEY_F:Vector2(-316,-404)}
const PILL := Vector2(204,62)
# These open a page or change the scene, so they answer when the finger lifts.
const LATE := [KEY_ESCAPE,KEY_O,KEY_B,KEY_P,KEY_M,KEY_E,KEY_F,KEY_N]
# The fight of who plays with few keys (war.gd, few): one great key under the
# thumb, three around it, what helps further out. The third and the fourth of
# the class are drawn by war_bar.gd in the two empty places.
const CLOSE := {
	KEY_J:[Vector2(-98,-98),66.],KEY_K:[Vector2(-236,-82),54.],
	KEY_V:[Vector2(-332,-176),48.],KEY_L:[Vector2(-350,-66),44.],KEY_H:[Vector2(-449,-62),40.]}
const THIRD := Vector2(-216,-202)
const FOURTH := Vector2(-94,-240)
const WIDE_ := 54.
# What is used on the road and never in a fight, with the ordered screen.
const LOOSE := [KEY_SPACE,KEY_X,KEY_R]
var g
var margin := Vector2.ZERO
var measured := Vector2.ZERO
var disc := GradientTexture2D.new()
var clock := 0.
var last := []
var due := 0.
var resting := true
var laid := {}
var laid_at := {}
# Menu strip and thumb cluster, in interface units. The sheet is cut at BAND:
# every control has to lie whole on one side, shadow included.
const BAND := 220.
const SHEET := Vector2(520,664)
var sheet := preload("res://plate.gd").new()
var face := Control.new()
var on: CanvasItem = self

func setup(game):
	g = game
	name = "TouchDeck"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := Gradient.new()
	shade.set_color(0,Color(1,1,1,1))
	shade.set_color(1,Color(.3,.3,.3,1))
	disc.gradient = shade
	disc.fill = GradientTexture2D.FILL_RADIAL
	disc.fill_from = Vector2(.5,.34)
	disc.fill_to = Vector2(.5,1.02)
	disc.width = 128
	disc.height = 128
	g.hud.add_child(self)
	sheet.setup(self,SHEET)
	sheet.brush(paint)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.show_behind_parent = true
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	face.material = sheet.veneer()
	face.draw.connect(show_face)
	add_child(face)
	hide()

# Notch and rounded corners, in interface units.
func measure():
	if measured==size:
		return
	measured = size
	margin = Vector2.ZERO
	if OS.has_feature("web"):
		var answer := str(JavaScriptBridge.eval("(()=>{const d=document.createElement('div');d.style.cssText='position:fixed;visibility:hidden;padding-left:env(safe-area-inset-left);padding-right:env(safe-area-inset-right)';document.body.appendChild(d);const s=getComputedStyle(d);const r=[parseFloat(s.paddingLeft)||0,parseFloat(s.paddingRight)||0,innerWidth].join(',');d.remove();return r})()",true)).split_floats(",")
		if answer.size()==3 and answer[2]>0.:
			margin = Vector2(answer[0],answer[1])*size.x/answer[2]
	elif g.Native.phone():
		var room: Rect2 = g.Roster.Glass.room(g)
		margin = Vector2(room.position.x,size.x-room.end.x)
	# Keep clear of the rounded corners as well.
	margin = margin.clamp(Vector2.ZERO,Vector2.ONE*120.)

func close() -> bool:
	return g.duel.on and g.duel.tactical and g.duel.close_up(g)

func center(key: int) -> Vector2:
	if CLOSE.has(key) and close():
		return Vector2(size.x-margin.y,size.y)+CLOSE[key][0]
	if g.duel.neat(g):
		# Over the slots of spell_bars.gd, and the word Menu beside the map.
		if MENU.has(key) and key!=KEY_M:
			return Vector2(size.x-margin.y,0)+MENU[[KEY_ESCAPE,KEY_O,KEY_B,KEY_P][[KEY_O,KEY_B,KEY_P,KEY_ESCAPE].find(key)]][0]
		if key in LOOSE:
			return Vector2(size.x-margin.y,size.y)+Vector2(-58.-88.*LOOSE.find(key),-236.)
		if PILLS.has(key):
			return Vector2(size.x-margin.y,size.y)+Vector2(-426.,-232. if key==KEY_E else -302.)
	if key==KEY_R and g.duel.tactical:
		# Beside the six rounds of war_bar.gd.
		return Vector2(size.x-margin.y,size.y)+Vector2(-474,-318)
	if RING.has(key):
		return Vector2(size.x-margin.y,size.y)+RING[key][0]
	if MENU.has(key):
		return Vector2(size.x-margin.y,0)+MENU[key][0]
	if key==KEY_N:
		return Vector2(size.x-margin.y-80.,75.)
	return Vector2(size.x-margin.y,size.y)+PILLS[key]-Vector2(PILL.x*.5,0)

func reach(key: int) -> float:
	if CLOSE.has(key) and close():
		return CLOSE[key][1]
	return RING[key][1] if RING.has(key) else (MENU[key][1] if MENU.has(key) else 62.)

func area(key: int) -> Rect2:
	if PILLS.has(key):
		return Rect2(center(key)-PILL*.5,PILL)
	var r := reach(key)
	return Rect2(center(key)-Vector2(r,r),Vector2(r,r)*2.)

func offered(key: int) -> bool:
	if close():
		if CLOSE.has(key): return g.duel.known(g,key)
		if key not in [KEY_ESCAPE,KEY_N,KEY_R]: return false
	if g.duel.neat(g):
		if RING.has(key) and (key not in LOOSE or g.duel.fighting or g.duel.hud.bars.book): return false
		if MENU.has(key) and key!=KEY_ESCAPE and g.duel.fighting: return false
	if key==KEY_N:
		return true
	if key==KEY_X and g.duel.tactical and g.duel.fighting:
		return false
	if not g.buttons.has(key) or not g.buttons[key].visible or g.duel.on and not g.duel.known(g,key):
		return false
	var text: String = g.buttons[key].text
	if key==KEY_E:
		return not text.ends_with("Agisci")
	if key==KEY_F:
		return not text.ends_with("Scelta")
	return true

# The control under a finger, with a little slack around each shape.
func at(point: Vector2) -> int:
	var best := 0
	var gap := INF
	for key in RING.keys()+MENU.keys()+PILLS.keys()+[KEY_N]:
		if not offered(key):
			continue
		var d := INF
		if PILLS.has(key):
			d = 0. if area(key).grow(8).has_point(point) else INF
		else:
			d = point.distance_to(center(key))-reach(key)
		if d<9. and d<gap:
			gap = d
			best = key
	return best

func follow(dt: float):
	clock += dt
	measure()
	for key in g.buttons:
		var b: Button = g.buttons[key]
		if b.modulate.a==0. and laid.get(key)==[size,margin,g.duel.neat(g)] and b.position==laid_at[key]:
			continue
		laid[key] = [size,margin,g.duel.neat(g)]
		b.modulate.a = 0.
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if RING.has(key) or MENU.has(key) or PILLS.has(key):
			var box := area(key)
			b.custom_minimum_size = Vector2.ZERO
			b.set_anchors_preset(Control.PRESET_TOP_LEFT)
			b.position = box.position
			b.size = box.size
		laid_at[key] = b.position
	# Redraw on a change, and fifteen times a second while something moves.
	var moving: bool = not g.quest.keys.is_empty() or g.encounter.can_parry or g.echo>0. or g.dash>0. or g.parry_wait>0. or g.battle_bar.cooldown>0. or g.arts.second>0. or g.pool.hint>=0 or g.craft.busy() or g.arts.blood>0. or g.satchel.wait>0.
	due -= dt
	var now := [close(),g.duel.neat(g),size,g.held_keys.values(),g.battle_bar.auto,g.riposte>0,g.resonance>0,g.forms.charge,ceili(g.forms.left),g.path.job,g.path.origin,g.path.vocation,g.path.spec,g.path.rise,g.craft.active and g.craft.c.pool>=1.,g.arts.power,g.path.available(),g.quest.keys.duplicate(),g.encounter.can_parry,margin,g.satchel.tonics,g.health<100]
	if g.duel.on:
		moving = true
		now.append_array([g.duel.near_,g.duel.answer(g),g.duel.worldly(g,KEY_K),g.duel.advised])
		for key in g.duel.COST:
			now.append(g.duel.ready(g,key))
	for key in RING.keys()+MENU.keys()+PILLS.keys():
		var b: Button = g.buttons[key]
		now.append([offered(key),b.disabled,b.text if PILLS.has(key) or key==KEY_X else ""])
	if now!=last:
		last = now
		sheet.refresh()
		face.queue_redraw()
		due = 0.
	if (moving or not resting) and due<=0.:
		due = .066
		resting = not moving
		queue_redraw()

func round_plate(at_: Vector2,r: float,tint: Color,lit: float,held: bool):
	if held:
		r *= .94
	on.draw_circle(at_+Vector2(0,3),r+2.,Color(0,0,0,.42),true,-1,true)
	var base := Color("241f26").lerp(tint,.24+.3*lit)
	base.a = .86
	on.draw_set_transform(at_,0.,Vector2.ONE)
	# A disc of the gradient, clipped to a circle.
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	for i in 40:
		var d := Vector2.UP.rotated(TAU*i/40.)
		points.append(d*r)
		uvs.append(d*.5+Vector2(.5,.5))
	on.draw_colored_polygon(points,base,uvs,disc)
	on.draw_arc(Vector2.ZERO,r,0,TAU,48,Color("120d0b"),4.,true)
	on.draw_arc(Vector2.ZERO,r-1.,0,TAU,48,Color("8a6a3f").lerp(Color("ffe3a0"),lit),2.2,true)
	on.draw_arc(Vector2.ZERO,r-3.6,PI*1.15,PI*1.85,20,Color(1,1,1,.22),1.6,true)
	on.draw_set_transform(Vector2.ZERO)

func sweep(at_: Vector2,r: float,left: float,full: float):
	if left<=.05:
		return
	var part := clampf(left/maxf(full,.01),0.,1.)
	var points := PackedVector2Array([at_])
	var n := maxi(3,int(36*part))
	for i in n+1:
		points.append(at_+Vector2.UP.rotated(-TAU*part*i/n)*(r-3.))
	if part>.995:
		draw_circle(at_,r-3.,Color("060508b8"),true,-1,true)
	else:
		draw_colored_polygon(points,Color("060508b8"))
	letters(at_+Vector2(0,9),"%.1f"%left,26,BONE)

func letters(at_: Vector2,text: String,pixels: int,color: Color,on: CanvasItem=self):
	on.draw_string_outline(BOLD,at_-Vector2(100,0),text,HORIZONTAL_ALIGNMENT_CENTER,200,pixels,6,Color(0,0,0,.85))
	on.draw_string(BOLD,at_-Vector2(100,0),text,HORIZONTAL_ALIGNMENT_CENTER,200,pixels,color)

func symbol(key: int,c: Color):
	var bar = g.battle_bar
	match key:
		KEY_J,KEY_K:
			if g.duel.on and g.path.job>=0 and not g.duel.worldly(g,key):
				bar.emblem(g.duel.Lore.main_(g,key)[1],c,on)
			else:
				bar.icon(0 if key==KEY_J else 1,c,on)
		KEY_V: bar.icon(2,c,on)
		KEY_L: bar.icon(3,c,on)
		KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_5+5,KEY_5+6: bar.rune(key-KEY_5,c,on)
		KEY_U: bar.emblem(g.duel.Lore.weapon(g),c,on)
		KEY_H:
			# A corked flask, half full.
			on.draw_colored_polygon(PackedVector2Array([Vector2(-3.6,-7),Vector2(3.6,-7),Vector2(4.4,-2),Vector2(10,4),Vector2(10.6,10),Vector2(6.5,14),Vector2(-6.5,14),Vector2(-10.6,10),Vector2(-10,4),Vector2(-4.4,-2)]),Color(c,.95))
			on.draw_line(Vector2(-5.6,-8),Vector2(5.6,-8),c.lightened(.45),3.,true)
			on.draw_line(Vector2(0,-9),Vector2(0,-13),c.lerp(Color("8a6238"),.7),5.,true)
			on.draw_line(Vector2(-6.4,5),Vector2(-6,10),Color(1,1,1,.55),2.,true)
		KEY_X:
			# The head of a horse, mane behind.
			on.draw_colored_polygon(PackedVector2Array([Vector2(4,-14),Vector2(6.4,-9),Vector2(9.4,-5),Vector2(13.6,1.6),Vector2(12.4,5.2),Vector2(8.6,6),Vector2(5.4,2.6),Vector2(2.4,2.4),Vector2(3.4,7.4),Vector2(6,13),Vector2(-10,13),Vector2(-9.6,4),Vector2(-6.4,-4),Vector2(-1,-9)]),c)
			for i in 4:
				var root := Vector2(-1.4-2.6*i,-8.4+4.2*i)
				on.draw_line(root,root+Vector2(-4.6,2.4),c,2.2,true)
			on.draw_circle(Vector2(5.4,-5.2),1.3,Color("2a2018"),true,-1,true)
		KEY_SPACE:
			on.draw_polyline(PackedVector2Array([Vector2(-10,-3),Vector2(0,-13),Vector2(10,-3)]),c,3.6,true)
			on.draw_line(Vector2(0,-12),Vector2(0,5),c,3.6,true)
			on.draw_arc(Vector2(0,4),11,.35,PI-.35,14,c,2.4,true)
		KEY_R:
			if g.path.curse==1:
				# A bat for the vampire.
				for s in [-1,1]:
					on.draw_colored_polygon(PackedVector2Array([Vector2(0,-4),Vector2(s*7,-9),Vector2(s*16,-6),Vector2(s*13,6),Vector2(s*8,2),Vector2(s*4,8),Vector2(0,5)]),c)
			else:
				# A paw for the wolf.
				on.draw_circle(Vector2(0,5),6.5,c,true,-1,true)
				for p in [Vector2(-9,-2),Vector2(-3.4,-8),Vector2(3.4,-8),Vector2(9,-2)]:
					on.draw_circle(p,3.1,c,true,-1,true)
		KEY_O:
			on.draw_colored_polygon(PackedVector2Array([Vector2(-11,-4),Vector2(11,-4),Vector2(13,12),Vector2(-13,12)]),c)
			on.draw_arc(Vector2(0,-5),6.5,PI,TAU,16,c,2.6,true)
			on.draw_line(Vector2(-12,2),Vector2(12,2),Color("2a2018"),2.)
			on.draw_circle(Vector2(0,4),2.6,Color("2a2018"),true,-1,true)
		KEY_ESCAPE:
			# The word, since the ways out of the game are behind it.
			letters(Vector2(0,6),"Menu",18,c,on)
		KEY_B:
			for s in [-1,1]:
				on.draw_colored_polygon(PackedVector2Array([Vector2(s*1.2,-8),Vector2(s*13,-11),Vector2(s*13,8),Vector2(s*1.2,11)]),c)
				for i in 3:
					on.draw_line(Vector2(s*4,-4+i*4.6),Vector2(s*10.5,-5.4+i*4.4),Color("2a2018"),1.4)
		KEY_M:
			# A folded sheet with a road across it.
			for i in 3:
				var x := -13.+i*8.7
				var up := -2. if i%2 else 2.
				on.draw_colored_polygon(PackedVector2Array([Vector2(x,-10+up),Vector2(x+8.,-10-up),Vector2(x+8.,10-up),Vector2(x,10+up)]),c.darkened(.18*(i%2)))
			for i in 4:
				on.draw_line(Vector2(-10+i*5.6,6-i*3.4),Vector2(-7.4+i*5.6,4.4-i*3.4),Color("7a2a18"),2.2,true)
		KEY_P:
			on.draw_arc(Vector2.ZERO,11,0,TAU,28,c,2.6,true)
			for i in 4:
				var d := Vector2.UP.rotated(i*PI/2.)
				on.draw_colored_polygon(PackedVector2Array([d*9,d.orthogonal()*2.8,-d.orthogonal()*2.8]),c)

# A number on the rim of a control.
func tally(at_: Vector2,count: int):
	on.draw_circle(at_,11,Color("8e2f22") if count else Color("2c2523"),true,-1,true)
	on.draw_arc(at_,11,0,TAU,24,GOLD,1.6,true)
	letters(at_+Vector2(0,6),str(count),16,BONE,on)

# What a control costs, on its upper rim.
func price(at_: Vector2,amount: int,enough: bool):
	on.draw_circle(at_,12,Color("2a1c0c"),true,-1,true)
	on.draw_arc(at_,12,0,TAU,24,Color("f0b13c") if enough else Color("7a3a2c"),1.8,true)
	letters(at_+Vector2(0,6),str(amount),16,Color("ffe3a0") if enough else Color("e0705a"),on)

# Everything that stands still, painted once on the plate.
func paint(canvas: CanvasItem):
	on = canvas
	var held: Array = g.held_keys.values()
	var near__ := close()
	for key in RING:
		if not offered(key):
			continue
		var spot: Array = RING[key]
		var art: Array = g.arts.spec(g,key-KEY_5) if key in ARTS else []
		var c := Color(art[3] if art else spot[2])
		if g.duel.on:
			c = Color(spot[2]) if g.duel.worldly(g,key) else g.duel.hud.tint_of(key)
		var where := spot_of(key)
		var lit := 0.
		if (key==KEY_J and (g.battle_bar.auto or g.riposte>0)) or (key==KEY_K and g.resonance>0) or (key==KEY_R and (g.forms.charge==3 or g.forms.left>0)):
			lit = .55
		if key==KEY_7 and g.arts.power>=0:
			lit = .7
		if key==KEY_V and g.encounter.can_parry:
			lit = .9
		if key==KEY_U and g.duel.near_:
			lit = .9
		if key==KEY_X and g.ride.active():
			lit = .45
		if key in held:
			lit = maxf(lit,.45)
		var idle: bool = g.buttons[key].disabled and key!=KEY_J
		if near__:
			# One light at a time: the key to press now.
			lit = 1. if key==g.duel.advised else 0.
		if g.duel.on and g.duel.COST.has(key):
			idle = not g.duel.ready(g,key)
			if key==KEY_V and not idle and not near__:
				lit = maxf(lit,.9)
		if key==KEY_H:
			idle = g.satchel.tonics<=0 or g.health>=100
		var wide := reach(key)
		round_plate(where,wide,c,lit,key in held)
		var grow: float = wide/30.
		for shade in [true,false]:
			on.draw_set_transform(where+Vector2(0,-wide*.1+(2. if shade else 0.)),0.,Vector2.ONE*grow)
			symbol(key,Color(0,0,0,.5) if shade else (c.lerp(Color("6d655c"),.65) if idle else c.lightened(.12)))
		on.draw_set_transform(Vector2.ZERO)
		var caption: String = art[0] if art else spot[3]
		if key==KEY_J:
			caption = "Risposta" if g.riposte>0 else ("Auto" if g.battle_bar.auto else "Colpo")
		elif key==KEY_R:
			caption = "%.0f s"%g.forms.left if g.forms.left>0 else ("Muta" if g.forms.charge==3 else "%d/3"%g.forms.charge)
		elif key==KEY_H:
			caption = "Tonico"
			tally(where+Vector2(31,-31),g.satchel.tonics)
		elif key==KEY_X:
			caption = g.ride.caption()
		if g.duel.on:
			if key in [KEY_J,KEY_K] and not g.duel.worldly(g,key):
				caption = "Risposta" if key==KEY_J and g.riposte>0 else g.duel.label(g,key)
			elif key==KEY_V:
				caption = g.duel.answer(g)
			if not near__ and g.duel.cost(key)>0. and not g.duel.worldly(g,key):
				price(where+Vector2(-31,-31),int(g.duel.cost(key)),g.duel.afford(key))
		if near__ and key in [KEY_J,KEY_K]:
			caption = g.duel.short(g,key)
		letters(where+Vector2(0,wide-(6. if not near__ else 12.)),caption,(17 if caption.length()<9 else 14)+(3 if near__ and wide>50. else 0),Color(BONE,.92),on)
	for key in MENU:
		if not offered(key):
			continue
		var where := spot_of(key)
		round_plate(where,MENU[key][1],Color("6a5030"),.5 if key in held else 0.,key in held)
		on.draw_set_transform(where,0.,Vector2.ONE*1.12)
		symbol(key,GOLD)
		on.draw_set_transform(Vector2.ZERO)
		if key==KEY_O and g.path.available():
			tally(where+Vector2(22,-20),g.path.available())
	for key in PILLS:
		if not offered(key):
			continue
		var box := Rect2(spot_of(key)-PILL*.5,PILL)
		var here: bool = key in g.quest.keys
		var frame := StyleBoxFlat.new()
		frame.bg_color = Color("6b3a22f2") if key in held else Color("2a1a14ea" if key==KEY_E else "16181fea")
		frame.border_color = Color("ffda78") if here else Color("a5814f")
		frame.set_border_width_all(3 if here else 2)
		frame.set_corner_radius_all(31)
		frame.shadow_color = Color(0,0,0,.4)
		frame.shadow_size = 6
		on.draw_style_box(frame,box)
		var text := plain(g.buttons[key].text)
		var pixels := 25
		while pixels>15 and BOLD.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>PILL.x-34.:
			pixels -= 1
		letters(box.get_center()+Vector2(0,pixels*.33),text,pixels,Color("ffe6b4"),on)

# Where a control lies on the plate: the menu sits above the thumb cluster.
func spot_of(key: int) -> Vector2:
	return center(key)-(Vector2(size.x-margin.y,0)-Vector2(SHEET.x,0) if MENU.has(key) else Vector2(size.x-margin.y,size.y)-SHEET)

func show_face():
	var bottom := SHEET.y-BAND
	sheet.show(face,Rect2(0,0,SHEET.x,BAND),Rect2(size.x-margin.y-SHEET.x,0,SHEET.x,BAND))
	sheet.show(face,Rect2(0,BAND,SHEET.x,bottom),Rect2(size.x-margin.y-SHEET.x,size.y-bottom,SHEET.x,bottom))

# What moves: recharge, and the ring around the control the quest asks for.
func _draw():
	if not g:
		return
	var pulse := .5+.5*sin(clock*7.)
	var wait := {KEY_K:[g.echo,g.skin.peak],KEY_L:[g.dash,1.3],KEY_V:[g.parry_wait,1.],KEY_7:[g.arts.blood,g.arts.full(g,2)],KEY_H:[g.satchel.wait,g.satchel.THIRST]}
	for key in ARTS:
		if key!=KEY_7 and offered(key):
			wait[key] = [g.arts.wait(g,key-KEY_5),g.arts.full(g,key-KEY_5)]
	if g.duel.on:
		wait[KEY_K][1] = g.duel.ECHO_REST if g.duel.fighting else 4.
		wait[KEY_L][1] = g.duel.DODGE_REST
		wait[KEY_V][1] = g.duel.BREAK_REST
		if g.duel.answer(g)=="Isola":
			wait[KEY_V][0] = 0.
		wait[KEY_J] = [g.duel.gcd,g.duel.PACE]
		wait[KEY_U] = [g.duel.swing if g.duel.armed(g) else 0.,g.duel.rhythm(g)]
	for key in wait:
		if offered(key):
			sweep(center(key),reach(key),wait[key][0],wait[key][1])
	if g.duel.on and g.duel.advised and offered(g.duel.advised):
		# The control whose moment has come. Bold while it is being learnt.
		var tint: Color = g.duel.hud.tint_of(g.duel.advised).lightened(.3)
		var bold: bool = g.duel.reason!=""
		draw_arc(center(g.duel.advised),reach(g.duel.advised)+5.+3.*pulse,0,TAU,40,Color(tint,.55+.45*pulse),6. if bold else 3.,true)
	if not g.duel.on and g.pool.hint>=0 and offered(KEY_5+g.pool.hint):
		var key: int = KEY_5+g.pool.hint
		draw_arc(center(key),reach(key)+5.+3.*pulse,0,TAU,40,Color(Color(g.arts.spec(g,g.pool.hint)[3]).lightened(.3),.55+.45*pulse),4.,true)
	for key in g.quest.keys:
		if (RING.has(key) or MENU.has(key)) and offered(key):
			draw_arc(center(key),reach(key)+5.+2.*pulse,0,TAU,40,Color("ffda78"),3.5,true)

# Phones have no keys: drop their letters from every sentence.
const SPOKEN := [["Tieni J","Tieni premuto Colpo"],["con J","con Colpo"],["J per","Colpo per"],["1 per contr","Colpo per contr"],["1 per stord","Colpo per stord"],["rispondi con 1","rispondi con Colpo"],["canto con 3","canto con Interrompi"],["premi F e poi G","tocca prima un pulsante e poi l’altro"],
	["premi F","tocca il pulsante d’azione"],["usa F solo","usa il pulsante d’azione solo"],["usa F","tocca il pulsante d’azione"],["Usa G","Tocca il pulsante di scelta"],["usa G","tocca il pulsante di scelta"],
	["premi G","tocca il pulsante di scelta"],[" o F per"," o quello d’azione per"],[" con G"," con il pulsante di scelta"],[" con F"," con il pulsante d’azione"],["G alla campana","Pulsante di scelta alla campana"],
	["R apre","Muta apre"],["R assume","Muta assume"],["R ti fa","Muta ti fa"]]
static var lone: RegEx
static func plain(text: String) -> String:
	if not lone:
		lone = RegEx.create_from_string("(^|[•/–-]\\s*)(?:(?:T|F|G|K|L|V|J|B|R|P|O|C|N|X|CTRL)(?:\\s+•\\s*|\\s+)(?=[A-ZÀ-Ý0-9])|[123](?:\\s+•\\s*|\\s+)(?=(?:Usa Eco|Eco|Para|Colpo|Risposta|Ora)\\b))")
	for pair in SPOKEN:
		text = text.replace(pair[0],pair[1])
	return lone.sub(text,"$1",true).strip_edges()
