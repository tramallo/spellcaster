# Decisions

A log of key decisions and why they were made. An entry belongs here when it is a deliberate choice that would be costly to reverse, or that an agent might otherwise "fix" without knowing it was intended. Current tool choices that could change at any time (such as the engine or renderer in use) don't belong here.

Add new entries at the bottom, and never edit an old entry to change the decision: write a new entry that replaces it.

## Entry format

```
## D<number>. <Short title>
- Date: YYYY-MM-DD
- Status: Accepted | Replaced by D<number>
- Decision: what was decided.
- Reason: why.
```

## Log

## D1. Characters are driven by separate controllers
- Date: not recorded
- Status: Accepted
- Decision: `Character` exposes movement and action methods but never reads input. A separate controller (`PlayerController`, `NpcController` or others) drives it.
- Reason: it keeps the character independent from what controls it, so characters can be swapped easily and different kinds of controllers can be built for them, not only player input.

## D2. Spells are built by the caster from runes
- Date: not recorded
- Status: Accepted
- Decision: spells are not picked from a fixed list. The caster builds each spell by using runes, and each rune does its own thing: it may change a spell property, change the spell's behavior, or something else. Some runes act after the spell is released, so the order of runes is not fixed. Runes may also have drawbacks.
- Reason: player experience. This is the game's core mechanic: players create and discover their own spells and use them in battle, and because spells are assembled on the fly, players can improvise a new one when a situation calls for it.

## D3. Keyboard input goes through a custom autoload
- Date: not recorded
- Status: Accepted
- Decision: all keyboard input is read by the `Keyboard` autoload using physical key codes, instead of Godot's built-in Input. Mouse input still uses Godot's built-in Input.
- Reason: Godot's built-in Input sometimes misses modifier key events (Shift, Ctrl), leaving them stuck as pressed. To avoid mixing two input systems for the keyboard, all keyboard input was moved to the custom controller. Mouse input works correctly with the built-in system, so it stays there.

## D4. Runes follow one standard of behaviors and phases
- Date: 2026-12-16
- Status: Accepted
- Decision: every rune is written as a card with seven fields (Input, Needs, Behaviors, Cost, Stacking, On a group, Counter). Everything a rune does to a spell, plain property changes included, is a behavior (`SpellModifier`) added as a child of the spell, which runs in one of the spell's phases: build, active, execute or dissolve. Release is the change from build to active, not a phase. Behaviors in the same phase run in the order they were added. Holding back the next phase, the standard's second ordering rule, is not implemented yet. The `Spellcaster` holds its spells as child nodes and has no mana.
- Reason: any rune can combine with any other without special cases, and a player who learns the few ordering rules can predict a combination they have never tried, which keeps experimenting fair.

## D5. A spell's mana is its mass, and behaviors move spells with forces
- Date: 2026-12-19
- Status: Accepted
- Decision: spells have no separate mana property. For spells, mass = mana and mana = mass: the physics body's `mass` holds it, starting at 0.01 because Godot does not allow a mass of 0. Behaviors that move a spell think in a target speed and a force instead of a target speed and an acceleration, and push with `apply_central_force` instead of adding to `linear_velocity`. Hard limits, such as ToAnchor's approach cap and its stop at the anchor, still set velocity directly.
- Reason: a spell charged with more mana is heavier, so the same push moves it more slowly, without each behavior having to read mana itself.
