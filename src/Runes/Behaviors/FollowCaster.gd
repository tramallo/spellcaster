class_name FollowCaster extends SpellModifier

## While the spell is held: steers the spell toward its spellcaster. Every tick
## it works out a wanted velocity straight toward the spellcaster, of
## speed_gain times the distance to it, so the spell moves faster when far and
## slows to a stop at the spellcaster. It then pushes the spell's velocity
## toward that wanted velocity, at steer per second, scaled by the spell's
## mass so every spell follows the same way. The spell is never turned.

## Parameters
## The spellcaster the spell follows.
var spellcaster: Spellcaster
## Wanted speed per metre of distance to the spellcaster, per second.
var speed_gain: float = 100.0
## How fast the velocity is pushed toward the wanted velocity, per second.
## Never more than what would reach it in one tick.
var steer: float = 20.0

func _init(p_spellcaster: Spellcaster) -> void:
	spellcaster = p_spellcaster

func at_build(spell: Spell, delta: float) -> void:
	if spellcaster == null or delta <= 0.0:
		return
	var offset := spellcaster.global_position - spell.global_position
	var wanted := offset * speed_gain
	# Capped so the velocity is never pushed past the wanted velocity in one tick.
	var rate := minf(steer, 1.0 / delta)
	spell.apply_central_force((wanted - spell.linear_velocity) * spell.mass * rate)
