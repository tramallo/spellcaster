extends Item

func on_tap(spellcaster: Spellcaster):
	for spell in spellcaster.get_spells():  # Needs: a held spell
		spell.add_child(ShapeModifier.new("Sword"))
