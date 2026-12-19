class_name ToAnchor extends SpellModifier

## While the spell is active and away from its anchor: turns the spell's front
## toward the anchor by the shortest rotation, at up to turn_speed, and speeds
## the spell up along its front, at up to acceleration, while its velocity
## toward the front is below speed. Velocity in other directions and any other
## spin are left as they are. Once the spell is within ANCHOR_MATCH_TOLERANCE of
## the anchor, it sets the spell's velocity to zero, removes its own turning
## speed from the spell's spin, and does nothing more.

## Constants
## Distance from the anchor at which the anchor counts as reached.
const ANCHOR_MATCH_TOLERANCE := 0.25

## Parameters
## Target speed along the front, in units per second.
var speed: float
## Fastest speed-up, in units per second squared.
var acceleration: float
## Fastest turn, in radians per second.
var turn_speed: float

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
	
	if spell.global_position.distance_to(spell.anchor) <= ANCHOR_MATCH_TOLERANCE:
		spell.linear_velocity = Vector3.ZERO
		spell.angular_velocity -= _last_turn
		_last_turn = Vector3.ZERO
		_reached = true
		return
	
	# Turn toward the anchor, swapping only this behavior's own turn.
	var turn := Vector3.ZERO
	var forward := -spell.global_basis.z
	var desired := spell.global_position.direction_to(spell.anchor)
	var angle := forward.angle_to(desired)
	var axis := forward.cross(desired)
	if axis.is_zero_approx():
		axis = spell.global_basis.y  # anchor straight behind: any perpendicular axis works
	if angle > 0.0 and delta > 0.0:
		turn = axis.normalized() * minf(turn_speed, angle / delta)
	spell.angular_velocity += turn - _last_turn
	_last_turn = turn
	
	# Speed up along the front.
	var forward_speed := spell.linear_velocity.dot(forward)
	if forward_speed < speed:
		spell.linear_velocity += forward * minf(acceleration * delta, speed - forward_speed)
