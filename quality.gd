extends Node

# Phones draw the world at a lower resolution than the interface and give up
# detail only while the picture stays slow. A computer, in the browser or
# with the installed game, follows the same rule from a list of its own, which starts from the full resolution.
# Shadows stay on: switching them off changes the effects themselves, which the
# phone would then prepare in the middle of the game. Only the fixed low choice
# does without them.
# Lines of 3D picture, shadow distance in metres, shadow map, share of grass,
# smoothing of edges, which costs little on the chips of phones.
const FINE := Viewport.MSAA_4X
const SOFT := Viewport.MSAA_2X
const STEPS := [[1000.,24.,2048,1.,SOFT],[800.,18.,1024,.7,FINE],[640.,14.,1024,.5,FINE],[520.,12.,512,.35,SOFT],[420.,10.,512,.2,Viewport.MSAA_DISABLED]]
# On a computer the edges are smoothed at every step: without it stairs show on
# everything. Shadows and grass go first, then some lines, and by itself the
# picture never goes under the 1080 of a common screen. The last row is only for
# those who choose the low one.
const DESK := [[INF,24.,2048,1.,FINE],[INF,24.,2048,1.,SOFT],[INF,14.,1024,.5,SOFT],[1080.,12.,1024,.35,SOFT],[640.,12.,512,.35,SOFT]]
var steps := STEPS
# The owner's choice in the diary: automatic, or one fixed step.
const NAMES := ["Automatica","Alta","Media","Bassa"]
const FIXED := [-1,0,2,4]
const FILE := "user://grafica.cfg"
var choice := 0
const SLOW := 1./42.
const SMOOTH := 1./56.
var g
var step := -1
# The best step the automatic choice may reach. Where the phone took the
# graphics away lately it stays on lighter pictures, which need less memory.
var best := 0
# The lightest one it may reach.
var last := STEPS.size()-1
var span := 0.
var times := PackedFloat32Array()
var calm := 0
# A step that proved too heavy is tried again only after a long smooth spell,
# and each failure doubles the wait.
var ceiling := 0
var patience := 12
# One slow reading may be a door or a loading page. Two in a row count.
var doubts := 0
# Where a descent began. When not even the lightest picture is faster, the
# picture is not what slows the game: a phone saving power shows thirty frames
# whatever is drawn. Then the better picture returns and stays for a while.
var base := -1
var origin := 0.
var capped := 0

func setup(game):
	g = game
	name = "Quality"
	set_process(false)
	g.add_child(self)
	var data := ConfigFile.new()
	if data.load(FILE)==OK:
		var kept = data.get_value("grafica","scelta",0)
		choice = kept if kept is int and kept in range(NAMES.size()) else 0
	var pocket: bool = OS.has_feature("web_ios") or OS.has_feature("web_android") or OS.has_feature("mobile") or g.Native.phone() or tablet()
	var installed: bool = g.Native.on()
	if (OS.has_feature("web") or installed) and not pocket:
		desk()
	if pocket and preload("res://rescue.gd").lately():
		best = 2
	if pocket or OS.has_feature("web") or installed:
		begin()

func desk():
	steps = DESK
	last = DESK.size()-2

# An iPad presents itself as a Mac, but no Mac has a glass to touch.
func tablet() -> bool:
	return OS.has_feature("web_macos") and bool(JavaScriptBridge.eval("navigator.maxTouchPoints>1",true))

func begin():
	if step<0:
		# A slow frame is not made slower by catching up with many steps.
		Engine.max_physics_steps_per_frame = 4
		get_viewport().size_changed.connect(func(): apply(step))
		settle()

func settle():
	apply(FIXED[choice] if choice else maxi(1,best))
	ceiling = 0
	patience = 12
	doubts = 0
	calm = 0
	base = -1
	capped = 0
	span = 0.
	times.clear()
	set_process(choice==0)

func cycle():
	choice = (choice+1)%NAMES.size()
	var data := ConfigFile.new()
	data.set_value("grafica","scelta",choice)
	data.save(FILE)
	if step<0:
		begin()
	else:
		settle()

func apply(next: int):
	step = next
	var set: Array = steps[step]
	var view := get_viewport()
	view.scaling_3d_scale = clampf(set[0]/maxf(1.,float(get_window().size.y)),.3,1.)
	view.msaa_3d = set[4]
	# The last colours always come after the scene, see mood.gd: at any
	# resolution the materials stay the same and nothing is prepared again.
	# The shade in corners is for computers at their best, the spill of light
	# goes away first on a phone, with the lightest pictures on a computer.
	g.land.mood.lean((0 if steps==DESK and step==0 else 1) if step<(3 if steps==DESK else 2) else 2)
	# Water repeats the land on a computer, the sky alone elsewhere.
	g.land.mirror.lean([.6,.45,0.,0.,0.][step] if steps==DESK else 0.)
	g.land.air.thin([1.,.8,.55,.3,.2][step])
	RenderingServer.directional_shadow_atlas_set_size(set[2],true)
	var moon: DirectionalLight3D = g.land.moon
	moon.shadow_enabled = choice!=3
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	moon.directional_shadow_max_distance = maxf(10.,set[1])
	for tuft: MultiMeshInstance3D in g.land.meadow:
		var multi := tuft.multimesh
		multi.visible_instance_count = ceili(multi.instance_count*set[3])

func _process(dt: float):
	# Loading, a hidden page or an open menu say nothing about the game.
	if dt>.4 or g.panel:
		span = 0.
		times.clear()
		return
	span += dt
	times.append(dt)
	if span<2.5:
		return
	# The usual frame, so that a single pause does not lower the picture.
	times.sort()
	judge(times[int(times.size()*.6)])
	span = 0.
	times.clear()

func judge(usual: float):
	if capped>0:
		capped -= 1
		return
	if usual>SLOW:
		calm = 0
		doubts += 1
		if doubts<2 and base<0:
			return
		doubts = 0
		if step<last:
			if base<0:
				base = step
				origin = usual
			if step<ceiling:
				patience = mini(patience*2,96)
			ceiling = step+1
			apply(step+1)
		elif base>=0:
			if usual>origin*.9:
				ceiling = 0
				capped = 24
				apply(base)
			base = -1
	else:
		doubts = 0
		base = -1
		calm = calm+1 if usual<SMOOTH else 0
		if step>best and calm>=(4 if step>ceiling else patience):
			calm = 0
			apply(step-1)
