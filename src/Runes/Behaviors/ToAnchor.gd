class_name ToAnchor extends SpellModifier

## While the spell is active: pushes the spell straight toward its anchor with
## force, every tick. The direction is taken anew every tick, from the spell to
## the anchor. The spell is never turned.

## Parameters
## Push toward the anchor, in newtons. The speed-up it gives is force / mass.
var force: float = 20.0

func at_active(spell: Spell, _delta: float) -> void:
	var toward := spell.global_position.direction_to(spell.anchor.global_position)
	spell.apply_central_force(toward * force)
