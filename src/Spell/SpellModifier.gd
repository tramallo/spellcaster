class_name SpellModifier extends Node

## A behavior a rune adds to a spell. Everything a rune does to a spell,
## property changes included, is a SpellModifier added as a child of the spell.
## The spell's modifier children, in tree order, are its behaviors in the order
## they were added, and each moment runs them in that order.

## Build runs once, as soon as the modifier is added to a spell.
func _ready() -> void:
	on_build(get_parent() as Spell)

## Moments. Each does nothing by default; a modifier overrides the ones it uses.
func on_build(_spell: Spell) -> void:
	pass

func on_release(_spell: Spell) -> void:
	pass

func on_active(_spell: Spell, _delta: float) -> void:
	pass

func on_execute(_spell: Spell, _body: Node) -> void:
	pass

func on_dissolve(_spell: Spell) -> void:
	pass

## Rule 2: while this returns true, the spell does not move on from the
## current moment, and everything that belongs to the next moment waits with it.
func is_holding_back(_spell: Spell) -> bool:
	return false
