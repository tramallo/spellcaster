extends Item

## Stands in for the basic "charge mana" action, which the rune standard
## keeps out of the action bar. Until that action exists, it writes mass and
## size directly instead of adding a SpellModifier. For spells, mass = mana.

## Dependencies
const SPELL_SCENE := preload("res://src/Spell/Spell.tscn")

## Parameters
@export var max_size = 0.5
@export var mana_draw_rate: float = 1.2

func on_tap(spellcaster: Spellcaster):
	if not spellcaster.get_spells().is_empty():
		return
	
	spellcaster.add_spell(SPELL_SCENE.instantiate())

func on_hold(spellcaster: Spellcaster, delta: float):
	for spell in spellcaster.get_spells():
		spell.mass += mana_draw_rate * delta
		spell.size = max_size * (1.0 - exp(-mana_draw_rate * spell.mass))
