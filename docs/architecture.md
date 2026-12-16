# Architecture

How the code is organized: the engine setup, the folder structure, and the systems and how they connect.

## Engine

- Godot 4.7, scripts in GDScript.
- Renderer: GL Compatibility.
- Main scene: `src/World/main.tscn`.
- Autoloads (global singletons): `World` (`src/World/World.gd`) and `Keyboard` (`src/World/Keyboard.gd`).

## Folder structure

```
AGENTS.md              Documentation index
project.godot          Godot project settings
docs/                  Documentation
src/
  Character/           Character body, animations (.tres in Assets/Animations/) and model
  Inventory/           Slot and Item base classes
  NpcController/       AI controller (placeholder)
  PlayerController/    Player camera, input and inventory UI
  Runes/               Rune items (scenes, Scripts/, Assets/)
  SourceContent/       Original editable source files (FBX, glTF)
  Spell/               Spell, Spellcaster and SpellModifier
  World/               Main scene and global autoloads
```

Each system has its own folder holding its scene (`.tscn`), its script (`.gd`) and, when needed, an `Assets/` subfolder.

## Systems

### Character (`src/Character/`)

`Character` (a `CharacterBody3D`) is the body that exists in the world. It moves, jumps, crouches, turns and animates itself, and it owns a `Spellcaster` and an inventory of slots. It does not read input. Instead, it exposes methods that a controller calls: `move_towards`, `turn_towards`, `set_state`, `set_action` and `clear_actions`. The controller also sets the `crouching`, `running` and `jumping` state flags directly.

Animations use the Y Bot model with an `AnimationTree` state machine. Its looping states are `StandIdling`, `StandWalking`, `StandRunning`, `CrouchIdling`, `CrouchWalking`, `JumpFlying`, `SlidingLow` and `SlidingHigh`, and one-shot change states connect them: `StandIdling_CrouchIdling`, `CrouchIdling_StandIdling`, `StandWalking_CrouchWalking`, `CrouchWalking_StandWalking`, `CrouchIdling_CrouchWalking`, `CrouchWalking_CrouchIdling`, `StandIdling_StandWalking`, `StandWalking_StandIdling`, `StandWalking_StandRunning`, `StandRunning_StandWalking`, `StandIdling_StandRunning`, `StandRunning_StandIdling`, `StandIdling_JumpFlying`, `StandWalking_JumpFlying`, `StandRunning_JumpFlying`, `JumpFlying_StandIdling`, `JumpFlying_StandWalking`, `JumpFlying_StandRunning`, `StandRunning_SlidingLow`, `StandWalking_SlidingLow`, `StandWalking_SlidingHigh`, `JumpFlying_SlidingLow`, `JumpFlying_SlidingHigh`, `SlidingLow_StandIdling`, `SlidingLow_StandWalking`, `SlidingLow_StandRunning`, `SlidingHigh_StandIdling`, `SlidingHigh_StandWalking` and `SlidingHigh_StandRunning`. The two sliding states are held poses: `SlidingLow` is a deep slide and `SlidingHigh` a half-risen one. All clips play in place: the character's physics moves the body, so jumps carry no root motion.

The take-off clips (`StandIdling_JumpFlying`, `StandWalking_JumpFlying` and `StandRunning_JumpFlying`) call `_apply_jump_force` from a method track, which sets the upward velocity when the feet leave the ground. `StandWalking`, `StandIdling_StandWalking`, `StandRunning` and `CrouchWalking` set `move_speed` (7, 7, 15 and 5) with a `set_state` method key at 0 s. Four change clips set `move_speed` to 0 partway through: `StandWalking_JumpFlying` and `StandRunning_JumpFlying` at 0.167 s, and `StandRunning_SlidingLow` and `StandWalking_SlidingHigh` at 0.083 s. Every other clip keeps the last speed set. Landing from `JumpFlying` with movement input depends on the horizontal speed. Above 15 it goes to `JumpFlying_SlidingLow`, whether walking or running. At 15 or less, running goes to `JumpFlying_StandRunning`, while walking goes to `JumpFlying_SlidingHigh` above 7 and to `JumpFlying_StandWalking` otherwise. `SlidingHigh` goes to `SlidingHigh_StandIdling` once the horizontal speed drops to 1 or less. `Character._predict_land_time()` sweeps the capsule along the current velocity and gravity and returns the seconds until it hits something, or `INF` if nothing is hit within 3 s. The state machine does not use it yet.

`set_action` keeps track of which action keys are pressed and calls the item in the matching slot with `on_tap`, `on_hold` or `on_release`. `clear_actions` releases every active action, and runs when the window loses focus.

### Controllers (`src/PlayerController/`, `src/NpcController/`)

Controllers drive a `Character` and are separate from it, so the same character can be controlled by the player or by AI.

- `PlayerController` owns the camera rig (`SpringArm3D`, `Camera3D` and an aim `RayCast3D`), the crosshair and the inventory UI. Each physics frame it reads `Keyboard.actions`, moves and turns the character, forwards the five action keys, and points the spellcaster's aim ray at whatever the camera ray hits.
- `NpcController` is a placeholder for AI-controlled characters, with no behavior yet.

### Inventory (`src/Inventory/`)

- `Slot` (a `Button`) holds at most one `Item` inside its `Container` child, and offers `put_item`, `take_item`, `get_item` and `set_selected`. An item placed as a direct child in the editor is moved into the container on load.
- `Item` (a `Control`) is the base class for anything that can be placed in a slot. It defines the callbacks `on_tap(spellcaster)`, `on_hold(spellcaster, delta)` and `on_release(spellcaster)`, which do nothing by default.

### Runes (`src/Runes/`)

Each rune is an `Item` scene (an icon, plus extra UI if needed) whose script overrides the callbacks to act on the spells from `spellcaster.get_spells()`. The callbacks cover the rune's Input. Everything a rune does to a spell is a `SpellModifier` it adds as a child of each spell (Sword and Spike each define their own modifier inside their script). Mana, Spell Release and Drive still write spell properties directly, as described in [content.md](content.md#runes). Rune scenes are at the folder root, their scripts are in `Scripts/` (except `Spike.gd`, which is at the root), and icons and models are in `Assets/`.

### Spell (`src/Spell/`)

- `Spell` (a `RigidBody3D`) holds the spell's state: `size`, `mana`, `speed`, `release_time` and `aim_point`. Density and spin have no property: a consumer computes density from `mana` and `size`, and reads spin from the body's `angular_velocity`. Setting `size` scales both the mesh and the collision sphere. The mesh has blend shapes, and `set_shape(name)` tweens to the named one over 0.25 s. The orb look comes from the `mana_orb.gdshader` shader.
  - **Moments.** `release()` reparents the spell to the world, launches it along its forward direction at `speed`, enables gravity and collision, then calls `on_release` on its modifiers. While released, `_physics_process` calls `on_active` every frame and dissolves the spell once its `mana` is 0 or less. The first body it hits calls `execute(body)`, which calls `on_execute`, plays the impact sound and frees the spell. `dissolve()` calls `on_dissolve` and frees it.
  - **Holding back.** Before moving to release, execute or dissolve, the spell asks each modifier `is_holding_back(spell)`. While any says yes, that moment waits and is retried every physics frame, and the spell stays in its current moment (active behaviors keep running).
  - **Aiming and spin.** While held, `_integrate_forces()` turns the spell's front toward `aim_point` with the shortest rotation and leaves `angular_velocity` untouched. The scene has no friction, angular damp mode Replace with 0 damp, and Can Sleep off, so spin is kept exactly as set.
- `SpellModifier` (a `Node`) is one behavior on a spell. It has one empty method per moment (`on_build`, `on_release`, `on_active`, `on_execute`, `on_dissolve`) and `is_holding_back`. `on_build` runs from `_ready`, as soon as the modifier is added to a spell. The spell's modifier children, in tree order, are its behaviors in the order they were added. A rune defines its modifiers as inner classes in its own script.
- `Spellcaster` (a `Node3D` attached to the character) is a helper that manages spells and has no mana. The spells being built are its own children: `get_spells()` lists them, `add_spell(spell)` adds one and `release_spells()` releases them all. Every frame it sets each held spell's `aim_point` to its `AimRay` target.

### World (`src/World/`)

- `World` (autoload) returns the current scene root, where released spells are placed.
- `Keyboard` (autoload) turns raw key events into the `actions` dictionary (movement, run, jump, crouch and `action_0` to `action_4`), using physical key codes and ignoring key repeats. Every action resets when the window loses focus.

## Data flow

```
Keyboard (autoload) ──> PlayerController ──> Character ──> Slot ──> Item (rune)
                              │                   │                    │
                              └─ aims ──> Spellcaster <────────────────┘
                                              │
                                              └─ release ──> Spell in World
```
