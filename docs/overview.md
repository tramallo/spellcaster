# Spellcaster

Spellcaster is a third-person 3D game built with Godot, where the player builds spells by combining runes. Each rune does its own thing to the spell, such as feeding it mana, changing its shape or behavior.

## Concept

Spellcasting is the center of the game. Spells are not picked from a fixed list: the player assembles each one in real time, and the order, timing and length of each rune press decide what comes out. The rune set is the player's toolbox, and rearranging it in the inventory changes which spells they can build.

## Current state

The project is an early prototype. It has one test level and one playable character that can move, run, crouch, jump and aim from an over-the-shoulder camera. An inventory with a five-slot action bar holds the five runes that exist so far. Released spells fly with physics and end on their first hit, but don't have gameplay effects yet. Runes follow a shared standard: everything a rune does to a spell is a behavior that runs in one of the spell's phases or on its release. There are no enemies or progression yet.

## Technology

Godot 4.7 with GDScript and the GL Compatibility renderer. Character models and animations come from the Y Bot set.
