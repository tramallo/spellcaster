extends SpellModifier

## Default behavior of every spell. While active, the spell dissolves once
## its mana is 0 or less.

func at_active(spell: Spell, _delta: float) -> void:
	if spell.mana <= 0.0:
		spell.dissolve()
