extends Item

## Dependencies
const MANA_ORB_MATERIAL := preload("res://Shaders/mana_orb_material.tres")

## Parameters
@export var mana_draw_rate: float = 1.2

func on_hold(spellcaster: Spellcaster, delta: float):
	var spell: Spell = spellcaster.spell
	spell.mana += mana_draw_rate * delta
	
	if spell.shape.mesh == null:
		var sphere := SphereMesh.new()
		sphere.material = MANA_ORB_MATERIAL
		sphere.radius = spell.mana * 0.1
		sphere.height = sphere.radius * 2
		spell.shape.mesh = sphere
	else:
		var sphere_mesh = spell.shape.mesh
		sphere_mesh.radius = 0.5 * (1.0 - exp(-0.15 * spell.mana))
		sphere_mesh.height = sphere_mesh.radius * 2
