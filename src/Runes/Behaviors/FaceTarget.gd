extends SpellModifier

## Default behavior of every spell. While the spell is held, it swings the
## spell's front toward its target by the shortest rotation, at up to
## turn_speed, keeping any other spin. On release it removes its own turning
## speed from the spell's spin, leaving any other spin.

## Parameters
## Fastest turn, in radians per second.
@export var turn_speed: float = 10.0

## State
## The turning angular velocity this behavior added on the last tick.
var _last_turn := Vector3.ZERO

func at_build(spell: Spell, delta: float) -> void:
	var turn := Vector3.ZERO
	var forward := -spell.global_basis.z
	var desired := spell.global_position.direction_to(spell.target.global_position)
	if desired != Vector3.ZERO:
		var angle := forward.angle_to(desired)
		var axis := forward.cross(desired)
		if axis.is_zero_approx():
			axis = spell.global_basis.y  # target straight behind: any perpendicular axis works
		if angle > 0.0 and delta > 0.0:
			turn = axis.normalized() * minf(turn_speed, angle / delta)
	spell.angular_velocity += turn - _last_turn
	_last_turn = turn

func on_active(spell: Spell) -> void:
	spell.angular_velocity -= _last_turn
	_last_turn = Vector3.ZERO
