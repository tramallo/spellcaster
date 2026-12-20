class_name FaceTarget extends SpellModifier

## Default behavior of every spell. While the spell is held, it turns the
## spell's front toward its target. Every tick it works out a wanted spin
## around the axis of the shortest rotation from the front to the target, of
## turn_gain times the angle between them, so the turn slows down as the front
## lines up and stops on the target. It then pushes the spin that tips the
## front toward that wanted spin, at steer per second, with a torque scaled by
## the spell's inertia so every spell turns the same way. Spin around the front
## itself is left as it is.

## Parameters
## Wanted spin per radian between the front and the target, per second.
@export var turn_gain: float = 10.0
## How fast the tipping spin is pushed toward the wanted spin, per second.
## Never more than what would reach it in one tick.
@export var steer: float = 40.0

func at_build(spell: Spell, delta: float) -> void:
	if delta <= 0.0:
		return
	var forward := -spell.global_basis.z
	var desired := spell.global_position.direction_to(spell.target.global_position)
	if desired == Vector3.ZERO:
		return
	var inverse_inertia := PhysicsServer3D.body_get_direct_state(spell.get_rid()).inverse_inertia_tensor
	if is_zero_approx(inverse_inertia.determinant()):
		return  # no inertia to scale by
	var angle := forward.angle_to(desired)
	var axis := forward.cross(desired)
	if axis.is_zero_approx():
		axis = spell.global_basis.y  # target straight behind or straight ahead: any perpendicular axis works
	var wanted := axis.normalized() * angle * turn_gain  # shrinks to nothing at the target
	# Only the spin that tips the front; spin around the front itself is not touched.
	var tipping := spell.angular_velocity - forward * spell.angular_velocity.dot(forward)
	# Capped so the tipping spin is never pushed past the wanted spin in one tick.
	var rate := minf(steer, 1.0 / delta)
	spell.apply_torque(inverse_inertia.inverse() * ((wanted - tipping) * rate))
