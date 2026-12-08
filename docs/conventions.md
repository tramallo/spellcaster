# Conventions

This document defines how agents must work on the project. It has three sections, each with a different level of obligation.

## Rules

Strict rules that must be followed at all times when making any change to the project. Every proposed change must comply with all rules before it is presented as a final result.

1. **Understand intent before adding to this document.** A new rule, convention or automation is never written word for word as it was requested. The agent must understand the intent behind it and write it in its own words. If the intent is not clear, the agent must ask for clarification, as many times as needed, until the request is completely unambiguous.

## Conventions

Common or preferred patterns. The agent must apply them whenever possible, but may skip one when needed, for example when it cannot fit with other conventions or rules in that module.

1. **GDScript naming follows Godot's official style guide.** Names should read the same way as Godot's own API:
   - `snake_case` for functions, variables, parameters and signals. Signals are named in the past tense (`spell_released`).
   - A leading underscore (`_name`) for private functions and variables that are only used inside their own script.
   - `PascalCase` for class names (`class_name`), node names and enum names.
   - `CONSTANT_CASE` for constants and enum values.

   Apply it to all code, existing and new.

## Automations

Actions the agent performs without asking or informing the user, unless the automation itself specifies that a report must be made.

1. **Keep the docs in sync with the code.** Whenever a change affects something a document describes (behavior, structure, content, stats, setup or terms), update the affected documents as part of the same change. When a document is added, removed or renamed, update its entry in `AGENTS.md`.
