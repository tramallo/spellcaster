extends Item

## Parameters
@export var min_speed: float = 0
@export var max_speed: float = 1000.0
@export var rise_time: float = 30.0

## Auxiliars
@onready var _progress_bar := $ProgressBar

## State
## Speed counted since the key was tapped. The progress bar shows it.
var _speed: float = 0
var _counting := false

func on_tap(_spellcaster: Spellcaster):
	_counting = true
	_speed = min_speed
	_progress_bar.min_value = min_speed
	_progress_bar.max_value = max_speed
	_progress_bar.value = _speed

func on_hold(_spellcaster: Spellcaster, delta: float):
	if not _counting:
		return
	
	_speed += (max_speed - _speed) * delta / rise_time
	_progress_bar.value = _speed

func on_release(spellcaster: Spellcaster):
	if _counting:
		for spell in spellcaster.get_spells():  # Needs: a held spell
			spell.add_child(DriveModifier.new(_speed))
	_counting = false
	_progress_bar.value = 0

## On release (entering active): pushes the spell forward, toward the aim point, at the speed counted.
class DriveModifier extends SpellModifier:
	var _speed: float

	func _init(speed: float) -> void:
		_speed = speed

	func on_active(spell: Spell) -> void:
		spell.linear_velocity += -spell.global_transform.basis.z * _speed
