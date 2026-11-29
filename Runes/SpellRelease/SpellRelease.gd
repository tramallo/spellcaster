extends Item

func on_tap(spellcaster: Spellcaster):
	spellcaster.release_spell()
