extends Node3D

## Parameters
@export var character: CharacterBody3D
@export var mouse_sensitivity: float = 0.002
@export var camera_height: float = 2.1

## Auxiliars
@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D
@onready var ray: RayCast3D = $SpringArm3D/Camera3D/RayCast3D
@onready var inventory: PanelContainer = $CanvasLayer/Control/Inventory

## State
var camera_yaw: float = 0.0
var camera_pitch: float = 0.0

func _unhandled_input(event):
	toggleInventory(event)
	turnCameraToMouseDirection(event)

func _physics_process(delta):
	turnCharacterToCameraDirection(delta)
	moveCharacter()

func _process(_delta):
	cameraFollowPlayer()

func toggleInventory(event):
	if event.is_action_pressed("ui_cancel"):
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			inventory.visible = false
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			inventory.visible = true

func turnCharacterToCameraDirection(delta):
	if not character:
		return

	var target_point: Vector3
	ray.force_raycast_update()
	if ray.is_colliding():
		target_point = ray.get_collision_point()
	else:
		target_point = ray.to_global(ray.target_position)

	var look_direction = target_point - character.global_position
	look_direction.y = 0

	if look_direction.length_squared() > 0.001:
		var target_angle = atan2(-look_direction.x, -look_direction.z)
		character.turn_toward(target_angle, delta)

func moveCharacter():
	var input_dir = Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
        "move_backward"
	)

	var direction = character.global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)
	direction.y = 0
	direction = direction.normalized()

	if direction:
		character.move_character(direction)
	else:
		character.stop_movement()

	if Input.is_action_just_pressed("jump"):
		character.jump()

func cameraFollowPlayer():
	if character:
		global_position = character.global_position + Vector3(0, camera_height, 0)

func turnCameraToMouseDirection(event):
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_yaw -= event.relative.x * mouse_sensitivity
		camera_pitch -= event.relative.y * mouse_sensitivity
		camera_pitch = clamp(camera_pitch, deg_to_rad(-60), deg_to_rad(60))
		rotation.x = camera_pitch
		rotation.y = camera_yaw
