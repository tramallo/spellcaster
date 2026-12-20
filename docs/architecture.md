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
  PlayerController/    Player camera, input, hotbar and inventory UI
  Runes/               Rune items (scenes, Scripts/, Assets/) and spell behaviors (Behaviors/)
  SourceContent/       Original editable source files (FBX, glTF)
  Spell/               Spell, Spellcaster and SpellModifier
  World/               Main scene and global autoloads
```

Each system has its own folder holding its scene (`.tscn`), its script (`.gd`) and, when needed, an `Assets/` subfolder.

## Systems

### Character (`src/Character/`)

`Character` (a `CharacterBody3D`) is the body that exists in the world. It moves, jumps, crouches, turns and animates itself, and it owns a `Spellcaster`. It does not read input. Instead, it exposes the methods `move_towards`, `turn_towards` and `set_state`, and the `crouching`, `running` and `jumping` state flags, for whatever drives it.

Animations use the Y Bot model with an `AnimationTree` state machine. Its looping states are `StandIdling`, `StandWalking`, `StandRunning`, `CrouchIdling`, `CrouchWalking`, `JumpFlying`, `SlidingLow` and `SlidingHigh`, and one-shot change states connect them: `StandIdling_CrouchIdling`, `CrouchIdling_StandIdling`, `StandWalking_CrouchWalking`, `CrouchWalking_StandWalking`, `CrouchIdling_CrouchWalking`, `CrouchWalking_CrouchIdling`, `StandIdling_StandWalking`, `StandWalking_StandIdling`, `StandWalking_StandRunning`, `StandRunning_StandWalking`, `StandIdling_StandRunning`, `StandRunning_StandIdling`, `StandIdling_JumpFlying`, `StandWalking_JumpFlying`, `StandRunning_JumpFlying`, `JumpFlying_StandIdling`, `JumpFlying_StandWalking`, `JumpFlying_StandRunning`, `StandRunning_SlidingLow`, `StandWalking_SlidingLow`, `StandWalking_SlidingHigh`, `JumpFlying_SlidingLow`, `JumpFlying_SlidingHigh`, `SlidingLow_StandIdling`, `SlidingLow_StandWalking`, `SlidingLow_StandRunning`, `SlidingHigh_StandIdling`, `SlidingHigh_StandWalking` and `SlidingHigh_StandRunning`. The two sliding states are held poses: `SlidingLow` is a deep slide and `SlidingHigh` a half-risen one. All clips play in place: the character's physics moves the body, so jumps carry no root motion.

The take-off clips (`StandIdling_JumpFlying`, `StandWalking_JumpFlying` and `StandRunning_JumpFlying`) call `_apply_jump_force` from a method track, which sets the upward velocity when the feet leave the ground. `StandWalking`, `StandIdling_StandWalking`, `StandRunning` and `CrouchWalking` set `move_speed` (7, 7, 15 and 5) with a `set_state` method key at 0 s. Four change clips set `move_speed` to 0 partway through: `StandWalking_JumpFlying` and `StandRunning_JumpFlying` at 0.167 s, and `StandRunning_SlidingLow` and `StandWalking_SlidingHigh` at 0.083 s. Every other clip keeps the last speed set. Landing from `JumpFlying` with movement input depends on the horizontal speed. Above 15 it goes to `JumpFlying_SlidingLow`, whether walking or running. At 15 or less, running goes to `JumpFlying_StandRunning`, while walking goes to `JumpFlying_SlidingHigh` above 7 and to `JumpFlying_StandWalking` otherwise. `SlidingHigh` goes to `SlidingHigh_StandIdling` once the horizontal speed drops to 1 or less. `Character._predict_land_time()` sweeps the capsule along the current velocity and gravity and returns the seconds until it hits something, or `INF` if nothing is hit within 3 s. The state machine does not use it yet.

### Controllers (`src/PlayerController/`, `src/NpcController/`)

Controllers drive a `Character` and are separate from it, so the same character can be controlled by the player or by AI.

- `PlayerController` owns the camera rig (`SpringArm3D`, `Camera3D` and an aim `RayCast3D`), the crosshair and the slot UI: a `Hotbar` of six slots (`Slot1` to `Slot6`, bound to `action_0` to `action_5`) and an `Inventory` storage grid of six slots. Each physics frame it reads `Keyboard.actions`, moves the character, turns it toward the far end of the camera ray, sets its `crouching`, `running` and `jumping` flags, runs the hotbar actions and the basic actions, and points the spellcaster's aim ray at whatever the camera ray hits.
  - **Hotbar actions.** It keeps the item each held action key started in `_active_actions`. When a key goes down it calls that slot's item with `on_tap`, while the key stays down and the slot still holds the same item it calls `on_hold`, and when the key goes up (or the slot's item changes) it calls `on_release`. Every callback gets the character's spellcaster. While the mouse is not captured, no actions run and every active one is released.
  - **Basic actions.** While the mouse is captured, holding the left mouse button calls `spellcaster.cast(delta)` each physics frame, and holding the right mouse button calls `spellcaster.release_spells()`. They take no slot.
- `NpcController` is a placeholder for AI-controlled characters, with no behavior yet.

### Inventory (`src/Inventory/`)

- `Slot` (a `Button`) holds at most one `Item` inside its `Container` child, and offers `put_item`, `take_item`, `get_item` and `set_selected`. An item placed as a direct child in the editor is moved into the container on load.
- `Item` (a `Control`) is the base class for anything that can be placed in a slot. It defines the callbacks `on_tap(spellcaster)`, `on_hold(spellcaster, delta)` and `on_release(spellcaster)`, which do nothing by default.

### Runes (`src/Runes/`)

Each rune is an `Item` scene (an icon and a `Label` with the rune's name, plus extra UI if needed) whose script overrides the callbacks to act on the spells in `spellcaster.held_spells`. The callbacks cover the rune's Input. Everything a rune does to a spell is a `SpellModifier` it adds as a child of each spell. Each modifier is its own script with a `class_name` in `Behaviors/`, so any rune can create it by name: Drive adds `Impulse`, Sword adds `SwordShape`, Spike adds `SpikeShape` and Plunk adds `ToAnchor`. Rune scenes are at the folder root, their scripts are in `Scripts/`, behaviors are in `Behaviors/`, and icons and models are in `Assets/`.

### Spell (`src/Spell/`)

- `Spell` (a `RigidBody3D`) holds the spell's state: `size`, `target`, `anchor` and `phase`, which also tells whether it has been released. Its mana is the body's own `mass` (for spells, mass = mana). Density and spin have no property: a consumer computes density from `mass` and `size`, and reads spin from the body's `angular_velocity`. Setting `size` scales both the mesh and the collision sphere. The mesh has blend shapes, and `set_shape(name)` tweens to the named one over 0.25 s. The orb look comes from the `mana_orb.gdshader` shader.
  - **Target and anchor.** `target` and `anchor` are the `Target` and `Anchor` child nodes: each an `Area3D` with a 0.5 m diameter sphere `CollisionShape3D` and no mesh. Both have `top_level` on, so they keep their own place in the world and don't move with the spell, and both are placed at the spell's global position in `_ready`. They are on no collision layer and not monitorable, so nothing else detects them, and they watch layer 1.
  - **Phases.** `phase` is one of `Phase.BUILD`, `ACTIVE`, `EXECUTE` or `DISSOLVE`. A spell starts in build, the phase it stands in while held. `release()` changes it from build to active and calls `on_active` on every modifier, so `on_active` is what behaviors use to act on release. Release is a change, not a phase. While active, behaviors decide when the spell ends: one calls `execute(body)`, which enters execute and calls `on_execute`, or `dissolve()`, which enters dissolve and calls `on_dissolve`. Neither frees the spell. The spell itself never calls either. Every physics tick, the spell calls the current phase's `at_` method on every modifier, in order, and stops for that tick if a behavior changes the phase or ends the spell.
  - **Default behaviors.** A spell's default behaviors are added by `Spellcaster.cast()` when it creates the spell, before the spell enters the tree, so they are its first modifiers and run before any behavior added later. Their scripts are in `src/Runes/Behaviors/`.
  - **Spin.** The scene starts with mass 0.01 (Godot does not allow 0), gravity scale 0.01 and an enabled collider, and has no friction, angular damp mode Replace with 0 damp, and Can Sleep off, so the body itself does not slow its spin.
- `FaceTarget` (`src/Runes/Behaviors/FaceTarget.gd`) is a default behavior, created with `FaceTarget.new()`. Each `at_build` tick it takes the angle and the axis of the shortest turn from the spell's front to `target`'s global position, and a wanted spin of `turn_gain` (an export, 10 per second) times that angle around that axis. It takes the spell's tipping spin (its `angular_velocity` minus the part along the front) and calls `apply_torque` with the spell's inertia (the inverse of `inverse_inertia_tensor` from the body's direct state) times `(wanted − tipping) × rate`, where `rate` is `steer` (an export, 40 per second) capped at `1 / delta`. The wanted spin shrinks with the angle, so the front slows down as it lines up and stops on the target, and every spell turns the same way whatever its mass or size. Spin around the front is not touched. If the spell has no inertia, it applies nothing. It does nothing on entering active.
- `Impulse` (`src/Runes/Behaviors/Impulse.gd`) is created with `Impulse.new(speed, force)`. Each `at_active` tick it takes the spell's front (`-global_basis.z`), and if the velocity along it is below `speed`, calls `apply_central_force` along the front with the smaller of `force` and the force that would reach `speed` exactly in that tick (`(speed - forward_speed) * mass / delta`), so it never pushes past `speed`. The speed-up is `force / mass`, so heavier spells speed up more slowly. It leaves velocity in other directions untouched.
- `FollowCaster` (`src/Runes/Behaviors/FollowCaster.gd`) is a default behavior, after `FaceTarget`, created with `FollowCaster.new(spellcaster)`. It has `spellcaster`, `speed_gain` (100 per second) and `steer` (20 per second) properties. Each `at_build` tick, if `spellcaster` is set, it takes a wanted velocity of `speed_gain` times the offset from the spell to the spellcaster, and calls `apply_central_force` with `(wanted − linear_velocity) × mass × rate`, where `rate` is `steer` capped at `1 / delta` so the velocity is never pushed past the wanted one in one tick. Because the force is scaled by mass, every spell follows the same way. The wanted speed shrinks with distance, so the spell slows down as it arrives and settles on the spellcaster. With the current values it overshoots slightly and wobbles before settling. It never turns the spell.
- `ToAnchor` (`src/Runes/Behaviors/ToAnchor.gd`) is created with `ToAnchor.new()` and has a `force` property. Each `at_active` tick it calls `apply_central_force` with `force` along the direction from the spell to `anchor`'s global position. It has no target speed and no stop, so the spell keeps being pulled toward the anchor, at `force / mass`, for as long as it is active. It never turns the spell.
- `SpellModifier` (a `Node`) is one behavior on a spell. Its methods are empty by default. `on_build`, `on_active`, `on_execute` and `on_dissolve` run once when the spell enters that phase. `at_build`, `at_active`, `at_execute` and `at_dissolve` run every physics tick while the spell is in that phase. `on_build` runs from `_ready`, as soon as the modifier is added to a spell. The spell's modifier children, in tree order, are its behaviors in the order they were added.
- `Spellcaster` (a `Node3D` attached to the character) is a helper that manages spells and has no mana. The spells being built are children of the world returned by `World.get_world()`, and the spellcaster keeps a reference to each in `held_spells` until release. `release_spells()` releases them all and clears that list. `cast(delta)` creates a spell from `Spell.tscn` at the spellcaster's position and adds it to the world when none is held; otherwise it adds `mana_draw_rate × delta` to each held spell's mass and sets its size to `standard_spell_size × (1 - e^(-mana_draw_rate × mass))` (exports: `standard_spell_size` 0.5, `mana_draw_rate` 1.2 per second). `cast()` gives each new spell its default behaviors, `FaceTarget` and then `FollowCaster` with itself as the spellcaster. Every frame it moves each held spell's `target` to its `AimRay` target.

### World (`src/World/`)

- `World` (autoload) returns the current scene root.
- `Keyboard` (autoload) turns raw key events into the `actions` dictionary (movement, run, jump, crouch and `action_0` to `action_5`, on keys 1 to 6), using physical key codes and ignoring key repeats. Every action resets when the window loses focus.

## Data flow

```
Keyboard (autoload) ─┐
                     ├─> PlayerController ──> Hotbar Slot ──> Item (rune)
Mouse buttons ───────┘        │                                    │
                              ├─ moves ──> Character               │
                              │                                    │
                              └─ aims, cast ──> Spellcaster <──────┘
                                                    │
                                                    └─ release ──> Spell in World
```
