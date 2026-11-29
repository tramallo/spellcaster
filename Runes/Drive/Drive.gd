extends Item

@export var speed_rate: float = 10

func on_hold(spellcaster, delta):
	spellcaster.spell.speed += speed_rate * delta
