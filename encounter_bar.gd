extends Control

const Combat = preload("res://combat_guide.gd")
var title := ""
var hint := ""
var hp := 0.0
var progress := 0.0
var danger := false
var can_parry := false
var trailing := 0.
var last_actor := 0
var chain := 0
var selected_title := ""
var selected_health := 0.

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
		var maximum: int = game.descent.HEALTH[id] if chosen.underworld else game.Collector.HEALTH if chosen.collector else (game.Vesper.HEALTH if chosen.vesper else game.wave()[id])
		var label: String = game.descent.TITLES[id] if chosen.underworld else chosen.TITLES[id]
		selected_title = ("AUTO" if game.battle_bar.auto else "FISSO")+"   %s   %.1f m"%[label,game.hero.position.distance_to(chosen.actor.position)]
		selected_health = clampf(float(game.remaining[id])/maximum,0.,1.)
		if not f or f.wind<=0:
			f = chosen
	if f:
		var z = f.key
		visible = true
		var maximum: int = game.descent.HEALTH[z] if f.underworld else game.Collector.HEALTH if f.collector else (game.Vesper.HEALTH if f.vesper else game.wave()[z])
		var name: String = game.descent.TITLES[z] if f.underworld else f.TITLES[z]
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
		if f.wind>0:
			progress = 1-f.wind/f.duration
			danger = f.contains(game.hero.position)
			hint = "%s   %.1f s"%[f.cue() if danger else "Al sicuro",ceilf(f.wind*10)/10]
			if f.root>0:
				hint = "Bloccato %.1f s   •   %s"%[ceilf(f.root*10)/10,"Spostati" if danger else "Al sicuro"]
			elif can_parry:
				hint = "Ora • V Para" + ("   /   L Schiva" if game.dash<=0 else "")
			elif f.perfect_window(game.hero.position) and game.dash<=0:
				hint = "Schivata perfetta • Ora"
		elif f.root>0:
			hint = "Stordito • J Risposta" if game.riposte>0 else "Bloccato • %.1f s"%f.root
		elif game.near(f.actor.position,game.melee_radius()):
			hint = "J • Colpo finale" if chain==2 else "In mischia • Tieni J"
		else:
			hint = "Avvicinati • %.1f m"%game.hero.position.distance_to(f.actor.position)
	if visible:
		queue_redraw()

func _process(dt):
	if visible and trailing>hp:
		trailing = move_toward(trailing,hp,dt*.63)
		queue_redraw()

func _draw():
	var gold := Color("efca89")
	if selected_title:
		draw_rect(Rect2(0,108,414,49),Color("101321ed"))
		draw_rect(Rect2(0,108,414,49),gold,false,1)
		draw_string(ThemeDB.fallback_font,Vector2(0,135),selected_title,HORIZONTAL_ALIGNMENT_CENTER,414,19,gold)
		draw_rect(Rect2(12,143,390*selected_health,6),Color("fa9b61"))
	var ink := Color("101321ed")
	var accent := Color("ff8867") if danger else Color("7ceccc")
	if can_parry:
		accent = Color("ffe587")
		ink = Color("473312f5")
	var box := Rect2(0,0,414,57 if hint.is_empty() else 102)
	draw_rect(box,ink)
	draw_rect(box,gold,false,1)
	draw_string(ThemeDB.fallback_font,Vector2(0,29),title,HORIZONTAL_ALIGNMENT_CENTER,414,24,gold)
	draw_rect(Rect2(12,38,390,8),Color("4a2632"))
	draw_rect(Rect2(12,38,390*trailing,8),Color("ffce79"))
	draw_rect(Rect2(12,38,390*hp,8),Color("de5250"))
	for i in 3:
		draw_rect(Rect2(12+131*i,51,128,4),gold if i<chain else Color("504643"))
	if not hint.is_empty():
		draw_string(ThemeDB.fallback_font,Vector2(0,84),hint,HORIZONTAL_ALIGNMENT_CENTER,414,23,accent)
		draw_rect(Rect2(1,95,412*progress,6),accent)
