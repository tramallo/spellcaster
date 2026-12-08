class_name Spellcaster extends Node3D

## State
var spell: Spell:
	set(value):
		if spell == null and value == null:
			return
		if (spell == null and value != null):
			spell = value
			add_child(value)
		if (spell != null and value == null):
			spell = null
		if (spell != null and value != null):
			remove_child(spell)
			add_child(value)
			spell = value

## Auxiliars
@onready var aim_ray := $AimRay

func release_spell():
	if spell == null:
		return
	
	spell.release_time = Time.get_ticks_usec()
	spell.reparent(World.get_world())
	spell.linear_velocity = -spell.global_transform.basis.z * spell.speed
	spell.gravity_scale = 1
	spell.collider.disabled = false
	spell = null

func _process(_delta: float):
	if spell == null:
		return
	
	var target_point: Vector3 = aim_ray.to_global(aim_ray.target_position)
	if target_point.distance_squared_to(spell.global_position) <= 0.001:
		return
	
	spell.look_at(target_point)
