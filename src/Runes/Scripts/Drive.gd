extends Item

## Speed is outside the rune standard while it is reworked separately, so
## Drive still writes the spell's speed directly.

## Parameters
@export var min_speed: float = 0
@export var max_speed: float = 1000.0
@export var rise_time: float = 30.0

## Auxiliars
@onready var _progress_bar := $ProgressBar

## State
## Speed this hold has added so far. The progress bar shows it, not the
## speed of any one spell.
var _added_speed: float = 0

func on_tap(spellcaster: Spellcaster):
	if spellcaster.get_spells().is_empty():
		return
	
	_added_speed = min_speed
	_progress_bar.min_value = min_speed
	_progress_bar.max_value = max_speed

func on_hold(spellcaster: Spellcaster, delta: float):
	var spells := spellcaster.get_spells()
	if spells.is_empty():
		return
	
	var increment := (max_speed - _added_speed) * delta / rise_time
	_added_speed += increment
	_progress_bar.value = _added_speed
	for spell in spells:
		spell.speed += increment

func on_release(_spellcaster: Spellcaster):
	_progress_bar.value = 0
