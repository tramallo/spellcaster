class_name SpellModifier extends Node

## A behavior on a spell. Everything a spell does, property changes included,
## is a SpellModifier added as a child of the spell. The spell's modifier
## children, in tree order, are its behaviors in the order they were added,
## and every moment runs them in that order.
##
## Each moment has two hooks:
## - on_<moment> runs once, when the spell enters that moment.
## - at_<moment> runs every physics tick while the spell is in that moment.

## Build starts as soon as the modifier is added to a spell.
func _ready() -> void:
	on_build(get_parent() as Spell)

## Once, when the spell enters each moment. Each does nothing by default.
func on_build(_spell: Spell) -> void:
	pass

func on_release(_spell: Spell) -> void:
	pass

func on_active(_spell: Spell) -> void:
	pass

func on_execute(_spell: Spell, _body: Node) -> void:
	pass

func on_dissolve(_spell: Spell) -> void:
	pass

## Every physics tick while the spell is in each moment. Each does nothing by default.
func at_build(_spell: Spell, _delta: float) -> void:
	pass

func at_release(_spell: Spell, _delta: float) -> void:
	pass

func at_active(_spell: Spell, _delta: float) -> void:
	pass

func at_execute(_spell: Spell, _delta: float) -> void:
	pass

func at_dissolve(_spell: Spell, _delta: float) -> void:
	pass

## Ordering rule 2: while this returns true, the spell stays in its current
## moment instead of moving on to next_moment, and everything that belongs to
## next_moment waits with it. Spell.Moment.ENDED is the spell being freed.
func is_holding_back(_spell: Spell, _next_moment: Spell.Moment) -> bool:
	return false
