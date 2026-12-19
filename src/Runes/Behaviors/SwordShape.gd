class_name SwordShape extends SpellModifier

## On build: morphs the spell's mesh into a sword.

func on_build(spell: Spell) -> void:
	spell.set_shape("Sword")
