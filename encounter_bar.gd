extends Control

const TITLE = preload("res://assets/fonts/cinzel-latin-700-normal.woff2")
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
const Combat = preload("res://combat_guide.gd")
var title := ""
var hint := ""
var hp := 0.0
var progress := 0.0
var danger := false
var can_parry := false
var trailing := 0.
var drawn := []
var last_actor := 0
var chain := 0
var selected_title := ""
var selected_health := 0.

const Deck = preload("res://touch_deck.gd")
var thumbs := false

func update_target(game):
	visible = false
	danger = false
	can_parry = false
	selected_title = ""
	if game.spirit or game.party:
		return
	var f = Combat.focus(game)
	var chosen = game.battle_bar.current()
	if chosen:
		var id: int = chosen.key
		var maximum := full(game,chosen)
		var label := known(game,chosen)
		selected_title = ("AUTO" if game.battle_bar.auto else "FISSO")+"   %s   %.1f m"%[label,game.hero.position.distance_to(chosen.actor.position)]
		selected_health = clampf(float(game.remaining[id])/maximum,0.,1.)
		if not f or f.wind<=0:
			f = chosen
	if f:
		var z = f.key
		visible = true
		var maximum := full(game,f)
		var name := known(game,f)
		title = "%s   %d/%d"%[name,game.remaining[z],maximum]
		hp = clampf(float(game.remaining[z])/maximum,0.,1.)
		if last_actor!=f.actor.get_instance_id():
			last_actor = f.actor.get_instance_id()
			trailing = hp
		trailing = maxf(hp,trailing)
		chain = game.combo if game.chain_left>0 else 0
		can_parry = game.parry_target()==f
		progress = 0
		hint = ""
		thumbs = game.skin.arranged==1
		if f.wind>0:
			progress = 1-f.wind/f.duration
			danger = f.contains(game.hero.position)
			hint = "%s   %.1f s"%[f.cue() if danger else "Al sicuro",ceilf(f.wind*10)/10]
			if f.get("calling"):
				hint = f.cue()
			elif f.root>0:
				hint = "Bloccato %.1f s   •   %s"%[ceilf(f.root*10)/10,"Spostati" if danger else "Al sicuro"]
			elif can_parry:
				hint = "Ora • 3 Para" + ("   /   CTRL Schiva" if game.dash<=0 else "")
			elif f.perfect_window(game.hero.position) and game.dash<=0:
				hint = "Schivata perfetta • Ora"
		elif f.root>0:
			hint = "Stordito • 1 Risposta" if game.riposte>0 else "Bloccato • %.1f s"%f.root
		elif game.near(f.actor.position,game.melee_radius()):
			hint = "1 • Colpo finale" if chain==2 else ("In mischia • Tieni J" if game.skin.arranged!=0 else ("In mischia" if game.battle_bar.auto else "In mischia • Clic destro o 1"))
		else:
			hint = "Avvicinati • %.1f m"%game.hero.position.distance_to(f.actor.position)
	# Countdown and life bar move in small steps, not at every tick.
	var now := [visible,title,hint,hp,ceili(progress*40.),danger,can_parry,chain,selected_title,selected_health,ceili(trailing*120.)]
	if visible and now!=drawn:
		drawn = now
		queue_redraw()

func full(game,f) -> int:
	if f.key>=game.land.road.FIRST:
		return f.vital
	return game.descent.HEALTH[f.key] if f.underworld else game.Collector.HEALTH if f.collector else (game.Vesper.HEALTH if f.vesper else game.wave()[f.key])

func known(game,f) -> String:
	if f.key>=game.land.road.FIRST:
		return f.title
	return game.descent.TITLES[f.key] if f.underworld else f.TITLES[f.key]

func _process(dt):
	if visible and trailing>hp:
		trailing = move_toward(trailing,hp,dt*.63)

func _draw():
	var gold := Color("e3bd7c")
	var shade := Color(.02,.02,.03,.72)
	var clear := Color(shade,0.)
	var accent := Color("ff7b57") if danger else Color("b9d8cf")
	if can_parry:
		accent = Color("ffe587")
	var tall := 50. if hint.is_empty() else 86.
	for side in [0.,1.]:
		draw_polygon([Vector2(207,0),Vector2(414*side,0),Vector2(414*side,tall),Vector2(207,tall)],[shade,clear,clear,shade])
	letters(TITLE,Vector2(0,20),title,19,gold)
	# Iron frame, delayed damage and the life bar itself.
	draw_rect(Rect2(20,27,374,18),Color("050406"))
	draw_rect(Rect2(20,27,374,18),Color("7a6040"),false,1.)
	draw_rect(Rect2(23,30,368,12),Color("1f0d0f"))
	draw_rect(Rect2(23,30,368*trailing,12),Color("e9b45e"))
	var life := 368*hp
	draw_polygon([Vector2(23,30),Vector2(23+life,30),Vector2(23+life,42),Vector2(23,42)],[Color("d0352c"),Color("d0352c"),Color("6a100f"),Color("6a100f")])
	for side in [20.,394.]:
		draw_colored_polygon([Vector2(side-8,36),Vector2(side,26),Vector2(side+8,36),Vector2(side,46)],Color("7a6040"))
		draw_colored_polygon([Vector2(side-4,36),Vector2(side,31),Vector2(side+4,36),Vector2(side,41)],Color("1a1214"))
	for i in 3:
		var at := Vector2(187+20*i,52)
		draw_colored_polygon([at-Vector2(5,0),at-Vector2(0,5),at+Vector2(5,0),at+Vector2(0,5)],Color("ffcf74") if i<chain else Color("3a3029"))
	if not hint.is_empty():
		letters(BOLD,Vector2(0,75),Deck.plain(hint) if thumbs else hint,20,accent)
		if progress>0.:
			draw_rect(Rect2(107,82,200,5),Color("050406"))
			draw_rect(Rect2(107,82,200*progress,5),accent)
	if selected_title:
		letters(BOLD,Vector2(0,104),selected_title,16,Color("cbb48c"))

func letters(font: Font,at: Vector2,text: String,pixels: int,color: Color):
	draw_string_outline(font,at,text,HORIZONTAL_ALIGNMENT_CENTER,414,pixels,6,Color(0,0,0,.75))
	draw_string(font,at,text,HORIZONTAL_ALIGNMENT_CENTER,414,pixels,color)
