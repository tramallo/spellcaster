extends Node3D

## Dependencies
const SLOT_SCENE := preload("res://Inventory/Slot.tscn")

## Parameters
@export var character: Character
@export var mouse_sensitivity: float = 0.002
@export var camera_height: float = 2.1
@export var inventory_size: int = 24

## Auxiliars
@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D
@onready var ray: RayCast3D = $SpringArm3D/Camera3D/RayCast3D
@onready var inventory: GridContainer = $CanvasLayer/Control/Inventory

## State
var camera_yaw: float = 0.0
var camera_pitch: float = 0.0
var selected_slot: Slot = null

func _ready():
	if character and not character.is_node_ready():
		await character.ready
	
	for slot in inventory.get_children():
		if slot is Slot:
			slot.pressed.connect(_on_slot_pressed.bind(slot))
	
	for slot in character.inventory.get_children():
		if slot is Slot:
			slot.pressed.connect(_on_slot_pressed.bind(slot))

func _unhandled_input(event):
	toggleInventory(event)
	turnCameraToMouseDirection(event)

func _physics_process(delta):
	turnCharacterToCameraDirection(delta)
	moveCharacter()
	refreshCharacterActions(delta)

func _process(_delta):
	cameraFollowPlayer()

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		character.clear_actions()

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

func _on_slot_pressed(slot: Slot):
	if selected_slot == slot:
		selected_slot.setSelected(false)
		selected_slot = null
		return
	
	if not selected_slot:
		selected_slot = slot
		slot.setSelected(true)
		return
	
	selected_slot.setSelected(false)
	var selectedSlotItem = selected_slot.takeItem()
	var slotItem = slot.takeItem()
	slot.putItem(selectedSlotItem)
	selected_slot.putItem(slotItem)
	selected_slot = null

func refreshCharacterActions(delta):
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		character.clear_actions()
		return
	
	for actionIndex in range(5):
		var actionName := "action_%d" % (actionIndex)
		var isPressed := Input.is_action_pressed(actionName)
		character.set_action(actionIndex, isPressed, delta)
