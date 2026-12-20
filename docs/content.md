# Content

The game's content and its stats: runes, behaviors, spells, characters, enemies and levels. How these work in play is described in [game-design.md](game-design.md).

## Basic actions

Basic actions are what every spellcaster can do. They take no slot and add no behaviors.

| Action | Input | Effect |
| --- | --- | --- |
| Cast | Hold the left mouse button | Creates a spell at the spellcaster if none is held. While held, each physics frame adds `mana_draw_rate × delta` mass (mana) to every held spell and sets its size with `size = standard_spell_size × (1 - e^(-mana_draw_rate × mass))`. The size grows fast at first and approaches `standard_spell_size` without ever reaching it: with the default parameters, about 0.38 m after 1 s of casting, 0.47 m after 2 s and 0.49 m after 3 s. Parameters: `mana_draw_rate` = 1.2 per second, `standard_spell_size` = 0.5. No cost yet: casting will draw from the character's mana reserve once ether exists. |
| Release | Hold the right mouse button | Releases every held spell, changing it from build to active. What happens then is up to the spell's behaviors. |

## Runes

Every rune is written as a card with the seven fields of the rune standard, described in [game-design.md](game-design.md#rune-standard). A field that does not apply says "none".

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
| Behaviors | Adds [ToAnchor](#behaviors) with its default parameters. While active: pushes the spell straight toward the anchor with a constant force, without turning it, leaving other movement alone. |
| Cost | None. |
| Stacking | Each use adds another ToAnchor. Their forces add up. |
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
| ToAnchor | Every tick in active | Pushes the spell straight toward the anchor with `force` (speed-up `force` / mass). The spell is not turned. | `force` = 20 |
| FaceTarget | Every tick in build | While held, turns the spell's front toward its target around the axis of the shortest rotation, with a wanted spin of `turn_gain` × the angle, so it slows down as it lines up and stops on the target. It pushes only the spin that tips the front toward that wanted spin, at `steer` per second, scaled by inertia so every spell turns the same way whatever its mass or size. Spin around the front is left as it is. | `turn_gain` = 10 per second, `steer` = 40 per second |
| FollowCaster | Every tick in build | While held, steers the spell toward its spellcaster: it pushes the spell's velocity toward a wanted velocity straight at the spellcaster, of `speed_gain` × the distance to it, at `steer` per second, scaled by mass so every spell follows the same way. The spell slows down as it arrives and stops on the spellcaster. The spell is not turned. | `spellcaster`, `speed_gain` = 100 per second, `steer` = 20 per second |

## Spells

Every spell starts with these default behaviors, in this order, before any rune's: [FaceTarget](#behaviors) and [FollowCaster](#behaviors).

| Property | Starts at | Definition |
| --- | --- | --- |
| Size | 0.01 | Radius of the spell's mesh and collision sphere. |
| Mass | 0.01 | The physics body's `mass`. **For spells, mass = mana and mana = mass:** there is no separate mana property. |
| Density | – | Mass per unit of size. Not stored: computed from mass and size where it is needed. |
| Spin | 0 | Rotation speed. Not stored: read from the physics body's `angular_velocity`. |
| Target | Centered on the spell's global position when it enters the scene tree | A 0.5 m diameter sphere in the world, stored on the spell. It does not move with the spell. |
| Anchor | Centered on the spell's global position when it enters the scene tree | A second 0.5 m diameter sphere in the world, stored on the spell, apart from target. It does not move with the spell. |
| Gravity | 0.01 | How strongly the spell falls, the physics body's `gravity_scale`. |
| Shape | Orb | The mesh's active blend shape. |

## Characters

| Character | Model | Walk speed | Run speed | Crouch speed | Jump velocity | Turn speed |
| --- | --- | --- | --- | --- | --- | --- |
| Character (player) | Y Bot | 6 | 10 | 5 | 8 | 10 |

The player controller carries a hotbar of six slots, bound to keys 1 to 6, and a storage grid of six slots.

> **Testing setup (temporary):** for testing only, the hotbar currently starts with Drive, Sword and Plunk in its first three slots, its other three slots and the storage grid start empty, and Spike is not placed in any slot. This placement is not part of any rune's definition. Runes can be moved between slots at any time.

## Enemies

None yet.

## Levels

| Level | Scene | Contents |
| --- | --- | --- |
| Test level | `src/World/main.tscn` | Sun light, flat terrain, a wall, the player character and its controller. |

## Unused assets

- Models in `src/SourceContent/`: ball, spell, spike and sword (glTF sources for the spell and rune meshes).
