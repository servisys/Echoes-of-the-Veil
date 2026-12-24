extends Node

# Phones draw the world at a lower resolution than the interface and give up
# detail only while the picture stays slow. Desktop keeps the full picture.
# Shadows stay on: switching them off changes the effects themselves, which the
# phone would then prepare in the middle of the game. Only the fixed low choice
# does without them.
# Lines of 3D picture, shadow distance in metres, shadow map, share of grass.
const STEPS := [[860.,24.,2048,1.],[700.,18.,1024,.7],[580.,14.,1024,.5],[480.,12.,512,.35],[400.,10.,512,.2]]
# The owner's choice in the diary: automatic, or one fixed step.
const NAMES := ["Automatica","Alta","Media","Bassa"]
const FIXED := [-1,0,2,4]
const FILE := "user://grafica.cfg"
var choice := 0
const SLOW := 1./42.
const SMOOTH := 1./56.
var g
var step := -1
var span := 0.
var frames := 0
var calm := 0
# A step that proved too heavy is not tried again.
var ceiling := 0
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
	if OS.has_feature("web_ios") or OS.has_feature("web_android") or OS.has_feature("mobile"):
		begin()

func begin():
	if step<0:
		# A slow frame is not made slower by catching up with many steps.
		Engine.max_physics_steps_per_frame = 4
		get_viewport().size_changed.connect(func(): apply(step))
		settle()

func settle():
	apply(FIXED[choice] if choice else 1)
	ceiling = 0
	base = -1
	capped = 0
	span = 0.
	frames = 0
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
	var set: Array = STEPS[step]
	var view := get_viewport()
	view.scaling_3d_scale = clampf(set[0]/maxf(1.,float(get_window().size.y)),.3,1.)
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
		frames = 0
		return
	span += dt
	frames += 1
	if span<2.5:
		return
	judge(span/frames)
	span = 0.
	frames = 0

func judge(mean: float):
	if capped>0:
		capped -= 1
		return
	if mean>SLOW:
		calm = 0
		if step<STEPS.size()-1:
			if base<0:
				base = step
				origin = mean
			ceiling = step+1
			apply(step+1)
		elif base>=0:
			if mean>origin*.9:
				ceiling = 0
				capped = 24
				apply(base)
			base = -1
	else:
		base = -1
		if mean<SMOOTH:
			calm += 1
			if calm>=6 and step>ceiling:
				calm = 0
				apply(step-1)
		else:
			calm = 0
