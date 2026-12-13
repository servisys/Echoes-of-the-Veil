extends Control

var title := ""
var hint := ""
var hp := 0.0
var progress := 0.0
var danger := false

func update_target(game):
	visible = false
	if game.spirit or game.party:
		return
	var score := 10.0
	for z in game.foes:
		var f = game.foes[z]
		var distance: float = game.hero.position.distance_to(f.actor.position)
		if f.wind>0:
			distance = f.wind+maxf(0,f.root)-(10 if f.contains(game.hero.position) else 5)
		if distance>=score:
			continue
		score = distance
		visible = true
		title = "%s     %d / %d"%[f.TITLES[z],game.remaining[z],game.wave()[z]]
		hp = float(game.remaining[z])/game.wave()[z]
		progress = 0
		hint = ""
		danger = false
		if f.wind>0:
			progress = 1-f.wind/f.duration
			danger = f.contains(game.hero.position)
			hint = "%s   %.1f s"%[f.cue() if danger else "Al sicuro",ceilf(f.wind*10)/10]
			if f.root>0:
				hint = "Bloccato %.1f s   •   %s"%[ceilf(f.root*10)/10,"Spostati" if danger else "Al sicuro"]
			elif f.perfect_window(game.hero.position) and game.dash<=0:
				hint = "Scatto perfetto • Ora"
	if visible:
		queue_redraw()

func _draw():
	var gold := Color("efca89")
	var ink := Color("101321ed")
	var accent := Color("ff8867") if danger else Color("7ceccc")
	var box := Rect2(0,0,350,48 if hint.is_empty() else 83)
	draw_rect(box,ink)
	draw_rect(box,gold,false,1)
	draw_string(ThemeDB.fallback_font,Vector2(0,23),title,HORIZONTAL_ALIGNMENT_CENTER,350,18,gold)
	draw_rect(Rect2(12,31,326,8),Color("4a2632"))
	draw_rect(Rect2(12,31,326*hp,8),Color("de5250"))
	if not hint.is_empty():
		draw_string(ThemeDB.fallback_font,Vector2(0,66),hint,HORIZONTAL_ALIGNMENT_CENTER,350,18,accent)
		draw_rect(Rect2(1,78,348*progress,4),accent)
