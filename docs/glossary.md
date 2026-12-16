# Glossary

Terms used in the game and the codebase, in alphabetical order.

| Term | Meaning |
| --- | --- |
| Action bar | The first five slots of a character's inventory, bound to keys 1 to 5. |
| Aim point | The point the crosshair is aiming at, where the character faces and spells are sent. |
| Behavior | Something a rune adds to a spell, which runs in one of the spell's phases. Property changes are behaviors too. In code, a `SpellModifier`. |
| Character | A body in the world that can move, animate and cast. It is driven by a controller. |
| Controller | What drives a character: the player (`PlayerController`) or AI (`NpcController`). |
| Default behavior | A behavior every spell starts with, before any rune adds its own: `OnRelease`, `ExecuteOnHit`, `ManaDrain` and `DissolveWhenEmpty`. |
| Density | A spell's mana per unit of size. Calculated, never stored. |
| Dissolve | The phase in which a spell ends without executing, for example when its mana runs out. |
| Ether | Energy in the environment, the only way to refill a character's mana reserve. Designed, not built yet. |
| Execute | The phase in which a spell carries out its effect, such as hitting a body. |
| Hold | Keeping an action key pressed. Runes act on it every frame. |
| Inventory | The set of slots a character or controller carries. |
| Item | Anything that can be placed in a slot. Runes are items. |
| Mana | The energy charged into a spell. Also the base cost of every rune. |
| Phase | Where a spell is in its life: build while held, active once released, and execute or dissolve as it ends. Release is the change from build to active, not a phase. |
| Release | Letting go of an action key. Also, launching a spell into the world. |
| Rune | An item the caster uses to build a spell. Every rune is defined by the seven fields of the rune card (Input, Needs, Behaviors, Cost, Stacking, On a group, Counter), and everything it does to a spell is a behavior. |
| Rune card | The seven-field definition every rune is written as. |
| Shape | The form of a spell's mesh (orb, sword, spike), changed by runes. |
| Slot | A container that holds one item. |
| Spell | What a caster builds by using runes. Today spells are built in the caster's hands and launched as projectiles. |
| Spellcaster | The part of a character that holds the spells being built, as its child nodes, and releases them. It has no mana. |
| Spell modifier | A `SpellModifier` node: one behavior on a spell, a child of the spell. |
| Spin | A spell's rotation speed, read from its physics body. |
| Tap | Pressing an action key. Items act on it once. |
