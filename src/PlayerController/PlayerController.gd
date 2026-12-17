extends Node3D

## Dependencies
const SLOT_SCENE := preload("res://src/Inventory/Slot.tscn")

## Parameters
@export var character: Character
@export var mouse_sensitivity: float = 0.002
@export var camera_height: float = 2.1
@export var inventory_size: int = 24

## Auxiliars
@onready var _aim_ray: RayCast3D = $SpringArm3D/Camera3D/RayCast3D
@onready var _inventory: GridContainer = $CanvasLayer/Control/Inventory
@onready var _capture_hint: Label = $CanvasLayer/Control/CaptureHint

## State
var _camera_yaw: float = 0.0
var _camera_pitch: float = 0.0
var _selected_slot: Slot = null
var _was_captured: bool = false
var _inventory_auto_opened_at: int = -1000

func _ready():
	if character and not character.is_node_ready():
		await character.ready
	
	for slot in _inventory.get_children():
		if slot is Slot:
			slot.pressed.connect(_on_slot_pressed.bind(slot))
	
	for slot in character.inventory.get_children():
		if slot is Slot:
			slot.pressed.connect(_on_slot_pressed.bind(slot))

func _unhandled_input(event):
	_toggle_inventory(event)
	_capture_mouse_on_click(event)
	_turn_camera_to_mouse_direction(event)

func _physics_process(delta):
	_turn_character_to_camera_direction(delta)
	_move_character(delta)
	_refresh_character_actions(delta)
	_aim_spell()

func _process(_delta):
	_camera_follow_player()
	_follow_mouse_release()

## Browsers free the mouse themselves when Escape is pressed, and the page may
## never see that Escape. When the mouse is freed that way, open the inventory
## as Escape would, and show a hint while the mouse waits for a click.
func _follow_mouse_release():
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if _was_captured and not captured and not _inventory.visible:
		_inventory.visible = true
		_inventory_auto_opened_at = Time.get_ticks_msec()
	_was_captured = captured
	_capture_hint.visible = not captured and not _inventory.visible

func _toggle_inventory(event):
	if event.is_action_pressed("ui_cancel"):
		# Some browsers also send the Escape that freed the mouse. The inventory
		# is already open for it, so don't close it again straight away.
		if Time.get_ticks_msec() - _inventory_auto_opened_at < 300:
			return
		if _inventory.visible:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			_inventory.visible = false
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			_inventory.visible = true

## Browsers only lock the pointer from a click, not from Escape, and they
## release it themselves when Escape is pressed. Clicking the game view while
## the inventory is closed captures the mouse again.
func _capture_mouse_on_click(event):
	if (
		event is InputEventMouseButton
		and event.pressed
		and event.button_index == MOUSE_BUTTON_LEFT
		and not _inventory.visible
		and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED
	):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()

func _turn_character_to_camera_direction(delta):
	var ray_aim_point: Vector3
	if _aim_ray.is_colliding():
		ray_aim_point = _aim_ray.get_collision_point()
	else:
		ray_aim_point = _aim_ray.to_global(_aim_ray.target_position)
	
	character.turn_towards(ray_aim_point, delta)

func _move_character(delta: float):
	character.crouching = Keyboard.actions["crouch"]
	character.running = Keyboard.actions["run"]
	character.jumping = Keyboard.actions["jump"]
	
	var input_direction := Vector3(
		float(Keyboard.actions["move_right"]) - float(Keyboard.actions["move_left"]),
		0,
		float(Keyboard.actions["move_backward"]) - float(Keyboard.actions["move_forward"])
	)
	
	var target_direction = character.global_transform.basis * input_direction
	target_direction.y = 0
	character.move_towards(target_direction.normalized())

func _camera_follow_player():
	if character:
		global_position = character.global_position + Vector3(0, camera_height, 0)

func _turn_camera_to_mouse_direction(event):
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_camera_yaw -= event.relative.x * mouse_sensitivity
		_camera_pitch -= event.relative.y * mouse_sensitivity
		_camera_pitch = clamp(_camera_pitch, deg_to_rad(-60), deg_to_rad(60))
		rotation.x = _camera_pitch
		rotation.y = _camera_yaw

func _on_slot_pressed(slot: Slot):
	if _selected_slot == slot:
		_selected_slot.set_selected(false)
		_selected_slot = null
		return
	
	if not _selected_slot:
		_selected_slot = slot
		slot.set_selected(true)
		return
	
	_selected_slot.set_selected(false)
	var selected_slot_item = _selected_slot.take_item()
	var slot_item = slot.take_item()
	slot.put_item(selected_slot_item)
	_selected_slot.put_item(slot_item)
	_selected_slot = null

func _refresh_character_actions(delta):
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		character.clear_actions()
		return
	
	for action_index in range(5):
		var action_name := "action_%d" % (action_index)
		var is_pressed: bool = Keyboard.actions[action_name]
		character.set_action(action_index, is_pressed, delta)

func _aim_spell():
	var aim_point: Vector3
	if _aim_ray.is_colliding():
		aim_point = _aim_ray.get_collision_point()
	else:
		aim_point = _aim_ray.to_global(_aim_ray.target_position)
	
	var spell_ray = character.spellcaster.aim_ray
	spell_ray.target_position = spell_ray.to_local(aim_point)
