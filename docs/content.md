# Content

The game's content and its stats: runes, spells, characters, enemies and levels. How these work in play is described in [game-design.md](game-design.md).

## Runes

Every rune is written as a card with the seven fields of the rune standard, described in [game-design.md](game-design.md#rune-standard). A field that does not apply says "none".

Spell Release and Mana stand in for the two basic actions the standard keeps off the action bar (releasing and charging). Until those become basic actions, these two act on spells directly instead of adding behaviors.

### Spell Release (Gebo)

| Field | Value |
| --- | --- |
| Input | Tap: releases every held spell. Each one runs its release behaviors: by default it leaves the caster's hands, falls under gravity and collides with the world, and Drive pushes it forward. By default it executes on its first hit, playing an explosion sound. |
| Needs | A held spell. |
| Behaviors | None. Stands in for the basic release action. |
| Cost | None. |
| Stacking | None. |
| On a group | Each spell. |
| Counter | None. |

### Mana (Fehu)

| Field | Value |
| --- | --- |
| Input | Tap: creates a spell if none is held. Hold: adds mana to every held spell, and the spell's size follows the mana on a smooth curve. |
| Needs | Nothing to create a spell. A held spell to charge it. |
| Behaviors | None. Stands in for the basic charge action and writes `mana` and `size` directly. |
| Cost | None yet. Charging will draw from the character's mana reserve once ether exists. |
| Stacking | Adds up. |
| On a group | Each spell. |
| Counter | None. |
| Parameters | `mana_draw_rate` = 1.2 per second, `max_size` = 0.5 |

### Drive (Isa)

| Field | Value |
| --- | --- |
| Input | Tap: starts counting a speed. Hold: the speed rises toward the maximum, and the bar shows it. Release: adds its behavior, with the speed counted, to every held spell and resets the bar. |
| Needs | A held spell. |
| Behaviors | On release (entering active): pushes the spell forward, toward the aim point, at the speed counted while the key was held. |
| Cost | Time spent holding. |
| Stacking | Adds up: each use pushes the spell again on release. |
| On a group | Each spell. |
| Counter | None. |
| Parameters | `min_speed` = 0, `max_speed` = 1000, `rise_time` = 30 |

### Sword (Jera)

| Field | Value |
| --- | --- |
| Input | Tap: adds its behavior to every held spell. |
| Needs | A held spell. |
| Behaviors | On build: morphs the spell's mesh into a sword. |
| Cost | None. |
| Stacking | Replaces the old shape. The latest shape behavior wins. |
| On a group | Each spell. |
| Counter | None. |

### Spike (Uruz)

| Field | Value |
| --- | --- |
| Input | Tap: adds its behavior to every held spell. |
| Needs | A held spell. |
| Behaviors | On build: morphs the spell's mesh into a spike. |
| Cost | None. |
| Stacking | Replaces the old shape. The latest shape behavior wins. |
| On a group | Each spell. |
| Counter | None. |

## Spells

Every spell starts with four default behaviors, before any rune's, in this order:

| Behavior | Phase | What it does |
| --- | --- | --- |
| OnRelease | On entering active (on release) | Moves the spell from the caster's hands to the world, sets its gravity scale to 1 and enables its collider. |
| ExecuteOnHit | While active | The first body the spell touches executes it, which ends the spell. |
| ManaDrain | While active | Spends the spell's own mana over time. Parameter: `mana_per_second` = 0.1. |
| DissolveWhenEmpty | While active | Dissolves the spell once its mana is 0 or less. |


| Property | Starts at | Changed by | Effect |
| --- | --- | --- | --- |
| Size | 0.01 | Mana (hold) | Radius of the mesh and collision sphere, worked out from mana. Grows fast at first, then slows smoothly toward 0.5 m without ever reaching it. |
| Mana | 0 | Mana (hold) | Total mana charged. Keeps growing at the same rate after the size levels off. Sets the spell's size. Once released, it drains over time (ManaDrain) and the spell dissolves when it reaches 0 (DissolveWhenEmpty). |
| Density | – | Mana and size | Mana per unit of size. Not stored: computed from mana and size where it is needed. |
| Spin | 0 | Nothing yet | Rotation speed. Not stored: read from the physics body's `angular_velocity`. Kept while held and through hits. |
| Gravity | 0 while held, 1 once released | Release | How strongly the spell falls, the physics body's `gravity_scale`. |
| Shape | Orb | Sword, Spike | Mesh blend shape. Shapes available: `Sword`, `Spike`. |

While charging, the size is worked out from the mana: `size = max_size × (1 - e^(-mana_draw_rate × mana))`. The radius approaches 0.5 m without ever reaching it. With the default draw rate it reaches about 0.38 m after 1 s of charging, 0.47 m after 2 s and 0.49 m after 3 s.

## Characters

| Character | Model | Walk speed | Run speed | Crouch speed | Jump velocity | Turn speed |
| --- | --- | --- | --- | --- | --- | --- |
| Character (player) | Y Bot | 6 | 10 | 5 | 8 | 10 |

The player character carries five slots, and the player controller adds a storage grid of six slots.

> **Testing setup (temporary):** for testing only, the character's slots currently start with Spell Release, Mana, Drive, Sword and Spike, in that order, and the storage grid starts empty. This placement is not part of any rune's definition. Runes can be moved between slots at any time.

## Enemies

None yet.

## Levels

| Level | Scene | Contents |
| --- | --- | --- |
| Test level | `src/World/main.tscn` | Sun light, flat terrain, a wall, the player character and its controller. |

## Unused assets

- Models in `src/SourceContent/`: ball, spell, spike and sword (glTF sources for the spell and rune meshes).
