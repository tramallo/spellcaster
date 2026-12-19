class_name Impulse extends SpellModifier

## While the spell is active: speeds the spell up along its front, at up to
## acceleration, while its velocity toward the front is below speed. The front
## is taken anew every tick. Only velocity along the front is added; the rest
## of the spell's movement is left as it is.

## Parameters
## Target speed along the front, in units per second.
var speed: float
## Fastest speed-up, in units per second squared.
var acceleration: float

func _init(p_speed: float, p_acceleration: float) -> void:
	speed = p_speed
	acceleration = p_acceleration

func at_active(spell: Spell, delta: float) -> void:
	var forward := -spell.global_basis.z
	var forward_speed := spell.linear_velocity.dot(forward)
	if forward_speed >= speed:
		return
	spell.linear_velocity += forward * minf(acceleration * delta, speed - forward_speed)
