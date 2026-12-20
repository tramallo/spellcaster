class_name Character extends CharacterBody3D

## Parameters
@export var jump_velocity: float = 8.0
@export var rotation_speed: float = 10.0
@export var acceleration := 40.0
@export var deceleration := 10.0
@export var air_control := 0.2

## Auxiliars
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
@onready var spellcaster := $Spellcaster
@onready var _collider := $Collider

## State
@export var crouching: bool = false
@export var running: bool = false
@export var jumping: bool = false
@export var move_direction := Vector2.ZERO
@export var move_speed: float = 0.0
@export var can_move: bool = true
@export var can_jump: bool = true
@export var can_turn: bool = true

func set_state(move_direction: Variant, move_speed: Variant, can_move: Variant, can_jump: Variant, can_turn: Variant):
	if move_direction is Vector3:
		self.move_direction = Vector2(move_direction.x, move_direction.z)
	if move_speed is float:
		self.move_speed = move_speed
	if can_move is bool:
		self.can_move = can_move
	if can_jump is bool:
		self.can_jump = can_jump
	if can_turn is bool:
		self.can_turn = can_turn

func move_towards(direction: Vector3):
	if not can_move:
		return
	move_direction = Vector2(direction.x, direction.z).normalized()

func turn_towards(target: Vector3, delta: float):
	if not can_turn:
		return
	
	var look_direction = target - global_position
	look_direction.y = 0
	
	if look_direction.length_squared() > 0.001:
		var target_angle = atan2(-look_direction.x, -look_direction.z)
		global_rotation.y = lerp_angle(
			global_rotation.y,
			target_angle,
			rotation_speed * delta
		)

func _apply_jump_force():
	velocity.y = jump_velocity

func _apply_movement(delta: float):
	var target_movement := Vector2(move_direction.x, move_direction.y) * move_speed
	var current_movement := Vector2(velocity.x, velocity.z)
	var rate := acceleration if target_movement.length() > current_movement.length() else deceleration
	if not is_on_floor():
		rate *= air_control
	var new_movement = current_movement.move_toward(target_movement, rate * delta)
	velocity.x = new_movement.x
	velocity.z = new_movement.y

func _apply_gravity(delta):
	if not is_on_floor():
		velocity.y -= _gravity * delta

func _physics_process(delta):
	_apply_gravity(delta)
	_apply_movement(delta)
	move_and_slide()

func _predict_land_time(v: Vector3 = velocity, step := 1.0 / 30.0, max_time := 3.0) -> float:
	var space := get_world_3d().direct_space_state
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _collider.shape
	q.collision_mask = collision_mask
	q.exclude = [get_rid()]
	q.margin = safe_margin
	var xf = _collider.global_transform
	var t := 0.0
	while t < max_time:
		var nv := v + get_gravity() * step
		var motion := (v + nv) * 0.5 * step
		q.transform = xf
		q.motion = motion
		var hit := space.cast_motion(q)  # [safe, unsafe]
		if hit[1] < 1.0:
			return t + step * hit[0]
		xf.origin += motion
		v = nv
		t += step
	return INF
