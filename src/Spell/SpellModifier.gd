class_name SpellModifier extends Node

## A behavior on a spell. Everything a spell does, property changes included,
## is a SpellModifier added as a child of the spell. The spell's modifier
## children, in tree order, are its behaviors in the order they were added,
## and every phase runs them in that order.
##
## Each phase has two hooks:
## - on_<phase> runs once, when the spell enters that phase.
## - at_<phase> runs every physics tick while the spell is in that phase.
## Release is not a phase: on_release runs once, as the spell changes from
## build to active, before on_active.

## Build starts as soon as the modifier is added to a spell.
func _ready() -> void:
	on_build(get_parent() as Spell)

## Once, when the spell enters each phase (or is released). Each does nothing by default.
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

## Every physics tick while the spell is in each phase. Each does nothing by default.
func at_build(_spell: Spell, _delta: float) -> void:
	pass

func at_active(_spell: Spell, _delta: float) -> void:
	pass

func at_execute(_spell: Spell, _delta: float) -> void:
	pass

func at_dissolve(_spell: Spell, _delta: float) -> void:
	pass
