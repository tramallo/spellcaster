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
| 1 to 5 | Use action slot 1 to 5 (tap, hold or release) |
| Escape | Toggle between gameplay and the inventory |

## Mechanics

### Movement and camera

The character is seen from an over-the-shoulder camera with a crosshair in the center of the screen. The character always turns to face the point the crosshair is aiming at, so movement keys are relative to where the player is looking. Running and crouching change movement speed. Movement can only be changed while on the ground, so the character keeps its momentum in the air. The camera's vertical angle is limited to 60° up or down.

### Inventory and action bar

Characters carries slots that each hold one item. For the player, the 5 slots of the characters are bound to keys 1 to 5. The player controller also has its own slots that acts as the inventory.

Pressing Escape frees the mouse and opens the inventory. Clicking a slot selects it, and clicking a second slot swaps the two items.

### Using a item

When a item is used through an action key, it responds to three moments of that key:

- **Tap:** the moment the key is pressed.
- **Hold:** every frame while the key stays pressed.
- **Release:** the moment the key is let go.

A item can use any combination of these. Several items can be active at the same time.

### Spell system

Spells are not chosen from a list. The caster builds each one by using runes, and each rune does its own thing: it may change a property of the spell, change how the spell behaves, or something else. Some runes act after the spell is released, so there is no fixed order, and runes may have drawbacks as well as benefits.

Every rune is unique: runes are not grouped into types or categories. Some runes may need the spell to already exist to work, some not. When a spell is created it appears as a small orb in front of the caster and always points toward the aim point.

The runes that exist today, and what each one does, are listed in [content.md](content.md).

The spellcaster can hold several spells, but today the Mana rune only creates a spell when none is held, so one spell is held at a time.

### Rune standard

Every rune is defined by the same seven fields, and everything it does to a spell is a behavior that runs in one of the spell's phases, so any rune can combine with any other without special cases.

**Design principles**

1. One clear change per rune. Interesting spells come from combinations, not from complex single runes.
2. Runes talk through shared spell properties, so a rune that reads mana and size works with any rune that changes them.
3. Order matters through a few general rules, not per-pair exceptions.
4. Costs grow with what the spell already has. Big combos are possible but expensive, slow to build or fragile.
5. Every strong effect has a visible answer, such as breaking line of sight against homing.
6. A rune may have no drawback. Its cost is then the slot it takes and the time it takes to apply.

**The rune card.** A rune never writes spell properties directly: even a plain property change is a behavior that runs at build. A field that does not apply is written as "none".

| Field | What it answers |
| --- | --- |
| Input | What the rune does on tap, hold and release of its key. |
| Needs | What must be true for the rune to work. |
| Behaviors | Which behaviors it adds to the spell, the phase each one runs in, and what it does then. |
| Cost | What it takes, from where, and when. |
| Stacking | What happens when the same rune is used twice on one spell (adds up, multiplies, replaces, no further effect). |
| On a group | Whether it acts on each spell or on the group as a whole, when several spells are held. |
| Counter | How an opponent can avoid or answer it. |

**Costs** have three parts. Who pays: the character (mana reserve or health), the spell (its own mana, so it shrinks or dissolves sooner), the ether in the environment, or another source. What is paid: mana, health, time, character movement or a weaker property. When: once on use, per second while held, per second while active, per spell created, or when the behavior triggers. Spell mana as fuel is the key idea: a homing spell that burns its own mana while it steers hits weaker the longer it flies.

**Shared spell properties:** `mana` and `size` are stored on the spell. `density` (mana per unit of size) and `spin` (the physics body's rotation speed) are never stored: whatever needs them computes density from mana and size and reads spin from the body. `gravity` is the physics body's gravity scale. `element` and `target` are not defined yet. Speed is left out while it is reworked separately, and there is no count property: each new spell is its own node.

**Spell life.** A spell lives through four phases. Build and active are standing phases the spell stays in. Release is not a phase but the change from build to active, and execute and dissolve are the two ways an active spell ends.

- **Build:** the spell is held by the character while runes are used on it.
- **Active:** the spell exists in the world doing whatever its behaviors say: flying, waiting as a trap, orbiting. Releasing the spell, a basic action and not a rune, moves it from build to active, and behaviors can act on that release.
- **Execute:** the spell carries out its effect, such as hitting a body, being triggered or detonating.
- **Dissolve:** the spell ends without executing, for example when its mana runs out.

```mermaid
flowchart LR
  Build -- release --> Active --> Execute
  Active --> Dissolve
```

An active spell either executes or dissolves, so costs paid while active decide how long it can wait or how far it can go.

Every spell starts with default behaviors, which come before any rune's: on release, as it becomes active, it leaves the caster's hands, starts falling and starts colliding; while active it spends its own mana over time, the first body it touches executes it, and it dissolves once its mana is 0 or less. A rune can remove or replace a default, for example a trap that waits for its own trigger instead of executing on touch.

Each behavior can act once when the spell enters a phase (entering active is the release), and on every physics tick while the spell is in a phase.

**Ordering rules**

1. Behaviors run in the order they were added. When several behaviors run in the same phase, their order can change the result.
2. A behavior can hold back the next phase. Everything that belongs to the postponed phase waits with it. *Not implemented yet.*

**Mana reserve and ether (designed, not built yet).** Mana is the base cost of every rune, and a character's mana reserve never refills by itself. The only way to refill it is to catch ether, an energy in the environment. Every character draws ether passively at a base capacity. Standing still builds focus, which extends that capacity, and any movement resets it to the base. A spell's mana is used up whether it executes or not, unless a rune says otherwise. Charging mana and releasing the spell are basic character actions that take no slot, so all five action bar slots hold runes. How ether looks, how players detect it and its balance values are still open.

## Combat

Opponents will be other players or NPCs. How much damage a spell does is not decided yet.

## Progression

Not decided yet.
