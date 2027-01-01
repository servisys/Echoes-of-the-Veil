extends "res://duel_hud.gd"

# What is seen of the tactical combat. The bars, the lists of effects and the
# pages are those of duel_hud.gd; here the target says whether what it is
# casting can be broken, how far it is and whom it looks at, the companions
# stand at the left with their life, and a second row holds the six abilities
# of the class.
const GREY := Color("a9a4a0")
const CELL := 48.
const ROW := 60.
# Orders, with their symbol.
const ORDERS := [["attacca","sword-cross"],["difendi","shield"],["segui","run-fast"],["tieni","lock"],["concentra","crosshairs"]]
var strip := Rect2()
var frames := []
var orders := []
# The companion under the mouse, -1 for none.
var over := -1
var second
# The bars of the target: a finger on them passes to the next enemy.
var head := Rect2()

func setup(game):
	super.setup(game)
	second = preload("res://war_bar.gd").new()
	second.setup(g)

# Few keys, few words: see war.gd, few(). What is said stands in one place.
func few() -> bool:
	return g.duel.few(g)

func _process(dt):
	super._process(dt)
	g.note.modulate.a = 0. if g.duel.close_up(g) or g.duel.neat(g) and g.duel.fighting else 1.

func chant(box: Rect2,f,wide: bool):
	if few():
		# What it is preparing, and how long is left. What to do is said below.
		bar(box,1.-f.wind/f.duration,GOLD if f.singing() and not f.firm else Color("ff6a3c"))
		if wide:
			letters(BOLD,Vector2(box.position.x,box.end.y-6),f.verse(),box.size.x,23,Color("fff3d8"))
		return
	if not f.weave and not f.singing():
		super.chant(box,f,wide)
		return
	var grave: bool = f.weave and f.plan_[g.duel.Rules.GRAVE]==1
	var tint := GREY if f.firm else (Color("ff8a2c") if grave else GOLD)
	bar(box,1.-f.wind/f.duration,tint)
	if f.firm:
		draw_texture_rect_region(Emblem.SHEET,Rect2(box.position+Vector2(-box.size.y-4.,-2),Vector2.ONE*(box.size.y+4.)),Emblem.piece("lock"),Color("e8dcc4"))
	if grave:
		draw_rect(box.grow(3.),Color(RED,.55+.45*sin(clock*9.)),false,2.)
	if not wide:
		return
	letters(BOLD,Vector2(box.position.x+10,box.end.y-6),f.verse(),box.size.x-20.,big(18,23),Color("fff3d8"),HORIZONTAL_ALIGNMENT_LEFT)
	letters(BOLD,Vector2(box.position.x+10,box.end.y-6),"%.1f"%f.wind,box.size.x-20.,big(18,23),Color("fff3d8"),HORIZONTAL_ALIGNMENT_RIGHT)
	var advice: String = f.plan_[g.duel.Rules.CURE] if f.weave else "Interrompi"
	if f.weave and f.on>0 and f.on<=g.duel.band().size():
		advice = "Verso "+g.duel.band()[f.on-1].name_
	elif not f.firm and g.parry_wait>0.:
		advice = "Interrompi torna fra %d s"%ceili(g.parry_wait)
	letters(BOLD,Vector2(box.position.x,box.end.y+big(23,29)),advice,box.size.x,big(20,27),tint.lightened(.3))

func crown(f):
	var d = g.duel
	var left := (size.x-WIDE)*.5
	var middle := size.x*.5
	head = Rect2(left,0,WIDE,100. if f.wind>0. else 62.)
	var shade := Color(.02,.02,.03,.7)
	var list: Array = auras.on_foe(f,true)
	var goal := float(big(130,138)) if f.wind>0. else 76.
	ledge = goal if list.is_empty() or goal>ledge else move_toward(ledge,goal,get_process_delta_time()*420.)
	if few():
		target(f,left,middle,shade)
		return
	var tall := 132. if f.wind>0. else 74.
	if list:
		tall = maxf(tall,ledge+66.)
	for side in [-1.,1.]:
		Rounds.fade(self,Rect2(middle-(WIDE*.62 if side<0. else 0.),0,WIDE*.62,tall),shade,side>0.)
	letters(TITLE,Vector2(left,22),g.encounter.known(g,f),WIDE,big(19,23),Color("e3bd7c"))
	var life: float = float(g.remaining[f.key])/g.encounter.full(g,f)
	var bossy: bool = d.Rules.tier(g,f)==d.Rules.BOSS
	bar(Rect2(left+20,31,WIDE-40,17),life,Color("d0352c") if not bossy else Color("b0283c"))
	letters(BOLD,Vector2(left,47),"%d%%"%ceili(life*100.),WIDE,big(15,19),Color("ffeede"))
	var rank: int = g.Ranks.shown(g,f)
	if rank:
		letters(BOLD,Vector2(left+26,47),"Liv. %d"%rank,WIDE-52,big(15,19),g.Ranks.tint(g,rank),HORIZONTAL_ALIGNMENT_RIGHT)
	var gap: float = maxf(0.,f.actor.position.distance_to(g.hero.position)-.6)
	var here: bool = gap<=d.reach(g,f)+.2
	var hid: bool = not d.sight(g,g.hero.position,f.actor.position)
	letters(BOLD,Vector2(left+26,47),"nascosto" if hid else "%d m"%roundi(gap),WIDE-52,big(15,19),Color("ffeede") if here and not hid else Color("ff8a70"),HORIZONTAL_ALIGNMENT_LEFT)
	# Whom it looks at, and how close the hero is to being the one.
	var word := ""
	var tint := Color("c8bba4")
	if d.engaged(g,f):
		var who: int = d.Rules.quarry(g,f)
		var worry: int = d.Rules.worry(g,f)
		word = "Guarda te" if who==0 else "Guarda "+d.band()[who-1].name_
		tint = Color("ff8a70") if who==0 and d.band() and d.role(g).role!="Tank" else (Color("ffd070") if worry==1 else Color("a8e0a0"))
		if worry==1:
			word += " • sta per notarti"
	if f.gifts:
		word = g.Ranks.names(f)+(" • " if word else "")+word
	var mark: Array = d.heart.brand(f) if d.heart else []
	if mark:
		# What this class alone sees on an enemy.
		var line := Rect2(left+20,50,WIDE-40,5)
		draw_rect(line.grow(1.),INK)
		draw_rect(Rect2(line.position,Vector2(line.size.x*clampf(mark[0],0.,1.),5)),Color(mark[1]))
		if mark[2]:
			word = mark[2]+(" • " if word else "")+word
	if word:
		letters(BOLD,Vector2(left,68 if mark else 66),word,WIDE,big(14,18),tint)
	if list:
		ailments(list,middle)
	if f.wind>0.:
		chant(Rect2(left+40,74,WIDE-80,26),f,true)

# The chosen enemy: name, life, what the class does to it, what it prepares.
func target(f,left: float,middle: float,shade: Color):
	var d = g.duel
	for side in [-1.,1.]:
		Rounds.fade(self,Rect2(middle-(WIDE*.62 if side<0. else 0.),0,WIDE*.62,104. if f.wind>0. else 68.),shade,side>0.)
	letters(TITLE,Vector2(left,24),g.encounter.known(g,f),WIDE,24,Color("f0cf90"))
	bar(Rect2(left+20,32,WIDE-40,18),float(g.remaining[f.key])/g.encounter.full(g,f),Color("d0352c"))
	var mark: Array = d.heart.brand(f) if d.heart else []
	if mark and d.path_of(g)=="guerriero":
		bar(Rect2(left+20,55,WIDE-40,14),mark[0],Color(mark[1]))
		letters(BOLD,Vector2(left,68),mark[2].capitalize() if d.heart.broken.has(f.key) else "Equilibrio",WIDE,17,Color("fff3d8"))
	if f.wind>0.:
		chant(Rect2(left+40,74,WIDE-80,26),f,true)

# One sign and one name over every head, and its life. The chosen one is gold.
func sign_(f):
	var top: Vector3 = f.actor.global_position+Vector3.UP*2.25*f.actor.scale.y
	if not f.actor.visible or not g.near(f.actor.position,26.) or not g.camera.is_position_in_frustum(top):
		return
	var chosen: bool = f==g.battle_bar.current()
	var at: Vector2 = g.camera.unproject_position(top)
	# The bars of the chosen one and the keys of the thumb keep their places.
	at.y = maxf(at.y,148.)
	var tint := Color("ffd873") if chosen else Color("efe3cb")
	var wide := BOLD.get_string_size(f.title,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
	at.y += settle(Rect2(at.x-wide*.5-20.,at.y-24.,wide+40.,38.),120.)
	var x := at.x-wide*.5
	if f.duty:
		var row: Array = g.duel.Tactics.DUTY[f.duty]
		draw_texture_rect_region(Emblem.SHEET,Rect2(x-28.,at.y-23.,26.,26.),Emblem.piece(row[1]),Color(row[2]))
	letters(BOLD,Vector2(x,at.y-2.),f.title,-1,22,tint,HORIZONTAL_ALIGNMENT_LEFT)
	if g.duel.engaged(g,f) and not chosen:
		bar(Rect2(at.x-46.,at.y+5.,92.,8.),float(g.remaining[f.key])/g.encounter.full(g,f),Color("c23a30"))
	if f.wind>0. and f.singing() and not f.firm and f.weave in g.duel.WORTH:
		bar(Rect2(at.x-60.,at.y+19.,120.,12.),1.-f.wind/f.duration,GOLD)
	if g.duel.reason.begins_with("Tocca il ") and f.duty==g.duel.Tactics.HEAL and not chosen:
		var low: float = at.y-34.-5.*absf(sin(clock*5.))
		draw_colored_polygon(PackedVector2Array([Vector2(at.x-15.,low-20.),Vector2(at.x+15.,low-20.),Vector2(at.x,low)]),GOLD)

func duties(chosen):
	if not few():
		super.duties(chosen)
		return
	for f in g.foes.values():
		sign_(f)

# Words in the air only for what decides the fight.
const LOUD := ["Interrotto","Sbilanciato!"]
func float_text(actor: Node3D,text: String,tint: Color):
	if not few() or text in LOUD:
		super.float_text(actor,text,tint)

func boons():
	if not g.duel.close_up(g):
		super.boons()

func plate(f):
	if few():
		return
	super.plate(f)
	if f.wind>0. or not g.duel.band() or not f.actor.visible:
		return

# The companions, with the orders under them.
func company():
	pass

func squire(_mate):
	pass

func party_frames():
	frames.clear()
	orders.clear()
	var d = g.duel
	if g.raid.on():
		super.company()
		return
	if d.squad.is_empty():
		return
	var phone: bool = g.skin.arranged==1
	var at := Vector2(18.+(g.deck.margin.x if phone else 0.),150. if phone else 150.)
	var wide := 200. if phone else 180.
	var step := 50. if phone else 44.
	for i in range(0,d.squad.size()+1):
		var m = null if i==0 else d.squad[i-1]
		var box := Rect2(at,Vector2(wide,step-6.))
		frames.append([box,i])
		draw_rect(box,Color(.03,.03,.04,.62))
		if d.friend_==i:
			draw_rect(box,GOLD,false,2.)
		var tint: Color = Color("ffe0a0") if i==0 else Color(m.TINTS[m.role])
		draw_rect(Rect2(at,Vector2(4,box.size.y)),tint)
		var life: float = g.health/100. if i==0 else m.life/m.FULL
		var name_: String = "Tu" if i==0 else m.name_+(" • a terra" if m.down() else "")
		letters(BOLD,at+Vector2(10,big(15,19)),name_,wide-14.,big(15,19),tint.lightened(.35) if life>0. else RED,HORIZONTAL_ALIGNMENT_LEFT)
		var line := Rect2(at+Vector2(10,big(20,25)),Vector2(wide-18.,10))
		bar(line,life,Color("5fcf7a") if life>.4 else Color("ffb13c").lerp(RED,.5+.5*sin(clock*7.)))
		if i and m.role==m.HEALER:
			draw_rect(Rect2(line.position+Vector2(0,12),Vector2(line.size.x*m.mana/m.MANA,3)),Color("4a90ff"))
		if i and m.cursed>0.:
			draw_texture_rect_region(Emblem.SHEET,Rect2(at+Vector2(wide-26,2),Vector2(20,20)),Emblem.piece("eye"),Color("b07aff"))
		# Who is being looked at by somebody has a red edge.
		if g.foes.values().any(func(f): return d.engaged(g,f) and d.Rules.quarry(g,f)==i):
			draw_rect(Rect2(at+Vector2(wide-3.,0),Vector2(3,box.size.y)),RED)
		at.y += step
	var side := 40. if phone else 32.
	for i in ORDERS.size():
		var box := Rect2(at+Vector2(i*(side+4.),2.),Vector2(side,side))
		orders.append([box,ORDERS[i][0]])
		var on_: bool = d.order_==ORDERS[i][0]
		draw_rect(box,Color("2a2018e0") if not on_ else Color("6b4a22f0"))
		draw_rect(box,GOLD if on_ else IRON,false,1.5)
		draw_texture_rect_region(Emblem.SHEET,box.grow(-5.),Emblem.piece(ORDERS[i][1]),Color("ffe6b4") if on_ else Color("b8a888"))
	letters(BOLD,at+Vector2(0,side+big(18,22)),d.ORDER_NAMES[d.order_],wide,big(14,18),Color("d8c8a4"),HORIZONTAL_ALIGNMENT_LEFT)
	d.below = at.y+side+big(30,36)

# A finger or the mouse on a companion or on an order.
func touched(point: Vector2,finger:=false) -> bool:
	if not visible or g.panel:
		return false
	var key: int = second.under(point,finger)
	if key:
		g.action(key)
		return true
	if finger and g.skin.arranged==1 and head.has_point(point):
		g.battle_bar.cycle()
		return true
	for o in orders:
		if o[0].grow(3.).has_point(point):
			g.duel.command(g,o[1])
			return true
	for f in frames:
		if f[0].has_point(point):
			g.duel.friend_ = -1 if g.duel.friend_==f[1] else f[1]
			return true
	return false

func _draw():
	if not g:
		return
	g.duel.below = 0.
	head = Rect2()
	# First, so that what stands on the hero finds its place below them.
	party_frames()
	super._draw()
	over = -1
	if g.skin.arranged==0:
		var mouse := get_global_mouse_position()
		for f in frames:
			if f[0].has_point(mouse):
				over = f[1]

func own():
	var d = g.duel
	var phone: bool = g.skin.arranged==1
	var wide := width()
	var tall := 16. if phone else 13.
	var thin := 14. if phone else 11.
	var up: float = 66. if phone else g.battle_bar.TALL+70.+(ROW if second.visible else 0.)
	var at := Vector2((size.x-wide)*.5-(40. if phone else 0.),size.y-up)
	var room := soul(at,wide)
	counsel(at-Vector2(0,room),wide)
	bar(Rect2(at,Vector2(wide,tall)),g.skin.shown_life,Color("d0352c"))
	if d.shell>=1.:
		draw_rect(Rect2(at,Vector2(wide*minf(1.,d.shell/100.),tall)),Color(.85,.93,1.,.6))
	letters(BOLD,at+Vector2(0,tall-2.),"%d"%g.health+("  +%d"%int(d.shell) if d.shell>=1. else ""),wide,big(14,19),Color("ffeede"))
	at.y += tall+(6. if phone else 5.)
	var plan: Array = d.res(g)
	var tint := Color(plan[2])
	bar(Rect2(at,Vector2(wide,thin)),d.amount(g)/d.brim(g),tint)
	# Where the great blow becomes possible.
	var need: float = d.cost(KEY_K)
	if need>0. and not few():
		var x: float = wide*need/d.brim(g)
		draw_line(at+Vector2(x,0),at+Vector2(x,thin),Color(1,1,1,.75),2.)
	letters(BOLD,at+Vector2(6,thin-1.),plan[0],wide-12.,big(12,16),Color(1,1,1,.85),HORIZONTAL_ALIGNMENT_LEFT)
	letters(BOLD,at+Vector2(6,thin-1.),"%d"%int(d.amount(g)),wide-12.,big(13,18),Color("fff6df"),HORIZONTAL_ALIGNMENT_RIGHT)
	if d.fighting and not few():
		var part: float = 1.-d.swing/d.rhythm(g)
		draw_rect(Rect2(at+Vector2(0,thin+4.),Vector2(wide*clampf(part,0.,1.),3)),Color("e9dcc0"))

# The mechanic of the class (hearts/), over the life: how tall it is.
func soul(at: Vector2,wide: float) -> float:
	var heart = g.duel.heart
	if not heart or not g.craft.active:
		return 0.
	var phone: bool = g.skin.arranged==1
	var rows: Array = heart.panel()
	var y := at.y-8.
	for i in range(rows.size()-1,-1,-1):
		var w: Dictionary = rows[i]
		match w.kind:
			"words":
				letters(BOLD,Vector2(at.x-60,y),w.words,wide+120.,big(16,21),Color(w.tint))
				y -= float(big(19,25))
			"bar":
				var box := Rect2(Vector2(at.x,y-big(11,15)),Vector2(wide,big(11,15)))
				bar(box,w.part,Color(w.tint))
				for z in w.zones:
					# From where to where, and in which colour.
					draw_rect(Rect2(box.position+Vector2(wide*z[0],0),Vector2(wide*(z[1]-z[0]),box.size.y)),Color(Color(z[2]),.45))
				draw_rect(Rect2(box.position+Vector2(wide*clampf(w.part,0.,1.)-1.,-2),Vector2(2,box.size.y+4.)),Color.WHITE)
				letters(BOLD,Vector2(at.x+6,box.end.y-1.),w.name,wide-12.,big(12,16),Color(1,1,1,.9),HORIZONTAL_ALIGNMENT_LEFT)
				letters(BOLD,Vector2(at.x+6,box.end.y-1.),w.words,wide-12.,big(12,16),Color("fff6df"),HORIZONTAL_ALIGNMENT_RIGHT)
				y -= box.size.y+8.
			"dots":
				var side := float(big(7,9))
				var long: float = w.top*side*2.8
				var from := at.x+(wide-long)*.5+side*1.4
				letters(BOLD,Vector2(at.x-150,y),w.name,from-at.x+140.,big(14,18),Color(w.tint),HORIZONTAL_ALIGNMENT_RIGHT)
				for n in w.top:
					var where := Vector2(from+n*side*2.8,y-side*.7)
					diamond(where,side,INK)
					diamond(where,side-2.,Color(w.tint) if n<floori(w.n) else Color("3a3029"))
				y -= side*2.+8.
			"slots":
				var side := float(big(30,36))
				var step := side+float(big(8,8))
				var from: float = at.x+(wide-step*w.list.size()+step-side)*.5
				for n in w.list.size():
					var s: Array = w.list[n]
					var box := Rect2(Vector2(from+n*step,y-side-big(9,12)),Vector2(side,side))
					var tint := Color(s[1])
					draw_rect(box.grow(1.),INK)
					draw_rect(box,Color(tint,.34 if s[4] else .16))
					if s[0]:
						draw_texture_rect_region(Emblem.SHEET,box.grow(-3.),Emblem.piece(s[0]),tint.lightened(.25) if s[4] else tint.darkened(.35))
					if s[3]<1.:
						draw_rect(Rect2(box.position,Vector2(side,side*(1.-clampf(s[3],0.,1.)))),Color(0,0,0,.55))
					Rounds.frame(self,box,Color("ffe39a") if s[4] else Color(tint,.7),2.5 if s[4] else 1.2)
					if s[2]:
						letters(BOLD,Vector2(box.position.x-14,box.end.y+big(10,13)),s[2],side+28.,big(12,16),Color("fff0d0"))
				if w.name:
					letters(BOLD,Vector2(from-210.,y-side*.4),w.name,200.,big(14,18),Color("d8c8a4"),HORIZONTAL_ALIGNMENT_RIGHT)
				y -= side+float(big(18,22))
	return at.y-8.-y if rows else 0.

func counsel(at: Vector2,wide: float):
	var d = g.duel
	if not d.casting.is_empty():
		var part: float = d.casting.left/d.casting.time
		if not d.casting.get("channel",false):
			part = 1.-part
		var tint := tint_of(d.casting.key)
		var box := Rect2(at+Vector2(0,-36),Vector2(wide,24))
		bar(box,part,tint)
		letters(BOLD,at+Vector2(10,-17),d.Lore.title(g,d.casting.key),wide-20.,big(17,21),Color("fff3d8"),HORIZONTAL_ALIGNMENT_LEFT)
		letters(BOLD,at+Vector2(10,-17),"%.1f"%maxf(0.,d.casting.left),wide-20.,big(17,21),Color("fff3d8"),HORIZONTAL_ALIGNMENT_RIGHT)
		return
	if few():
		# One sentence at a time: why a key did not answer, or what to do now.
		var words: String = d.refused_ if d.refused_wait>0. else ("%s: %s"%[d.short(g,d.advised),d.reason] if d.advised else d.reason)
		if not words and d.bench and not d.fighting: words = "Va’ verso i nemici"
		if words:
			var pixels := 30
			while pixels>19 and BOLD.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x>wide+230.:
				pixels -= 1
			letters(BOLD,at+Vector2(-115,-14),words,wide+230.,pixels,Color("ff9a86") if d.refused_wait>0. else (tint_of(d.advised).lightened(.4) if d.advised else Color("fff0d0")))
		return
	if d.gcd>.05:
		draw_rect(Rect2(at+Vector2(0,-6),Vector2(wide*d.gcd/d.PAUSE,3)),Color(1,1,1,.55))
	super.counsel(at,wide)

func tint_of(key: int) -> Color:
	if g.duel.BAR.has(key):
		return Color(g.duel.row(g,key)[g.duel.Kits.TINT]) if g.craft.active else Color("cbbfa8")
	return super.tint_of(key)

func price_words(key: int) -> String:
	var d = g.duel
	var parts := []
	if d.cost(key)>0.:
		parts.append("%d %s"%[ceili(d.cost(key)),d.res(g)[0]])
	if d.pips(g,key)>0.:
		parts.append("%d %s"%[int(d.pips(g,key)),g.craft.c.trade.data().pool.name])
	if key in d.BAR:
		var r: Array = d.row(g,key)
		if r[d.Kits.CAST]>0.:
			parts.append("%.1f s di lancio"%r[d.Kits.CAST])
		if r[d.Kits.MORE].has("channel"):
			parts.append("%d s da mantenere"%int(r[d.Kits.MORE].channel))
		if r[d.Kits.REST]>0.:
			parts.append("ricarica %d s"%int(r[d.Kits.REST]))
	return "   •   "+", ".join(parts) if parts else ""

func price_line(key: int) -> String:
	g.duel.price(g)
	return price_words(key)

func paint_medal(medal: Control,key: int):
	if not g.duel.BAR.has(key):
		super.paint_medal(medal,key)
		return
	var deck = g.deck
	var before: CanvasItem = deck.on
	deck.on = medal
	deck.round_plate(Vector2(52,52),46.,tint_of(key),.35,false)
	medal.draw_texture_rect_region(Emblem.SHEET,Rect2(Vector2(26,24),Vector2(52,52)),Emblem.piece(g.duel.row(g,key)[g.duel.Kits.ICON]),tint_of(key).lightened(.12))
	deck.on = before
