extends Item

## Parameters
@export var speed: float = 10.0
@export var acceleration: float = 20.0
@export var turn_speed: float = 10.0

func on_tap(spellcaster: Spellcaster):
	for spell in spellcaster.get_spells():  # Needs: a held spell
		spell.add_child(ToAnchor.new(speed, acceleration, turn_speed))
