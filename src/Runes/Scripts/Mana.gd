extends Item

## Dependencies
const SPELL_SCENE := preload("res://src/Spell/Spell.tscn")

## Parameters
@export var max_size = 0.5
@export var mana_draw_rate: float = 1.2

func on_tap(spellcaster: Spellcaster):
	if spellcaster.spell != null:
		return
	
	var spell = SPELL_SCENE.instantiate()
	spellcaster.spell = spell

func on_hold(spellcaster: Spellcaster, delta: float):
	var spell: Spell = spellcaster.spell
	if spell == null:
		return
	
	spell.mana += mana_draw_rate * delta
	spell.size = max_size * (1.0 - exp(-mana_draw_rate * spell.mana))
