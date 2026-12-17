extends Item

## Stands in for the basic "release" action, which the rune standard keeps
## out of the action bar.

func on_tap(spellcaster: Spellcaster):
	spellcaster.release_spells()
