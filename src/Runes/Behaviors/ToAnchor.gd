class_name ToAnchor extends SpellModifier

## While the spell is active and away from its anchor: turns the spell's front
## toward the anchor by the shortest rotation, at up to turn_speed, and speeds
## the spell up along its front, at up to acceleration, while its velocity
## toward the front is below speed. Velocity toward the front is also held
## under an approach cap that shrinks as the anchor nears, and any part above
## it is taken off. Velocity in other directions and any other spin are left as
## they are. Once the spell touches the anchor, it sets the
## spell's velocity to zero, removes its own turning speed from the spell's
## spin, and does nothing more.

## Parameters
## Target speed along the front, in units per second.
var speed: float
## Fastest speed-up, in units per second squared.
var acceleration: float
## Fastest turn, in radians per second.
var turn_speed: float

## Approach cap on velocity toward the front: APPROACH_SPEED at
## APPROACH_DISTANCE, scaled by (distance / APPROACH_DISTANCE) ^ APPROACH_EXPONENT.
## That gives 4 at 0.5 m, 10 at 1 m, 25 at 2 m, 84 at 5 m and 210 at 10 m:
## no cap far away, falling smoothly toward 0 at the anchor without reaching it.
const APPROACH_SPEED := 10.0
const APPROACH_DISTANCE := 1.0
const APPROACH_EXPONENT := 1.3219281  # log(0.4) / log(0.5): the cap is 4 at 0.5 m

## State
## The turning angular velocity this behavior added on the last tick.
var _last_turn := Vector3.ZERO
var _reached := false

func _init(p_speed: float, p_acceleration: float, p_turn_speed: float) -> void:
	speed = p_speed
	acceleration = p_acceleration
	turn_speed = p_turn_speed

func at_active(spell: Spell, delta: float) -> void:
	if _reached:
		return
	
	if spell.anchor.overlaps_body(spell):
		spell.linear_velocity = Vector3.ZERO
		spell.angular_velocity -= _last_turn
		_last_turn = Vector3.ZERO
		_reached = true
		return
	
	# Turn toward the anchor, swapping only this behavior's own turn.
	var turn := Vector3.ZERO
	var forward := -spell.global_basis.z
	var desired := spell.global_position.direction_to(spell.anchor.global_position)
	var angle := forward.angle_to(desired)
	var axis := forward.cross(desired)
	if axis.is_zero_approx():
		axis = spell.global_basis.y  # anchor straight behind: any perpendicular axis works
	if angle > 0.0 and delta > 0.0:
		turn = axis.normalized() * minf(turn_speed, angle / delta)
	spell.angular_velocity += turn - _last_turn
	_last_turn = turn
	
	# Speed up along the front, up to speed and the approach cap.
	var cap := approach_cap(spell.global_position.distance_to(spell.anchor.global_position))
	var forward_speed := spell.linear_velocity.dot(forward)
	if forward_speed > cap:
		spell.linear_velocity -= forward * (forward_speed - cap)
	elif forward_speed < minf(speed, cap):
		spell.linear_velocity += forward * minf(acceleration * delta, minf(speed, cap) - forward_speed)

## Most velocity toward the front allowed at this distance from the anchor.
static func approach_cap(distance: float) -> float:
	return APPROACH_SPEED * pow(distance / APPROACH_DISTANCE, APPROACH_EXPONENT)
