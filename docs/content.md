# Content

The game's content and its stats: runes, spells, characters, enemies and levels. How these work in play is described in [game-design.md](game-design.md).

## Runes

| Rune | Icon | Tap | Hold | Release | Parameters |
| --- | --- | --- | --- | --- | --- |
| Spell Release | Gebo | Launches the held spell toward the aim point at its speed. The spell then falls under gravity, collides with the world and plays an explosion sound on impact. | – | – | – |
| Mana | Fehu | Creates a spell if none is held | Adds mana. The spell's size follows the mana on a smooth curve. | – | `mana_draw_rate` = 1.2 per second, `max_size` = 0.5 |
| Drive | Isa | Sets up its speed bar | Raises speed toward the maximum | Resets its speed bar | `min_speed` = 0, `max_speed` = 1000, `rise_time` = 30 |
| Sword | Jera | Morphs the spell into a sword | – | – | – |
| Spike | Uruz | Morphs the spell into a spike | – | – | – |

## Spells

| Property | Starts at | Changed by | Effect |
| --- | --- | --- | --- |
| Size | 0.01 | Mana (hold) | Radius of the mesh and collision sphere, worked out from mana. Grows fast at first, then slows smoothly toward 0.5 m without ever reaching it. |
| Mana | 0 | Mana (hold) | Total mana charged. Keeps growing at the same rate after the size levels off. Sets the spell's size. |
| Speed | 0 | Drive (hold) | Launch speed on release. |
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
