extends Item

## Parameters
@export var min_speed: float = 0
@export var max_speed: float = 1000.0
@export var rise_time: float = 30.0

## Auxiliars
@onready var _progress_bar := $ProgressBar

func on_tap(spellcaster: Spellcaster):
	if spellcaster.spell == null:
		return
	
	_progress_bar.min_value = min_speed
	_progress_bar.max_value = max_speed

func on_hold(spellcaster, delta):
	var spell = spellcaster.spell
	if spell == null:
		return
	
	spell.speed += (max_speed - spell.speed) * delta / rise_time
	_progress_bar.value = spell.speed

func on_release(_spellcaster: Spellcaster):
	_progress_bar.value = 0
