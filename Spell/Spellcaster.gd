class_name Spellcaster extends Node3D

## Dependencies
const SPELL_SCENE := preload("res://Spell/Spell.tscn")

## State
@onready var spell: Spell = $Spell

func release_spell():
	spell.reparent(World.get_world())
	spell.gravity_scale = 1
	spell.linear_velocity = -global_transform.basis.z * spell.speed
	spell.collider.disabled = false
	
	spell = SPELL_SCENE.instantiate()
	add_child(spell)
