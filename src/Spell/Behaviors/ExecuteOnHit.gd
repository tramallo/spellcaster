extends SpellModifier

## Default behavior of every spell. While active, the first body the spell
## touches executes it, which ends the spell. A rune that wants another
## trigger, such as a trap, removes this behavior and adds its own.

var _spell: Spell

func on_build(spell: Spell) -> void:
	_spell = spell
	spell.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	_spell.execute(body)
