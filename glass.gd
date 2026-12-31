extends Node

# The glass the menus are drawn on: what is free of notches and of the gesture
# bar, how large a letter must be to be read, and the whole screen on Android.
# As a node inside a page it draws that page again when the glass changes.
const Emblem = preload("res://emblem.gd")
const Native = preload("res://native.gd")
# A page may stand in columns from this width on.
const WIDE := 1180.
# The size of running text, and what the eye needs of it on a phone in CSS pixels.
const TEXT := 17.
const READ := 16.5
# A page of large things needs this width for letters of common size.
const ROOMY := 850.
# Room for the gesture bar of Android, which many browsers do not declare.
const BAR := 24.
const ASK := "(()=>{const d=document.createElement('div');d.style.cssText='position:fixed;visibility:hidden;padding:0 env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left)';document.body.appendChild(d);const s=getComputedStyle(d),a=/Android/.test(navigator.userAgent)&&!document.fullscreenElement&&!matchMedia('(display-mode: fullscreen)').matches;const r=[parseFloat(s.paddingLeft)||0,parseFloat(s.paddingRight)||0,Math.max(parseFloat(s.paddingBottom)||0,a?%d:0),innerHeight].join(',');d.remove();return r})()"%int(BAR)
# Tests put a phone here: left, right and bottom margins and height, in CSS pixels.
static var trial := PackedFloat64Array()
var again: Callable
var seen := Vector2.ZERO

static func ask() -> PackedFloat64Array:
	if trial:
		return trial
	if OS.has_feature("web"):
		var answer := str(JavaScriptBridge.eval(ASK,true)).split_floats(",")
		if answer.size()==4 and answer[3]>0.:
			return answer
	if Native.phone():
		# Apple says how many points make one of its own, the same a page reads.
		var dpi := roundi(DisplayServer.screen_get_scale()*160.) if OS.has_feature("ios") else DisplayServer.screen_get_dpi()
		return measure(DisplayServer.window_get_size(),DisplayServer.get_display_safe_area(),dpi)
	return PackedFloat64Array([0.,0.,0.,0.])

# The installed game on a phone: the same numbers from the points of the glass,
# which are 160 to the inch where a page says pixel.
static func measure(size: Vector2i,safe: Rect2i,dpi: int) -> PackedFloat64Array:
	var unit := maxf(dpi,120.)/160.
	if safe.size.x<=0 or safe.size.y<=0:
		safe = Rect2i(Vector2i.ZERO,size)
	return PackedFloat64Array([maxf(0.,safe.position.x)/unit,maxf(0.,size.x-safe.end.x)/unit,maxf(0.,size.y-safe.end.y)/unit,size.y/unit])

# The free part of the screen, in interface units.
static func room(g) -> Rect2:
	var size: Vector2 = g.hud.get_viewport().get_visible_rect().size
	var m := ask()
	var unit: float = size.y/m[3] if m[3]>0. else 0.
	var left := minf(m[0]*unit,120.)
	return Rect2(left,0,size.x-left-minf(m[1]*unit,120.),size.y-minf(m[2]*unit,60.))

# How much larger the letters must be here.
static func letters(g) -> float:
	var m := ask()
	if m[3]<=0.:
		return 1.
	return clampf(READ*g.hud.get_viewport().get_visible_rect().size.y/m[3]/TEXT,1.,1.7)

# The same for pages that fill the glass and show few things: larger everywhere.
static func bold(g) -> float:
	return clampf(letters(g),1.25,maxf(1.25,room(g).size.x/ROOMY))

static func wide(g) -> bool:
	return room(g).size.x>=WIDE or letters(g)>1.

# A phone in the hand, where the hero and the bag do not fit beside each other.
# A computer never is one, however low or wide its window.
static func pocket(g) -> bool:
	return g.skin.touch and wide(g) and (letters(g)>1. or OS.has_feature("mobile"))

# Draws the page again when the phone turns or the bar of the browser goes away.
static func watch(g,call: Callable):
	var w = new()
	w.again = call
	g.panel.add_child(w)

func _ready():
	seen = get_viewport().get_visible_rect().size
	get_viewport().size_changed.connect(changed)

func changed():
	var now := get_viewport().get_visible_rect().size
	if now!=seen and not is_queued_for_deletion():
		seen = now
		again.call_deferred()

# ------------------------------------------------------ the whole screen

# See FULL in scripts/public_web.py: null where there is no such thing.
static func page():
	if Native.screen:
		return Native.screen
	return JavaScriptBridge.get_interface("veilFull") if OS.has_feature("web") else null
