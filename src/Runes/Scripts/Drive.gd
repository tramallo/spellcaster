extends Item

## Parameters
@export var min_speed: float = 0
@export var max_speed: float = 1000.0
@export var rise_time: float = 30.0

## Auxiliars
@onready var _progress_bar := $ProgressBar

## State
## Speed this hold has built so far. The progress bar shows it.
var _speed: float = 0
## The behaviors this hold added, one per held spell.
var _modifiers: Array[DriveModifier] = []

func on_tap(spellcaster: Spellcaster):
	_modifiers.clear()
	var spells := spellcaster.get_spells()
	if spells.is_empty():  # Needs: a held spell
		return
	
	_speed = min_speed
	_progress_bar.min_value = min_speed
	_progress_bar.max_value = max_speed
	for spell in spells:
		var modifier := DriveModifier.new(_speed)
		spell.add_child(modifier)
		_modifiers.append(modifier)

func on_hold(_spellcaster: Spellcaster, delta: float):
	if _modifiers.is_empty():
		return
	
	_speed += (max_speed - _speed) * delta / rise_time
	_progress_bar.value = _speed
	for modifier in _modifiers:
		if is_instance_valid(modifier):
			modifier.speed = _speed

func on_release(_spellcaster: Spellcaster):
	_modifiers.clear()
	_progress_bar.value = 0

## On release: pushes the spell forward, toward the aim point, at the speed built.
class DriveModifier extends SpellModifier:
	var speed: float

	func _init(initial_speed: float) -> void:
		speed = initial_speed

	func on_release(spell: Spell) -> void:
		spell.linear_velocity += -spell.global_transform.basis.z * speed
