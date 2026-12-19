class_name Spellcaster extends Node3D

## Helper that manages the spells being built. It has no mana. The spells
## being built are its own child nodes, so holding one spell or several
## works the same way.

## Auxiliars
@onready var aim_ray := $AimRay

func get_spells() -> Array[Spell]:
	var spells: Array[Spell] = []
	for child in get_children():
		if child is Spell:
			spells.append(child)
	return spells

func add_spell(spell: Spell) -> void:
	add_child(spell)

func release_spells() -> void:
	for spell in get_spells():
		spell.release()

func _process(_delta: float):
	var target_point: Vector3 = aim_ray.to_global(aim_ray.target_position)
	for spell in get_spells():
		spell.target.global_position = target_point  # the spell turns itself, keeping its spin
