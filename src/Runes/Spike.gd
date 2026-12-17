extends Item

func on_tap(spellcaster: Spellcaster):
	for spell in spellcaster.get_spells():  # Needs: a held spell
		spell.add_child(SpikeModifier.new())

class SpikeModifier extends SpellModifier:
	func on_build(spell: Spell) -> void:
		spell.set_shape("Spike")
