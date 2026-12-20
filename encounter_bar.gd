extends Control

const Combat = preload("res://combat_guide.gd")
var title := ""
var hint := ""
var hp := 0.0
var progress := 0.0
var danger := false

func update_target(game):
	visible = false
	danger = false
	if game.spirit or game.party:
		return
	var f = Combat.focus(game)
	if f:
		var z = f.key
		visible = true
		var maximum: int = game.Collector.HEALTH if f.collector else (game.Vesper.HEALTH if f.vesper else game.wave()[z])
		if f.underworld:
			maximum = game.descent.HEALTH[z]
		var name: String = game.descent.TITLES[z] if f.underworld else f.TITLES[z]
		title = "%s   %d/%d"%[name,game.remaining[z],maximum]
		hp = float(game.remaining[z])/maximum
		progress = 0
		hint = ""
		if f.wind>0:
			progress = 1-f.wind/f.duration
			danger = f.contains(game.hero.position)
			hint = "%s   %.1f s"%[f.cue() if danger else "Al sicuro",ceilf(f.wind*10)/10]
			if f.root>0:
				hint = "Bloccato %.1f s   •   %s"%[ceilf(f.root*10)/10,"Spostati" if danger else "Al sicuro"]
			elif f.perfect_window(game.hero.position) and game.dash<=0:
				hint = "Schivata perfetta • Ora"
	if visible:
		queue_redraw()

func _draw():
	var gold := Color("efca89")
	var ink := Color("101321ed")
	var accent := Color("ff8867") if danger else Color("7ceccc")
	var box := Rect2(0,0,414,57 if hint.is_empty() else 102)
	draw_rect(box,ink)
	draw_rect(box,gold,false,1)
	draw_string(ThemeDB.fallback_font,Vector2(0,29),title,HORIZONTAL_ALIGNMENT_CENTER,414,24,gold)
	draw_rect(Rect2(12,38,390,8),Color("4a2632"))
	draw_rect(Rect2(12,38,390*hp,8),Color("de5250"))
	if not hint.is_empty():
		draw_string(ThemeDB.fallback_font,Vector2(0,84),hint,HORIZONTAL_ALIGNMENT_CENTER,414,23,accent)
		draw_rect(Rect2(1,95,412*progress,6),accent)
