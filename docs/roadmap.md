# Roadmap

Milestones and scope: what the game will include, in what order, and what is out of scope. The project's current state is described in [overview.md](overview.md).

## Milestones

Not defined yet.

## Scope

| Area | Status |
| --- | --- |
| Progression | Not decided yet. |
| Spell damage | Not decided yet. How hard a spell hits is still open. |
| Opponents | Other players and NPCs. |
| Export targets | PC for sure. Other platforms not decided yet. |
| Automated tests | Wanted, to keep the game stable as it grows. |

## Work in progress

Parts of the game that are confirmed but still under construction.

- `NpcController` exists but has no behavior.
- Spell mana is the spell's mass. It sets the orb's size and how fast force-based behaviors speed the spell up.
- A launched spell never ends: nothing executes or dissolves it yet, so it stays in the world. Spells have no sound, damage or explosion visual yet.
- The character's mana reserve, ether and focus are designed in the rune standard but not built yet. Their presentation and balance values are still open.
- Charging mana and releasing a spell are meant to be basic actions that take no slot, but Mana and Spell Release are still runes in action bar slots.
- Only five of the 24 rune icons are used.
- No opponents, no progression and no tests.

## Ideas to explore

Rune ideas proposed but not yet reviewed. Each one still needs a decision before it is added to [content.md](content.md), and its values are placeholders.

| Rune | What it does | Possible cost | Works well with |
| --- | --- | --- | --- |
| Anchor | The spell stays where it is released instead of flying. | None | Delay, Sense, Orbit |
| Sense | Release effects wait until an enemy comes within a radius. | Spell mana per second while waiting | Anchor, Target, Shatter |
| Bounce | The spell bounces off surfaces up to a set number of times. | Spell mana per bounce | Fire, Rotation |
| Shatter | When the spell executes, it breaks into shards that share its leftover mana. | None, it spends what is left | Push, Fire, Density |
| Echo | When the spell ends, a weaker copy is cast again from that point. | The echo carries half the remaining mana | Target, Bounce |
| Tether | Spells cast together are joined by a beam that hurts whatever crosses it. | Spell mana per second per beam | Orbit, Rotation |
| Recall | At the end of its range the spell flies back to the caster, who gets back unspent mana. | None | Target, Orbit, Bounce |
| Swap | Tap again while the spell is active to trade places with it. | Character mana once | Delay, Anchor, Bounce |
| Momentum | The spell adds the caster's own velocity at release. | None | Sliding and jumping |
| Ward | The held spell blocks incoming spells and eats their mana. | Spell mana per hit blocked | Density, Orbit |
| Absorb | The spell eats enemy spells it touches and adds their mana to its own. | It slows down with each spell it eats | Ward, Target |
| Siphon | Damage dealt returns as mana to the caster. | The spell hits for less | Rotation |
| Push | When the spell executes, it knocks the body back. | None | Shatter, Anchor |
| Pull | While active, the spell drags nearby bodies toward it. | Spell mana per second | Anchor, Shatter, Delay |
| Veil | The spell is invisible until it is close to its target. | Spell mana per second while hidden | Delay, Anchor, Target |
| Blood | Charge the spell with health instead of mana. | Character health | High-risk play |
| Sequence | Spells cast together launch one after another instead of all at once. | None | Target |
| Fan | Spells cast together spread in an arc instead of stacking on one line. | None | Bounce |
| Burst | When the spell executes, its leftover mana turns into ether at that spot. | The spell deals less damage | Anchor |
| Drain | A hit takes mana from the opponent's reserve instead of dealing damage. | No damage at all | Target |
| Recycle | When the spell dissolves, its leftover mana returns to the world as ether. Could be a rune or every spell's default ending. | None | Any |
