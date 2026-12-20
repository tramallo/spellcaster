class_name FaceTarget extends SpellModifier

## Default behavior of every spell. While the spell is held, it pushes the
## spell's front toward its target around the axis of the shortest rotation
## from the front to the target, with a torque scaled by the spell's inertia so
## that its front always spins up at turn_acceleration.

## Parameters
## How fast it spins the front up toward the target, in radians per second
## squared. The same for every spell, whatever its mass or size.
@export var turn_acceleration: float = 50.0

func at_build(spell: Spell, _delta: float) -> void:
	var forward := -spell.global_basis.z
	var desired := spell.global_position.direction_to(spell.target.global_position)
	if desired == Vector3.ZERO or forward.angle_to(desired) <= 0.0:
		return
	var axis := forward.cross(desired)
	if axis.is_zero_approx():
		axis = spell.global_basis.y  # target straight behind: any perpendicular axis works
	var inverse_inertia := PhysicsServer3D.body_get_direct_state(spell.get_rid()).inverse_inertia_tensor
	if is_zero_approx(inverse_inertia.determinant()):
		return  # no inertia to scale by
	var wanted := axis.normalized() * turn_acceleration
	spell.apply_torque(inverse_inertia.inverse() * wanted)
