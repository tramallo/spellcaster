class_name Character extends CharacterBody3D

## Parameters
@export var walking_speed: float = 6.0
@export var running_speed: float = 10.0
@export var crouching_speed: float = 5.0
@export var jump_velocity: float = 8.0
@export var rotation_speed: float = 10.0
@export var _animation_change_speed: float = 8.0

## Auxiliars
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
@onready var spellcaster := $Spellcaster
@onready var inventory := $Control/Inventory
@onready var _animations := $y_bot/AnimationTree
@onready var _playback: AnimationNodeStateMachinePlayback = _animations.get("parameters/playback")

## State
var _actions: Dictionary = {}
var crouching: bool = false
var running: bool = false
var _move_blend := Vector2.ZERO

func jump():
	if is_on_floor():
		velocity.y = jump_velocity
		_playback.travel("jump_jump")

func move_towards(direction: Vector3):
	if not is_on_floor():
		return
	direction = direction.normalized()
	
	var speed_x := crouching_speed if crouching else (running_speed if running else walking_speed)
	var speed_z := crouching_speed if crouching else (running_speed if running else walking_speed)
	
	velocity.x = direction.x * speed_x
	velocity.z = direction.z * speed_z

func stop_movement():
	if not is_on_floor():
		return
	velocity.x = move_toward(velocity.x, 0, walking_speed)
	velocity.z = move_toward(velocity.z, 0, walking_speed)

func turn_towards(target: Vector3, delta: float):
	var look_direction = target - global_position
	look_direction.y = 0
	
	if look_direction.length_squared() > 0.001:
		var target_angle = atan2(-look_direction.x, -look_direction.z)
		global_rotation.y = lerp_angle(
			global_rotation.y,
			target_angle,
			rotation_speed * delta
		)

func _update_animations(delta: float):
	var current_animation = _playback.get_current_node()
	
	if is_on_floor():
		if current_animation == "jump_flying" or current_animation == "jump_jump":
			_playback.travel("jump_land")
		elif current_animation == "Movement":
			var speed := Vector2(velocity.x, velocity.z).length()
			if speed > 0:
				_move_blend = _move_blend.lerp(
					Vector2(1.0 if running else 0.5, -1 if crouching else 0),
					_animation_change_speed * delta
				)
			else:
				_move_blend = _move_blend.lerp(
					Vector2(0, -1 if crouching else 0),
					_animation_change_speed * delta
				)
			_animations.set("parameters/Movement/blend_position", _move_blend)
	else:
		if current_animation == "jump_jump" and velocity.y < 0.1:
			_playback.travel("jump_flying")
		elif current_animation == "Movement":
			_playback.travel("jump_flying")

func _apply_gravity(delta):
	if not is_on_floor():
		velocity.y -= _gravity * delta

func set_action(action_index: int, is_pressed: bool, delta: float):
	var slot = inventory.get_child(action_index) as Slot
	assert(slot != null, "Error: Slot is not defined for action N° %d" % action_index)
	
	var item = slot.get_item()
	if item == null:
		return
	
	assert(item.has_method("on_tap"), "Error: Item on slot N° %d doesnt have on_tap() function" % action_index)
	assert(item.has_method("on_hold"), "Error: Item on slot N° %d doesnt have on_hold() function" % action_index)
	assert(item.has_method("on_release"), "Error: Item on slot N° %d doesnt have on_release() function" % action_index)
	
	var action_already_pressed: bool = _actions.get(action_index, false)
	if is_pressed and not action_already_pressed:
		_actions[action_index] = true
		item.on_tap(spellcaster)
	if is_pressed and action_already_pressed:
		item.on_hold(spellcaster, delta)
	if not is_pressed and action_already_pressed:
		_actions.erase(action_index)
		item.on_release(spellcaster)

func clear_actions():
	for action_index in _actions.keys():
		var slot = inventory.get_child(action_index) as Slot
		assert(slot != null, "Error: Slot is not defined for action N° %d" % action_index)
		
		var item = slot.get_item()
		if item == null:
			continue
		
		assert(item.has_method("on_release"), "Error: Item on slot N° %d doesnt have on_release() function" % action_index)
		item.on_release(spellcaster)
	_actions.clear()

func _process(delta):
	_update_animations(delta)

func _physics_process(delta):
	_apply_gravity(delta)
	move_and_slide()

func _notification(event):
	if event == NOTIFICATION_APPLICATION_FOCUS_OUT:
		clear_actions()
