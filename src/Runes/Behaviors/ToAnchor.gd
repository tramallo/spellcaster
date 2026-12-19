class_name ToAnchor extends SpellModifier

## While the spell is active and away from its anchor: pushes the spell
## straight toward the anchor with up to force, while its velocity toward the
## anchor is below speed, never past it. The direction is taken anew every
## tick, from the spell to the anchor. Velocity in other directions is left as
## it is, and the spell is never turned. Once the spell touches the anchor, it
## sets the spell's velocity to zero and does nothing more.

## Parameters
## Target speed toward the anchor, in units per second.
var speed: float = 10.0
## Strongest push, in newtons. The speed-up it gives is force / mass.
var force: float = 20.0

## State
var _reached := false

func at_active(spell: Spell, delta: float) -> void:
	if _reached:
		return
	
	if spell.anchor.overlaps_body(spell):
		spell.linear_velocity = Vector3.ZERO
		_reached = true
		return
	
	var toward := spell.global_position.direction_to(spell.anchor.global_position)
	var toward_speed := spell.linear_velocity.dot(toward)
	if toward == Vector3.ZERO or toward_speed >= speed or delta <= 0.0:
		return
	# Force that would reach speed exactly in this tick, if smaller than force.
	var needed := (speed - toward_speed) * spell.mass / delta
	spell.apply_central_force(toward * minf(force, needed))
