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

static func direction(stick: Vector2,yaw: float) -> Vector3:
	var axis := stick+Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	return Vector3(axis.x,0,axis.y).limit_length().rotated(Vector3.UP,yaw)

# Integrate the decelerating roll over each step, including the last
# partial frame. Preserve the 3.5 m reach independently of framerate.
static func roll_speed(left: float,dt: float) -> float:
	var a := clampf(left/ROLL,0.,1.)
	var b := clampf((left-dt)/ROLL,0.,1.)
	return 3.5*(a*a-b*b)/maxf(dt,.00001)
