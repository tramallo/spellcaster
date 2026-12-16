extends Item

func on_tap(spellcaster: Spellcaster):
	for spell in spellcaster.get_spells():  # Needs: a held spell
		spell.add_child(SwordModifier.new())

class SwordModifier extends SpellModifier:
	func on_build(spell: Spell) -> void:
		spell.set_shape("Sword")
