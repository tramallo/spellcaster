class_name Spellcaster extends Node3D

## Helper that manages the spells being built. It has no mana. It creates
## spells in the world and keeps a reference to each one in held_spells until
## they are released, so holding one spell or several works the same way.

## Dependencies
const SPELL_SCENE := preload("res://src/Spell/Spell.tscn")

## Parameters
@export var standard_spell_size = 0.5
@export var mana_draw_rate: float = 1.2

## Auxiliars
@onready var aim_ray := $AimRay

## State
var held_spells: Array[Spell] = []

func cast(delta: float):
	if held_spells.is_empty():
		var spell := SPELL_SCENE.instantiate() as Spell
		spell.position = global_position
		spell.add_child(FaceTarget.new())
		spell.add_child(FollowCaster.new(self))
		held_spells.append(spell)
		World.get_world().add_child(spell)
	
	for spell in held_spells:
		spell.mass += mana_draw_rate * delta
		spell.size = standard_spell_size * (1.0 - exp(-mana_draw_rate * spell.mass))

func release_spells():
	for spell in held_spells:
		spell.release()
	held_spells.clear()

func _process(_delta: float):
	var target_point: Vector3 = aim_ray.to_global(aim_ray.target_position)
	for spell in held_spells:
		# spell.global_position = global_position  # FollowCaster moves it now
		spell.target.global_position = target_point  # the spell turns itself, keeping its spin
