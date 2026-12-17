extends SpellModifier

## Default behavior of every spell. While active, the spell spends its own
## mana over time, so a spell that flies or waits long ends weaker.

## Parameters
@export var mana_per_second: float = 0.1

func at_active(spell: Spell, delta: float) -> void:
	spell.mana -= mana_per_second * delta
