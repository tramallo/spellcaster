class_name ToAnchor extends SpellModifier

## While the spell is active and away from its anchor: pushes the spell
## straight toward the anchor with force, every tick. The direction is taken
## anew every tick, from the spell to the anchor. The spell is never turned.
## Once the spell touches the anchor, it sets the spell's velocity to zero and
## does nothing more.

## Parameters
## Push toward the anchor, in newtons. The speed-up it gives is force / mass.
var force: float = 20.0

## State
var _reached := false

func at_active(spell: Spell, _delta: float) -> void:
	if _reached:
		return
	
	if spell.anchor.overlaps_body(spell):
		spell.linear_velocity = Vector3.ZERO
		_reached = true
		return
	
	var toward := spell.global_position.direction_to(spell.anchor.global_position)
	spell.apply_central_force(toward * force)
