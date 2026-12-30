extends SkeletonModifier3D

# How a people stands and walks. The clips are the same for all: what is added
# here after them bends the back, brings the head forward, opens arms and legs,
# and makes the trunk go with the step. Nothing is written in the clips, and
# arms raised for a blow are left alone.
# stoop: the back. head: how far the head goes forward, the eyes stay level.
# arms, legs: how much they are held away. sway: the trunk over the step.
# elbow: how much the forearms stay bent. hang: the arms come forward, out of
# the way of a bent back. knees: how much they stay bent, the feet do not move.
const RACE := {
	1:{"stoop":-.07,"head":-.05,"arms":.02,"legs":-.02,"sway":.15,"elbow":.04},
	2:{"stoop":.05,"head":.05,"arms":.20,"legs":.10,"sway":1.2,"elbow":.16},
	3:{"stoop":.24,"head":.20,"arms":.12,"legs":.04,"sway":.5,"elbow":.14,"hang":.28,"knees":.26},
	4:{"stoop":.17,"head":.24,"arms":.02,"legs":-.012,"sway":.7,"elbow":.02,"hang":.14},
	5:{"stoop":.22,"head":.16,"arms":.21,"legs":.08,"sway":.75,"elbow":.16},
	6:{"stoop":.34,"head":.30,"arms":.15,"legs":.07,"sway":.8,"elbow":.26,"hang":.42,"knees":.42},
	7:{"stoop":-.03,"head":.0,"arms":.09,"legs":.03,"sway":.9,"elbow":.10},
	8:{"stoop":.30,"head":.22,"arms":.24,"legs":.085,"sway":.9,"elbow":.18},
	9:{"stoop":-.05,"head":-.05,"arms":.04,"legs":-.012,"sway":.30,"elbow":.05},
	10:{"stoop":.14,"head":.10,"arms":.15,"legs":.055,"sway":.55,"elbow":.12},
	11:{"stoop":.52,"head":.36,"arms":.12,"legs":.10,"sway":1.3,"elbow":.10,"hang":.62,"knees":.34}}
# A woman carries less of it.
const WOMAN := .6
var way := {}
var bones := {}
var firm := 1.
# In the saddle hands and feet have places of their own.
var seated := false

static func give(look: Node3D,origin: int,woman: bool):
	var layer: SkeletonModifier3D = look.skeleton.get_node_or_null("Posture")
	if not RACE.has(origin):
		if layer:
			layer.active = false
		return
	if not layer:
		layer = new()
		layer.name = "Posture"
		look.skeleton.add_child(layer)
	layer.active = true
	layer.way = RACE[origin]
	layer.firm = WOMAN if woman else 1.

static func seat(look: Node3D,yes: bool):
	var layer = look.skeleton.get_node_or_null("Posture")
	if layer:
		layer.seated = yes

# Where a bone is once the stance is added: the skeleton itself only tells the
# place it has in the clip.
static func place(s: Skeleton3D,bone: int) -> Transform3D:
	var layer = s.get_node_or_null("Posture")
	if not layer or not layer.active or layer.seated:
		return s.get_bone_global_pose(bone)
	var before := []
	for i in s.get_bone_count():
		before.append(s.get_bone_pose_rotation(i))
	var hips := s.find_bone("pelvis")
	var high := s.get_bone_pose_position(hips)
	layer.bend(s)
	var found := s.get_bone_global_pose(bone)
	s.set_bone_pose_position(hips,high)
	for i in before.size():
		s.set_bone_pose_rotation(i,before[i])
	return found

func _process_modification_with_delta(_dt: float):
	var s := get_skeleton()
	if s and way and not seated:
		bend(s)

func bend(s: Skeleton3D):
	if bones.is_empty():
		for id in ["root","pelvis","calf_l","calf_r","spine_01","spine_02","spine_03","neck_01","Head","upperarm_l","upperarm_r","lowerarm_l","lowerarm_r","hand_l","hand_r","thigh_l","thigh_r","foot_l","foot_r"]:
			bones[id] = s.find_bone(id)
	var x := Vector3.RIGHT
	var z := Vector3.BACK
	# Lying, rolling or falling there is no stance to keep.
	var up := clampf(s.get_bone_global_pose(bones.spine_03).basis.orthonormalized().y.dot(Vector3.UP)*2.-.9,0.,1.)*firm
	if up<=0.:
		return
	var lift := clampf(s.get_bone_global_pose(bones.foot_l).origin.y-s.get_bone_global_pose(bones.foot_r).origin.y,-.2,.2)
	var knees: float = way.get("knees",0.)*up
	if knees>0.:
		var leg := s.get_bone_rest(bones.calf_l).origin.length()+s.get_bone_rest(bones.foot_l).origin.length()
		s.set_bone_pose_position(bones.pelvis,s.get_bone_pose_position(bones.pelvis)+s.get_bone_global_pose(bones.root).basis.inverse()*Vector3(0,-leg*(1.-cos(knees)),0))
	for id in ["spine_01","spine_02","spine_03"]:
		turn(s,bones[id],Basis(x,way.stoop*up/3.)*Basis(z,lift*way.sway*up/3.))
	turn(s,bones.neck_01,Basis(x,way.head*up)*Basis(z,-lift*way.sway*up*.5))
	turn(s,bones.Head,Basis(x,-(way.head+way.stoop)*up)*Basis(z,-lift*way.sway*up*.5))
	for side in [["_l",1.],["_r",-1.]]:
		var arm: int = bones["upperarm"+side[0]]
		var fore: int = bones["lowerarm"+side[0]]
		var down: Vector3 = (s.get_bone_global_pose(fore).origin-s.get_bone_global_pose(arm).origin).normalized()
		var hangs := clampf(-down.y*1.6-.5,0.,1.)*up
		turn(s,arm,Basis(z,side[1]*way.arms*hangs)*Basis(x,-way.get("hang",0.)*hangs))
		turn(s,fore,Basis(z,-side[1]*way.elbow*hangs))
		turn(s,bones["thigh"+side[0]],Basis(z,side[1]*way.legs*up)*Basis(x,-knees))
		if knees>0.:
			turn(s,bones["calf"+side[0]],Basis(x,knees*2.))
		turn(s,bones["foot"+side[0]],Basis(z,-side[1]*way.legs*up)*Basis(x,-knees))

func turn(s: Skeleton3D,bone: int,by: Basis):
	var above := s.get_bone_global_pose(s.get_bone_parent(bone)).basis.orthonormalized()
	var pose := s.get_bone_global_pose(bone).basis.orthonormalized()
	s.set_bone_pose_rotation(bone,(above.inverse()*by*pose).get_rotation_quaternion())
