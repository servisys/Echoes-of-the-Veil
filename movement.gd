extends RefCounted

const AIR := .72
const ROLL := .5
const RUN := 1.53
const CLEARANCE := .64

# Keep the world position at the feet for navigation and save files.
# Both combat and the animated rig sample this same ballistic arc.
static func height(left: float) -> float:
	var t := clampf(left/AIR,0.,1.)
	return 4.8*t*(1.-t)

static func over_ring(left: float) -> bool:
	return height(left)>CLEARANCE

const BACKPEDAL := .65

static func down(a: Key,b: Key) -> int:
	return int(Input.is_key_pressed(a) or Input.is_key_pressed(b))

# W and S walk along the heading, Q and E sidestep. A and D turn the
# character, unless the right mouse button is steering: then they sidestep too.
static func keys(steering: bool,push: bool) -> Vector2:
	var axis := Vector2(int(Input.is_key_pressed(KEY_E))-int(Input.is_key_pressed(KEY_Q)),down(KEY_S,KEY_DOWN)-down(KEY_W,KEY_UP))
	if steering:
		axis.x += down(KEY_D,KEY_RIGHT)-down(KEY_A,KEY_LEFT)
	if push:
		axis.y -= 1.
	return axis.clamp(-Vector2.ONE,Vector2.ONE)

static func direction(axis: Vector2,yaw: float) -> Vector3:
	return Vector3(axis.x,0,axis.y).limit_length().rotated(Vector3.UP,yaw)

# Integrate the decelerating roll over each step, including the last
# partial frame. Preserve the 3.5 m reach independently of framerate.
static func roll_speed(left: float,dt: float) -> float:
	var a := clampf(left/ROLL,0.,1.)
	var b := clampf((left-dt)/ROLL,0.,1.)
	return 3.5*(a*a-b*b)/maxf(dt,.00001)
