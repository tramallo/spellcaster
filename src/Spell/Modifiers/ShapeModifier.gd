class_name ShapeModifier extends SpellModifier

## Morphs the spell's mesh into one of its blend shapes at build.

var _shape_name: String

func _init(shape_name: String) -> void:
	_shape_name = shape_name

func on_build(spell: Spell) -> void:
	spell.set_shape(_shape_name)
