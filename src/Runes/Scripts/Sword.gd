extends Item

func on_tap(spellcaster: Spellcaster):
	var spell := spellcaster.spell
	if spell == null:
		return
	
	spell.set_shape("Sword")
