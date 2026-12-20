extends Item

func on_tap(spellcaster: Spellcaster):
	for spell in spellcaster.held_spells:  # Needs: a held spell
		spell.add_child(SpikeShape.new())
