# Game design

How the game plays: the core loop, controls, mechanics and progression. Numbers and the list of specific runes are in [content.md](content.md).

## Core loop

The core loop is managed by godot.

## Controls

| Input | Action |
| --- | --- |
| W A S D | Move |
| Shift (hold) | Run |
| Ctrl (hold) | Crouch |
| Space | Jump |
| Mouse | Turn the camera |
| 1 to 5 | Use the rune in action slot 1 to 5 (tap, hold or release) |
| Escape | Toggle between gameplay and the inventory |

## Mechanics

### Movement and camera

The character is seen from an over-the-shoulder camera with a crosshair in the center of the screen. The character always turns to face the point the crosshair is aiming at, so movement keys are relative to where the player is looking. Running and crouching change movement speed. Movement can only be changed while on the ground, so the character keeps its momentum in the air. The camera's vertical angle is limited to 60° up or down.

### Inventory and action bar

The character carries slots that each hold one item. The first five slots form the action bar, bound to keys 1 to 5. The player controller also has its own grid of slots for storage.

Pressing Escape frees the mouse and opens the inventory. Clicking a slot selects it, and clicking a second slot swaps the two items. Clicking the selected slot again cancels the selection. While the inventory is open, all held actions are released.

### Using a rune

When a rune is used through an action key, it responds to three moments of that key:

- **Tap:** the moment the key is pressed.
- **Hold:** every frame while the key stays pressed.
- **Release:** the moment the key is let go.

A rune can use any combination of these. Several runes can be active at the same time.

### Spell system

Spells are not chosen from a list. The caster builds each one by using runes, and each rune does its own thing: it may change a property of the spell, change how the spell behaves, or something else. Some runes act after the spell is released, so there is no fixed order, and runes may have drawbacks as well as benefits.

Every rune is unique: runes are not grouped into types or categories. Some runes may need the spell to already exist to work, some not. When a spell is created it appears as a small orb in front of the caster and always points toward the aim point.

The runes that exist today, and what each one does, are listed in [content.md](content.md).

Only one spell can be held at a time.

## Combat

Opponents will be other players or NPCs. How much damage a spell does is not decided yet.

## Progression

Not decided yet.
