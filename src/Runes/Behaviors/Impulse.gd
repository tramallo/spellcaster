class_name Impulse extends SpellModifier

## On release (entering active): pushes the spell forward, along its front, at speed.

## Parameters
var speed: float

func _init(p_speed: float) -> void:
	speed = p_speed

func on_active(spell: Spell) -> void:
	spell.linear_velocity += -spell.global_transform.basis.z * speed
