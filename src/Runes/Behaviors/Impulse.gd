class_name Impulse extends SpellModifier

## While the spell is active: pushes the spell along its front with up to
## force, while its velocity toward the front is below speed. The push never
## takes it past speed. The front is taken anew every tick. Only the front is
## pushed; the rest of the spell's movement is left as it is.

## Parameters
## Target speed along the front, in units per second.
var speed: float
## Strongest push, in newtons. The speed-up it gives is force / mass.
var force: float

func _init(p_speed: float, p_force: float) -> void:
	speed = p_speed
	force = p_force

func at_active(spell: Spell, delta: float) -> void:
	var forward := -spell.global_basis.z
	var forward_speed := spell.linear_velocity.dot(forward)
	if forward_speed >= speed or delta <= 0.0:
		return
	# Force that would reach speed exactly in this tick, if smaller than force.
	var needed := (speed - forward_speed) * spell.mass / delta
	spell.apply_central_force(forward * minf(force, needed))
