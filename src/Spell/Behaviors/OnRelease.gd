extends SpellModifier

## Default behavior of every spell. On release: the spell leaves the caster's
## hands for the world, starts falling and starts colliding.

func on_release(spell: Spell) -> void:
	spell.reparent(World.get_world())
	spell.gravity_scale = 1
	spell.collider.disabled = false
