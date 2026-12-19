# Glossary

Terms used in the game and the codebase, in alphabetical order.

| Term | Meaning |
| --- | --- |
| Action bar | The first five slots of a character's inventory. |
| Aim point | The point the crosshair is aiming at. |
| Anchor | A second 0.5 m diameter sphere in the world, stored on a spell, apart from its target. |
| Behavior | One thing a spell does, run in one of the spell's phases. Property changes are behaviors too. In code, a `SpellModifier`. |
| Character | A body in the world that can move, animate and cast. |
| Controller | What drives a character. |
| Default behavior | A behavior every spell starts with. |
| Density | A spell's mass per unit of size. Calculated, never stored. |
| Dissolve | The phase in which a spell ends without executing. |
| Ether | Energy in the environment. Designed, not built yet. |
| Execute | The phase in which a spell carries out its effect. |
| Hold | Keeping an action key pressed. |
| Inventory | The set of slots a character or controller carries. |
| Item | Anything that can be placed in a slot. |
| Mana | The game's energy resource. For spells, mana = mass. |
| Mass | A physics body's mass. For spells, mass = mana. |
| Phase | A stage of a spell's life that the spell is in. |
| Release | Letting go of an action key. Also, changing a spell from build to active. |
| Rune | An item used to build a spell. |
| Rune card | The seven-field definition every rune is written as. |
| Shape | The form of a spell's mesh: its active blend shape. |
| Slot | A container that holds one item. |
| Spell | What a caster builds by using runes. |
| Spellcaster | The part of a character that holds the spells being built, as its child nodes, and releases them. It has no mana. |
| Spell modifier | A `SpellModifier` node: one behavior on a spell, a child of the spell. |
| Spin | A spell's rotation speed, read from its physics body. |
| Tap | Pressing an action key. |
| Target | A 0.5 m diameter sphere in the world, stored on a spell. |
