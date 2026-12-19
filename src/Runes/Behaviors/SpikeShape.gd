class_name SpikeShape extends SpellModifier

## On build: morphs the spell's mesh into a spike.

func on_build(spell: Spell) -> void:
	spell.set_shape("Spike")
