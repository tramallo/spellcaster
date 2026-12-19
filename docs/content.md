# Content

The game's content and its stats: runes, behaviors, spells, characters, enemies and levels. How these work in play is described in [game-design.md](game-design.md).

## Runes

Every rune is written as a card with the seven fields of the rune standard, described in [game-design.md](game-design.md#rune-standard). A field that does not apply says "none".

Spell Release and Mana stand in for the two basic actions the standard keeps off the action bar (releasing and charging). Until those become basic actions, these two act on spells directly instead of adding behaviors.

### Spell Release (Gebo)

| Field | Value |
| --- | --- |
| Input | Tap: releases every held spell, changing it from build to active. What happens then is up to the spell's behaviors. |
| Needs | A held spell. |
| Behaviors | None. Stands in for the basic release action. |
| Cost | None. |
| Stacking | None. |
| On a group | Each spell. |
| Counter | None. |
| Parameters | None. |

### Mana (Fehu)

| Field | Value |
| --- | --- |
| Input | Tap: creates a spell if none is held. Hold: adds mass (mana) to every held spell and sets its size from that mass with `size = max_size × (1 - e^(-mana_draw_rate × mass))`. The size grows fast at first and approaches `max_size` without ever reaching it: with the default parameters, about 0.38 m after 1 s of charging, 0.47 m after 2 s and 0.49 m after 3 s. |
| Needs | Nothing to create a spell. A held spell to charge it. |
| Behaviors | None. Stands in for the basic charge action and writes `mass` and `size` directly. |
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
| Behaviors | Adds [Impulse](#behaviors), with `speed` set to the speed counted while the key was held and `force` set to this rune's `force`. While active: pushes the spell along its current front with up to `force`, while its speed toward the front is below `speed`. A heavier spell speeds up more slowly. Movement in other directions is left as it is. |
| Cost | Time spent holding. |
| Stacking | Does not add up: each use speeds the spell up toward its own speed, so the spell reaches the highest of them, sooner. |
| On a group | Each spell. |
| Counter | None. |
| Parameters | `min_speed` = 0, `max_speed` = 1000, `rise_time` = 30, `force` = 2000 |

### Sword (Jera)

| Field | Value |
| --- | --- |
| Input | Tap: adds its behavior to every held spell. |
| Needs | A held spell. |
| Behaviors | Adds [SwordShape](#behaviors). On build: morphs the spell's mesh into a sword. |
| Cost | None. |
| Stacking | Replaces the old shape. The latest shape behavior wins. |
| On a group | Each spell. |
| Counter | None. |
| Parameters | None. |

### Spike (Uruz)

| Field | Value |
| --- | --- |
| Input | Tap: adds its behavior to every held spell. |
| Needs | A held spell. |
| Behaviors | Adds [SpikeShape](#behaviors). On build: morphs the spell's mesh into a spike. |
| Cost | None. |
| Stacking | Replaces the old shape. The latest shape behavior wins. |
| On a group | Each spell. |
| Counter | None. |
| Parameters | None. |

### Plunk (Othala)

| Field | Value |
| --- | --- |
| Input | Tap: adds its behavior to every held spell. |
| Needs | A held spell. |
| Behaviors | Adds [ToAnchor](#behaviors) with its default parameters. While active and away from the anchor: turns the spell's front toward the anchor and speeds it up along its front, leaving other movement alone. On reaching the anchor: sets the spell's velocity to zero and stops acting. |
| Cost | None. |
| Stacking | Each use adds another ToAnchor. They turn and speed up the spell together, at their combined turn. |
| On a group | Each spell. |
| Counter | None. |
| Parameters | None. |

### Orbit (Ingwaz)

| Field | Value |
| --- | --- |
| Input | Tap: adds its behavior to every held spell. |
| Needs | A held spell. |
| Behaviors | Adds [OrbitAnchor](#behaviors) with its default parameters. While active and away from the anchor: turns the spell's front toward the anchor and speeds it up along its front, leaving other movement alone. On reaching the anchor: sets the spell's velocity to zero and stops acting. |
| Cost | None. |
| Stacking | Each use adds another OrbitAnchor. They turn and speed up the spell together, at their combined turn. |
| On a group | Each spell. |
| Counter | None. |
| Parameters | None. |

## Behaviors

Every behavior a spell can have. Each row describes what the behavior does in the phases it acts in. Parameters listed without a value are given when the behavior is created.

| Behavior | Phase | What it does | Parameters |
| --- | --- | --- | --- |
| Impulse | Every tick in active | Pushes the spell along its current front with up to `force`, while its speed toward the front is below `speed`, never past it. The speed-up is `force` / mass, so a heavier spell speeds up more slowly. Movement in other directions is left as it is. | `speed`, `force` |
| SwordShape | On entering build | Morphs the spell's mesh into a sword. | None. |
| SpikeShape | On entering build | Morphs the spell's mesh into a spike. | None. |
| ToAnchor | Every tick in active, until the anchor is reached | While the spell does not touch the anchor: turns the spell's front toward the anchor by the shortest rotation, at up to `turn_speed`, and pushes the spell along its current front with up to `force` (speed-up `force` / mass), while its speed toward the front is below `speed`, never past it. Its speed toward the front is also held under an approach cap of 10 × (distance to the anchor in meters)^1.32 (4 at 0.5 m, 10 at 1 m, 25 at 2 m, 84 at 5 m), and any part above the cap is taken off. Velocity in other directions and any other spin are left as they are. On touching the anchor: sets the spell's velocity to zero, removes its own turning speed from the spell's spin, and does nothing more. | `speed` = 10, `force` = 20, `turn_speed` = 10 radians per second |
| OrbitAnchor | Every tick in active, until the anchor is reached | While the spell does not touch the anchor: turns the spell's front toward the anchor by the shortest rotation, at up to `turn_speed`, and pushes the spell along its current front with up to `force` (speed-up `force` / mass), while its speed toward the front is below `speed`, never past it. Its speed toward the front is also held under an approach cap of 10 × (distance to the anchor in meters)^1.32 (4 at 0.5 m, 10 at 1 m, 25 at 2 m, 84 at 5 m), and any part above the cap is taken off. Velocity in other directions and any other spin are left as they are. On touching the anchor: sets the spell's velocity to zero, removes its own turning speed from the spell's spin, and does nothing more. | `speed` = 10, `force` = 20, `turn_speed` = 10 radians per second |
| OnRelease | On entering active (on release) | Moves the spell from the caster's hands to the world, sets its gravity scale to 1 and enables its collider. | None. |
| FaceTarget | Every tick in build; on entering active | While held, swings the spell's front toward its target by the shortest rotation, at up to `turn_speed`, keeping any other spin. On release, removes its own turning speed from the spell's spin, leaving any other spin. | `turn_speed` = 10 radians per second |

## Spells

Every spell starts with these default behaviors, in this order, before any rune's: [OnRelease](#behaviors) and [FaceTarget](#behaviors).

| Property | Starts at | Definition |
| --- | --- | --- |
| Size | 0.01 | Radius of the spell's mesh and collision sphere. |
| Mass | 0.01 | The physics body's `mass`. **For spells, mass = mana and mana = mass:** there is no separate mana property. |
| Density | – | Mass per unit of size. Not stored: computed from mass and size where it is needed. |
| Spin | 0 | Rotation speed. Not stored: read from the physics body's `angular_velocity`. |
| Target | Centered on the spell's global position when it enters the scene tree | A 0.5 m diameter sphere in the world, stored on the spell. It does not move with the spell. |
| Anchor | Centered on the spell's global position when it enters the scene tree | A second 0.5 m diameter sphere in the world, stored on the spell, apart from target. It does not move with the spell. |
| Gravity | 0 | How strongly the spell falls, the physics body's `gravity_scale`. |
| Shape | Orb | The mesh's active blend shape. |

## Characters

| Character | Model | Walk speed | Run speed | Crouch speed | Jump velocity | Turn speed |
| --- | --- | --- | --- | --- | --- | --- |
| Character (player) | Y Bot | 6 | 10 | 5 | 8 | 10 |

The player character carries five slots, and the player controller adds a storage grid of six slots.

> **Testing setup (temporary):** for testing only, the character's slots currently start with Spell Release, Mana, Drive, Sword and Spike, in that order, and the storage grid starts with Plunk and Orbit in its first two cells. This placement is not part of any rune's definition. Runes can be moved between slots at any time.

## Enemies

None yet.

## Levels

| Level | Scene | Contents |
| --- | --- | --- |
| Test level | `src/World/main.tscn` | Sun light, flat terrain, a wall, the player character and its controller. |

## Unused assets

- Models in `src/SourceContent/`: ball, spell, spike and sword (glTF sources for the spell and rune meshes).
