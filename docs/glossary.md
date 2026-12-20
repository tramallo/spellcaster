# Glossary

Terms used in the game and the codebase, in alphabetical order.

| Term | Meaning |
| --- | --- |
| Action bar | The hotbar. |
| Aim point | The point the crosshair is aiming at. |
| Anchor | A second 0.5 m diameter sphere in the world, stored on a spell, apart from its target. |
| Basic action | An action every spellcaster can do without a rune or a slot: Cast or Release. |
| Behavior | One thing a spell does, run in one of the spell's phases. Property changes are behaviors too. In code, a `SpellModifier`. |
| Cast | The basic action that creates a spell when none is held and charges held spells with mana. |
| Character | A body in the world that can move, animate and cast. |
| Controller | What drives a character. |
| Default behavior | A behavior every spell starts with. |
| Density | A spell's mass per unit of size. Calculated, never stored. |
| Dissolve | The phase in which a spell ends without executing. |
| Ether | Energy in the environment. Designed, not built yet. |
| Execute | The phase in which a spell carries out its effect. |
| Hold | Keeping an action key pressed. |
| Hotbar | The six slots of the player controller that are bound to keys 1 to 6. |
| Inventory | The storage grid of slots a controller carries, apart from its hotbar. |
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
| Spellcaster | The part of a character that creates, charges and holds the spells being built, as its child nodes, and releases them. It has no mana. |
| Spell modifier | A `SpellModifier` node: one behavior on a spell, a child of the spell. |
| Spin | A spell's rotation speed, read from its physics body. |
| Tap | Pressing an action key. |
| Target | A 0.5 m diameter sphere in the world, stored on a spell. |
