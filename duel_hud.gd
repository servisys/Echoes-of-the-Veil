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
# Entries shown at most on the hero, on the chosen enemy and on the others.
const OWN := 7
const FOE := 5
const OTHERS := 3
# An effect with less than this to go blinks.
const ENDING := 3.
const Emblem = preload("res://emblem.gd")
const Rounds = preload("res://rounds.gd")
var auras := preload("res://auras.gd").new()
# Where the effects of the chosen enemy stand: they make room for a chant.
var ledge := 78.
var g
var clock := 0.
# Where the sentences of the world stand outside a fight.
var home := []

func setup(game):
	g = game
	auras.setup(g)
	name = "DuelHud"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	g.hud.add_child(self)
	g.hud.move_child(self,2)

func _process(dt):
	clock += dt
	visible = g.duel.on and not g.panel and not g.spirit and not g.archive.inside(g)
	if not g.duel.trial and not g.duel.fighting:
		# Away from a fight the sentences go back where the story has them.
		if home:
			for i in 4:
				g.note.set_anchor(i,home[i],false,false)
			for i in 4:
				g.note.set_offset(i,home[4+i])
			home = []
		if visible:
			queue_redraw()
		return
	if home.is_empty():
		for i in 4:
			home.append(g.note.get_anchor(i))
		for i in 4:
			home.append(g.note.get_offset(i))
	# Sentences stand over the two bars, clear of the plates of the enemies.
	var rise: float = -204. if g.skin.arranged==1 else -g.battle_bar.TALL-(212. if g.duel.tactical else 160.)
	var right := 220.
	if g.skin.arranged==1 and g.duel.neat(g) and get("bars") and get("bars").field().size.x>0.:
		# Never against the slots of the abilities.
		right = minf(right,get("bars").field().position.x-g.hud_size().x*.5-22.)
	if g.note.anchor_top!=1. or g.note.offset_top!=rise or g.skin.arranged==1 and absf(g.note.offset_right-right)>.5:
		var tall: float = g.note.size.y
		g.note.anchor_top = 1.
		g.note.anchor_bottom = 1.
		g.note.offset_top = rise
		g.note.offset_bottom = rise+tall
		if g.skin.arranged==1:
			# Two short lines, left of the thumb controls.
			g.note.offset_left = -300.
			g.note.offset_right = right
	if visible:
		queue_redraw()

# Only the ordered screen keeps a log: see fight_frames.gd.
func dealt(_foe,_damage: int,_who: int): pass
func taken_(_foe,_damage: int): pass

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
	if full.size.x>.5:
		Rounds.fall(self,full,tint)

func diamond(at: Vector2,r: float,tint: Color):
	Rounds.diamond(self,at,r,tint)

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
	letters(BOLD,Vector2(box.position.x+10,box.end.y-5),f.verse(),box.size.x-20.,big(18,23),Color("fff3d8"),HORIZONTAL_ALIGNMENT_LEFT)
	letters(BOLD,Vector2(box.position.x+10,box.end.y-5),"%.1f"%g.duel.left(f),box.size.x-20.,big(18,23),Color("fff3d8"),HORIZONTAL_ALIGNMENT_RIGHT)
	var advice: String
	if f.get("calling")==true:
		advice = f.cue().get_slice(" • ",1)
		tint = GOLD
	elif gold:
		advice = "Interrompi!" if g.parry_wait<=0. else ("Stordiscilo, o schiva all’ultimo" if f.bites() else "Stordiscilo con un’abilità")
	elif here:
		advice = f.cue().get_slice(" • ",1)
	else:
		advice = "Al sicuro"
	letters(BOLD,Vector2(box.position.x,box.end.y+big(25,29)),advice,box.size.x,big(22,29),tint.lightened(.25+.2*sin(clock*9.) if here else .2))

func _draw():
	if not g:
		return
	auras.turn()
	taken.clear()
	leader = null if g.party else g.duel.Tactics.first(g)
	var chosen = g.battle_bar.current()
	if chosen:
		crown(chosen)
	for foe in g.foes.values():
		if foe!=chosen and g.duel.engaged(g,foe) and foe.actor.visible:
			plate(foe)
	if not g.party:
		duties(chosen)
	if vital():
		own()
	if g.raid.on():
		company()
	elif g.duel.mate and g.duel.mate.here:
		squire(g.duel.mate)
	boons()

# The symbol of an effect, darker from the top as its time goes by.
func token(box: Rect2,e: Dictionary):
	draw_rect(box.grow(1.),INK)
	draw_rect(box,Color(e.tint,.24))
	draw_texture_rect_region(Emblem.SHEET,box.grow(-2.),Emblem.piece(e.icon),e.tint.lightened(.25))
	if e.left>=0. and e.full>0.:
		var gone := box
		gone.size.y *= clampf(1.-e.left/e.full,0.,1.)
		draw_rect(gone,Color(0,0,0,.62))
	draw_rect(box,RED if e.bad else e.tint,false,2.)

func hour(e: Dictionary) -> Color:
	if e.left<0. or e.left>ENDING:
		return Color("fff3d8")
	return GOLD.lerp(RED,.5+.5*sin(clock*9.))

func named(e: Dictionary) -> String:
	return "%s %d"%[e.title,e.n] if e.n else e.title

# What helps or weakens the hero: symbol, time and name, one under the other
# below the life globe, above the thumb.
func boons():
	var list: Array = auras.on_hero()
	if list.is_empty():
		return
	# What weakens comes first.
	list = list.filter(func(e): return e.bad)+list.filter(func(e): return not e.bad)
	var phone: bool = g.skin.arranged==1
	var x: float = 18.+(g.deck.margin.x if phone else 0.)
	var side := 34. if phone else 28.
	var step := side+6.
	# On the computer below the two rows of keys.
	var y := 134. if phone else 100.
	if g.duel.mate and g.duel.mate.here:
		y = 142. if phone else 188.
	# In a group the companions stand there first.
	y = maxf(y,g.duel.below)
	if phone and g.raid.on():
		# Below the three of the company.
		y = 262.
	var notice: Button = g.battle_bar.loot_button
	var pixels := big(18,23)
	for i in mini(list.size(),OWN):
		if notice.visible and y+side>notice.position.y-4. and y<notice.position.y+notice.size.y+4.:
			y = notice.position.y+notice.size.y+6.
		var e: Dictionary = list[i]
		var shade := Color(.02,.02,.03,.6)
		Rounds.fade(self,Rect2(x-4,y-3,254,side+6),shade)
		token(Rect2(x,y,side,side),e)
		var base := y+side*.5+pixels*.34
		var from := x+side+8.
		if e.left>=0.:
			letters(BOLD,Vector2(from,base),auras.clock(e.left),44,pixels+1,hour(e),HORIZONTAL_ALIGNMENT_LEFT)
			from += 46.
		letters(BOLD,Vector2(from,base),named(e),-1,pixels,Color("ffb3a0") if e.bad else Color("efe3cb"),HORIZONTAL_ALIGNMENT_LEFT)
		y += step
	if list.size()>OWN:
		letters(BOLD,Vector2(x,y+pixels),"+%d"%(list.size()-OWN),-1,pixels,Color("cbbfa8"),HORIZONTAL_ALIGNMENT_LEFT)

# What stands on the chosen enemy, in a row below its cracks.
func ailments(list: Array,middle: float):
	var shown := mini(list.size(),FOE)
	var wide := float(big(88,104))
	var side := 34. if g.skin.arranged==1 else 28.
	var left := middle-wide*shown*.5
	for i in shown:
		var e: Dictionary = list[i]
		var x := left+wide*i
		var time := auras.clock(e.left)
		var pixels := big(18,23)
		var room := BOLD.get_string_size(time,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x
		var start := x+(wide-side-6.-room)*.5
		token(Rect2(start,ledge,side,side),e)
		letters(BOLD,Vector2(start+side+6.,ledge+side*.5+pixels*.34),time,-1,pixels,hour(e),HORIZONTAL_ALIGNMENT_LEFT)
		var words := named(e)
		var small := big(15,19)
		while small>11 and BOLD.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,small).x>wide-4.:
			small -= 1
		letters(BOLD,Vector2(x,ledge+side+big(16,19)),words,wide,small,e.tint.lightened(.35))
	if list.size()>shown:
		letters(BOLD,Vector2(left+wide*shown+4.,ledge+side*.5+7.),"+%d"%(list.size()-shown),-1,big(16,20),Color("cbbfa8"),HORIZONTAL_ALIGNMENT_LEFT)

# The companion the healer watches, at the left like in a party.
func squire(mate):
	var at := Vector2(128.,104.) if g.skin.arranged==1 else Vector2(24.,150.)
	var low: bool = mate.life<=66.
	var tint := Color("5fcf7a") if not low else Color("ffb13c").lerp(RED,.5+.5*sin(clock*7.) if mate.life<35. else 0.)
	letters(BOLD,at,mate.name_ if mate.up() else mate.name_+" è a terra",190,big(17,22),Color("ffeede"),HORIZONTAL_ALIGNMENT_LEFT)
	bar(Rect2(at+Vector2(0,7),Vector2(190,17)),mate.life/mate.FULL,tint)
	draw_rect(Rect2(at+Vector2(0,7),Vector2(190,17)),Color(1,1,1,.5*mate.hurt))
	letters(BOLD,at+Vector2(0,22),"%d"%ceili(mate.life),190,big(15,19),Color("ffeede"))

# The three companions of a raid: duty by colour, life, and who is down.
func company():
	var phone: bool = g.skin.arranged==1
	var at := Vector2(128.,136.) if phone else Vector2(24.,368.)
	for m in g.raid.mates:
		var tint := Color(m.TINTS[m.role])
		var low: bool = m.life<=40.
		draw_rect(Rect2(at-Vector2(9,15),Vector2(4,37)),tint)
		letters(BOLD,at,m.name_+(" • a terra" if m.down() else ""),190,big(16,20),RED if m.down() else tint.lightened(.45),HORIZONTAL_ALIGNMENT_LEFT)
		var box := Rect2(at+Vector2(0,6),Vector2(170,14))
		bar(box,m.life/m.FULL,Color("5fcf7a") if not low else Color("ffb13c").lerp(RED,.5+.5*sin(clock*7.)))
		draw_rect(box,Color(1,1,1,.4*m.hurt))
		at.y += 46.

func crown(f):
	var left := (size.x-WIDE)*.5
	var middle := size.x*.5
	var shade := Color(.02,.02,.03,.7)
	# That it stands still is already said in words, below.
	var list: Array = auras.on_foe(f,f.wind>0.)
	var goal := 78.
	if f.wind>0.:
		goal = float(big(130,138))
	elif f.root>0.:
		goal = 108.
	# At once out of the way of a chant, gently back.
	ledge = goal if list.is_empty() or goal>ledge else move_toward(ledge,goal,get_process_delta_time()*420.)
	var tall := 136. if f.wind>0. else 78.
	if list:
		tall = maxf(tall,ledge+66.)
	for side in [-1.,1.]:
		Rounds.fade(self,Rect2(middle-(WIDE*.62 if side<0. else 0.),0,WIDE*.62,tall),shade,side>0.)
	letters(TITLE,Vector2(left,22),g.encounter.known(g,f),WIDE,big(19,23),Color("e3bd7c"))
	var life: float = float(g.remaining[f.key])/g.encounter.full(g,f)
	bar(Rect2(left+20,31,WIDE-40,15),life,Color("d0352c"))
	letters(BOLD,Vector2(left,46),"%d%%"%ceili(life*100.),WIDE,big(15,19),Color("ffeede"))
	var rank: int = g.Ranks.shown(g,f)
	if rank:
		letters(BOLD,Vector2(left+26,46),"Liv. %d"%rank,WIDE-52,big(15,19),g.Ranks.tint(g,rank),HORIZONTAL_ALIGNMENT_RIGHT)
	if f.gifts:
		letters(BOLD,Vector2(left+26,46),g.Ranks.names(f),WIDE-52,big(15,19),Color("ffdf9a"),HORIZONTAL_ALIGNMENT_LEFT)
	elif f.aloft:
		letters(BOLD,Vector2(left+26,46),"In volo",WIDE-52,big(15,19),Color("cfe4ff"),HORIZONTAL_ALIGNMENT_LEFT)
	# The three cracks, which Eco bursts.
	for i in 3:
		var at := Vector2(middle-24+24*i,60)
		diamond(at,9.,INK)
		diamond(at,7.,Color("ffb04a").lightened(.25*absf(sin(clock*5.)) if f.cracks==3 else 0.) if i<f.cracks else Color("3a3029"))
	if f.cracks:
		# They close again unless another one is opened.
		letters(BOLD,Vector2(middle+40,66),auras.clock(f.fading),60,big(15,19),GOLD.lerp(RED,.5+.5*sin(clock*9.)) if f.fading<ENDING else Color("ffcf8a"),HORIZONTAL_ALIGNMENT_LEFT)
	if list:
		ailments(list,middle)
	if f.wind>0.:
		chant(Rect2(left+40,73,WIDE-80,26),f,true)
	elif f.get("apart") and f.apart>0.:
		letters(BOLD,Vector2(left,96),"Isolato • se lo colpisci torna libero • %.0f s"%ceilf(f.apart),WIDE,big(20,26),Color("b8c0ff"))
	elif f.root>0.:
		letters(BOLD,Vector2(left,96),"Fermo • colpi più forti • %.1f s"%f.root,WIDE,big(20,26),Color("9fe8ff"))

# Words over the enemies that already have their place in this picture.
var taken := []
var leader

# A place for a block of words that covers no other: here, or a step away.
func settle(box: Rect2,highest: float) -> float:
	for step in [0.,-1.,1.,-2.,2.,-3.,3.]:
		var there := Rect2(box.position+Vector2(0,step*(box.size.y+2.)),box.size)
		if there.position.y>=highest and not taken.any(func(t): return t.intersects(there)):
			taken.append(there)
			return there.position.y-box.position.y
	taken.append(box)
	return 0.

# Symbol and name of a duty, centred on a point. Whom to strike first glows.
func duty(f,at: Vector2):
	var row: Array = g.duel.Tactics.DUTY[f.duty]
	var tint := Color(row[2]) if f.apart<=0. else Color("9aa0b8")
	if f==leader and f!=g.battle_bar.current():
		tint = tint.lightened(.4*absf(sin(clock*5.)))
		draw_colored_polygon(PackedVector2Array([at+Vector2(-7,-34),at+Vector2(7,-34),at+Vector2(0,-25)]),tint)
	var pixels := big(16,22)
	var side := float(big(20,26))
	var wide := BOLD.get_string_size(row[0],HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x
	var x := at.x-(wide+side+6.)*.5
	draw_texture_rect_region(Emblem.SHEET,Rect2(x,at.y-side*.82,side,side),Emblem.piece(row[1]),tint)
	letters(BOLD,Vector2(x+side+6.,at.y),row[0],-1,pixels,tint.lightened(.25),HORIZONTAL_ALIGNMENT_LEFT)

# The duty of whoever has no plate: the chosen one, and those still at peace.
# One decides from afar whom to strike first.
func duties(chosen):
	for f in g.foes.values():
		if not f.duty or not f.actor.visible or not g.near(f.actor.position,26.) or f!=chosen and g.duel.engaged(g,f):
			continue
		var top: Vector3 = f.actor.global_position+Vector3.UP*2.25*f.actor.scale.y
		if not g.camera.is_position_in_frustum(top):
			continue
		var at: Vector2 = g.camera.unproject_position(top)
		at.y += settle(Rect2(at.x-70,at.y-big(20,26),140,big(24,30)),60.)
		duty(f,at)

func plate(f):
	var top: Vector3 = f.actor.global_position+Vector3.UP*2.25*f.actor.scale.y
	if not g.camera.is_position_in_frustum(top):
		return
	var at: Vector2 = g.camera.unproject_position(top)
	at.y = maxf(at.y,160.)
	var up := 0.
	if f.get("duty"):
		up = float(big(20,26))
	at.y += settle(Rect2(at.x-75,at.y-22.-up,150,34.+up+(26. if f.wind>0. else 0.)),130.)
	if up:
		duty(f,at-Vector2(0,big(24,28)))
	var list: Array = auras.on_foe(f)
	var shown := mini(list.size(),OTHERS)
	var side := 28. if g.skin.arranged==1 else 24.
	for i in shown:
		# Symbol and time only: the name is read by choosing this enemy.
		var x := at.x-(side+12.)*shown*.5+(side+12.)*i+6.
		token(Rect2(x,at.y-side-46.-up,side,side),list[i])
		letters(BOLD,Vector2(x-12.,at.y-28.-up),auras.clock(list[i].left),side+24.,big(15,19),hour(list[i]))
	var rank: int = g.Ranks.shown(g,f)
	letters(BOLD,at+Vector2(-130,-6),("%d  "%rank if rank else "")+g.encounter.known(g,f),260,big(15,20),Color("ffcf5a") if f.gifts else (g.Ranks.tint(g,rank).lerp(Color("e8d3ab"),.45) if rank else Color("e8d3ab")))
	bar(Rect2(at.x-46,at.y,92,8),float(g.remaining[f.key])/g.encounter.full(g,f),Color("c23a30"))
	if f.wind>0.:
		chant(Rect2(at.x-46,at.y+13,92,9),f,false)
		if f.singing():
			letters(BOLD,at+Vector2(-90,46),"Interrompi!" if g.parry_wait<=0. and not f.firm else f.verse(),180,big(17,25),GOLD)

func width() -> float:
	return g.duel.WIDE if g.skin.arranged==1 else g.duel.NARROW

# Whether life and energy are worth two bars in the middle.
func vital() -> bool:
	return visible and (g.duel.trial or g.duel.fighting or g.duel.energy<g.duel.FULL or g.health<100)

func own():
	var phone: bool = g.skin.arranged==1
	var wide := width()
	var tall := 16. if phone else 13.
	var thin := 14. if phone else 11.
	var at := Vector2((size.x-wide)*.5-(40. if phone else 0.),size.y-(66. if phone else g.battle_bar.TALL+70.))
	counsel(at,wide)
	bar(Rect2(at,Vector2(wide,tall)),g.skin.shown_life,Color("d0352c"))
	if g.duel.shell>=1.:
		# What a shield still takes, in white over the life.
		draw_rect(Rect2(at,Vector2(wide*minf(1.,g.duel.shell/100.),tall)),Color(.85,.93,1.,.6))
	letters(BOLD,at+Vector2(0,tall-2.),"%d"%g.health+("  +%d"%int(g.duel.shell) if g.duel.shell>=1. else ""),wide,big(14,19),Color("ffeede"))
	at.y += tall+(6. if phone else 5.)
	bar(Rect2(at,Vector2(wide,thin)),g.duel.energy/g.duel.FULL,AMBER)
	letters(BOLD,at+Vector2(0,thin-1.),"%d"%int(g.duel.energy),wide,big(13,18),Color("fff6df"))
	# Time to the next blow of the weapon.
	if g.duel.fighting:
		var part: float = 1.-g.duel.swing/g.duel.rhythm(g)
		draw_rect(Rect2(at+Vector2(0,thin+4.),Vector2(wide*part,3)),Color("e9dcc0"))

# The sentence that explains the control which is glowing.
func counsel(at: Vector2,wide: float):
	var d = g.duel
	if not d.casting.is_empty():
		var part: float = 1.-d.casting.left/d.casting.time
		var tint := tint_of(d.casting.key)
		bar(Rect2(at+Vector2(0,-36),Vector2(wide,24)),part,tint)
		letters(BOLD,at+Vector2(0,-17),d.Lore.title(g,d.casting.key),wide,big(18,22),Color("fff3d8"))
		return
	if not d.reason:
		return
	var text: String = "%s: %s"%[d.Lore.title(g,d.advised),d.reason] if d.advised else d.reason
	var pixels := big(21,29)
	# A long one gets smaller, it is never cut.
	while pixels>15 and BOLD.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>wide+260.:
		pixels -= 1
	letters(BOLD,at+Vector2(-130,-14),text,wide+260.,pixels,tint_of(d.advised).lightened(.35))

func tint_of(key: int) -> Color:
	if key in [KEY_J,KEY_K] and g.path.job>=0:
		return Color(g.duel.Lore.main_(g,key)[2])
	if key in g.duel.Lore.CRAFTS:
		var art: Array = g.arts.spec(g,key-KEY_5)
		return Color(art[3]) if art else Color("cbbfa8")
	return Color(g.deck.RING[key][2]) if g.deck.RING.has(key) else Color("cbbfa8")

# The page that presents new abilities: symbol, what it does, when to use it.
func teach(title: String,keys: Array,intro:=""):
	var Tale = preload("res://tale.gd")
	g.close()
	g.reset_touch()
	var k: Dictionary = Tale.scale_of(g)
	g.panel = PanelContainer.new()
	g.panel.name = "Tale"
	var page = g.style("120f10fa")
	page.set_content_margin_all(16.)
	page.border_color = Color("8a6a3f")
	g.panel.add_theme_stylebox_override("panel",page)
	var tall: float = minf(k.tall,150.+keys.size()*160.+(110. if intro else 0.))
	g.place(g.panel,-k.width*.5,-tall*.5,k.width,tall,.5,.5)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation",6)
	g.panel.add_child(list)
	list.add_child(line(title,TITLE,k.title,Color("f0d6a0"),true))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",10)
	scroll.add_child(body)
	if intro:
		body.add_child(line(intro,BOLD,k.story-5,Color("cfc3ad"),true))
	for key in keys:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",18)
		body.add_child(row)
		var medal := Control.new()
		medal.custom_minimum_size = Vector2(104,104)
		medal.draw.connect(paint_medal.bind(medal,key))
		row.add_child(medal)
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.add_theme_constant_override("separation",0)
		row.add_child(words)
		words.add_child(line(g.duel.Lore.title(g,key)+(price_line(key)),TITLE,k.story-5,tint_of(key).lightened(.2)))
		words.add_child(line(g.duel.Lore.what(g,key),BOLD,k.story-5,Color("efe3cb")))
		words.add_child(line("Quando: "+g.duel.Lore.when(g,key),BOLD,k.story-5,Color("ffcf74")))
	var shut: Button = g.button("Ho capito",g.close)
	shut.add_theme_font_size_override("font_size",k.answer)
	shut.custom_minimum_size.y = k.row
	list.add_child(shut)

func price_line(key: int) -> String:
	var price: int = int(g.duel.cost(key))
	return "   •   %d energia"%price if price else ""

func line(text: String,font: Font,pixels: int,tint: Color,middle:=false) -> Label:
	var words := Label.new()
	words.text = text
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if middle:
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.add_theme_font_override("font",font)
	words.add_theme_font_size_override("font_size",pixels)
	words.add_theme_color_override("font_color",tint)
	return words

# The same medallion as on the glass, so that it is recognised in the fight.
func paint_medal(medal: Control,key: int):
	var deck = g.deck
	var before: CanvasItem = deck.on
	deck.on = medal
	deck.round_plate(Vector2(52,52),46.,tint_of(key),.35,false)
	medal.draw_set_transform(Vector2(52,50),0.,Vector2.ONE*1.6)
	deck.symbol(key,tint_of(key).lightened(.12))
	medal.draw_set_transform(Vector2.ZERO)
	deck.on = before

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
