extends RefCounted

# When a phone takes the graphics away from the page nothing can be drawn any
# more, but the game still runs: it saves, and the page opens again by itself,
# see LOST in scripts/public_web.py.
# What a browser calls back must stay alive.
static var call: JavaScriptObject

static func page() -> JavaScriptObject:
	return JavaScriptBridge.get_interface("veilLost") if OS.has_feature("web") else null

static func setup(g):
	var lost := page()
	if not lost:
		return
	call = JavaScriptBridge.create_callback(func(_none):
		if is_instance_valid(g):
			keep(g)
			lost.now = JSON.stringify(state(g)))
	lost.save = call

static func keep(g):
	g.reset_touch()
	if not g.party:
		g.save()

static func state(g) -> Dictionary:
	return {"at":[roundi(g.hero.position.x),roundi(g.hero.position.z)],"fight":g.duel.fighting,"step":g.quality.step,"memory":roundi(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.)}

# Whether the page has just opened again after a loss.
static func back() -> bool:
	var lost := page()
	return lost!=null and bool(lost.back)

# Whether it happened in the last week on this device.
static func lately() -> bool:
	var lost := page()
	return lost!=null and float(lost.days())<7.
