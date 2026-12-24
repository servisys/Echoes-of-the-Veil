extends Label

# A small readout for judging how the game runs on a phone, switched on in the
# diary or with "diagnosi" in the address. It costs nothing while it is off.
const BOLD = preload("res://assets/fonts/alegreya-latin-700-normal.woff2")
var g
var span := 0.
var frames := 0
var ticks := 0
var gaps := []
var worst := 0.

func setup(game):
	g = game
	name = "Gauge"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_font_override("font",BOLD)
	add_theme_font_size_override("font_size",16)
	add_theme_color_override("font_color",Color("d8ffe6"))
	add_theme_color_override("font_outline_color",Color.BLACK)
	add_theme_constant_override("outline_size",5)
	position = Vector2(150,150)
	z_index = 60
	g.hud.add_child(self)
	turn(OS.has_feature("web") and bool(JavaScriptBridge.eval("location.search.includes('diagnosi')",true)))

func turn(on: bool):
	visible = on
	set_process(on)
	set_physics_process(on)
	span = 0.
	frames = 0
	ticks = 0
	worst = 0.
	gaps.clear()
	text = "Diagnosi: misura in corso"

func _physics_process(_dt):
	ticks += 1

func _process(dt):
	span += dt
	frames += 1
	worst = maxf(worst,dt)
	if span<1.:
		return
	gaps.append(worst*1000.)
	if gaps.size()>10:
		gaps.pop_front()
	report()
	span = 0.
	frames = 0
	ticks = 0
	worst = 0.

func report():
	var q = g.quality
	var view := get_viewport()
	var lines := PackedStringArray()
	lines.append("%.0f FPS   •   pausa più lunga %.0f ms (ultimi 10 s: %.0f)"%[frames/span,worst*1000.,gaps.max()])
	lines.append("Qualità %s, gradino %d%s   •   3D a %.0f righe su %d, bordi %dx"%[q.NAMES[q.choice],q.step,", limite dello schermo" if q.capped>0 else "",view.scaling_3d_scale*get_window().size.y,get_window().size.y,1<<view.msaa_3d])
	lines.append("Gioco %.1f ms, passi %.1f per fotogramma   •   disegni %d, triangoli %dk"%[
		(Performance.get_monitor(Performance.TIME_PROCESS)+Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS))*1000.,float(ticks)/frames,
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)/1000.])
	lines.append("Memoria video %d MB   •   posizione %d, %d"%[Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.,g.hero.position.x,g.hero.position.z])
	if OS.has_feature("web"):
		lines.append(str(JavaScriptBridge.eval("window.veil?veil.report():''",true)))
	text = "\n".join(lines)
