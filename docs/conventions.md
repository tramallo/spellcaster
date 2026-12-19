# Conventions

This document defines how agents must work on the project. It has three sections, each with a different level of obligation.

## Rules

Strict rules that must be followed at all times when making any change to the project. Every proposed change must comply with all rules before it is presented as a final result.

1. **Understand intent before adding to this document.** A new rule, convention or automation is never written word for word as it was requested. The agent must understand the intent behind it and write it in its own words. If the intent is not clear, the agent must ask for clarification, as many times as needed, until the request is completely unambiguous.

2. **Change only what was explicitly requested, and only after the plan is confirmed.** The agent makes no change to the project (code, scenes, assets, docs, commits, renames, moves or deletions) unless the user explicitly requested it. A direct request such as "fix X" or "add Y" counts. A question such as "can you do X?" is not a request: answer it without changing anything. When a change is requested:
   - Before changing anything, briefly present the plan using whichever visual aid explains it best (a file list, a table, a diagram or a diff preview), and ask for confirmation.
   - One confirmation approves the whole plan. Anything not in the plan is not approved, including related or follow-up changes.
   - If something comes up during the work that would change the plan, stop and explain it before continuing.

   Automations are the only exception: they run without a plan or confirmation, as described in their section.

## Conventions

Common or preferred patterns. The agent must apply them whenever possible, but may skip one when needed, for example when it cannot fit with other conventions or rules in that module.

1. **GDScript naming follows Godot's official style guide.** Names should read the same way as Godot's own API:
   - `snake_case` for functions, variables, parameters and signals. Signals are named in the past tense (`spell_released`).
   - A leading underscore (`_name`) for private functions and variables that are only used inside their own script.
   - `PascalCase` for class names (`class_name`), node names and enum names.
   - `CONSTANT_CASE` for constants and enum values.

   Apply it to all code, existing and new.

2. **Animations are stored as `.tres` resources next to the component that uses them.** Each animation is saved as its own `.tres` within the directory of the component that uses it. Scenes use those files, never clips taken straight from an imported FBX. Original, editable sources (FBX, glTF and similar) live in the shared `src/SourceContent/` folder.

3. **Animation names are built from states, in `PascalCase`.** A state names what the character is doing, such as `StandWalking` or `CrouchIdling`. The shape of the name says how the animation plays, and its loop setting must match:
   - A single state with no separator (`StandIdling`, `JumpFlying`) is a continuous state and loops.
   - Two states joined by an underscore (`StandIdling_CrouchIdling`, `StandWalking_CrouchWalking`) is the one-shot change from the first state to the second, and does not loop.

   The same name is used for the source file, the `.tres` resource and the `AnimationTree` state.

4. **A definition describes only the thing it defines.** Whenever something is defined, in the docs or in code comments (a property, a rune, a behavior, a phase, a term or anything else), the definition says what that thing is and nothing about the other things that use it, change it or are combined with it. It does not name who changes it or how, does not describe another element's behavior, does not list the options or instances that happen to exist, and does not claim guarantees that another element could break. How things relate to each other is written in the definition of whatever connects them (for example, a rune's card describes what that rune does to a property, and the property's definition does not mention the rune). This keeps every definition true no matter how many other elements are added later.

5. **Spell behaviors live in `src/Runes/Behaviors/`.** Every `SpellModifier` script is saved as its own file in that folder.

## Automations

Actions the agent performs without asking or informing the user, unless the automation itself specifies that a report must be made.

1. **Keep the docs in sync with the code.** Whenever a change affects something a document describes (behavior, structure, content, stats, setup or terms), update the affected documents as part of the same change. When a document is added, removed or renamed, update its entry in `AGENTS.md`.
