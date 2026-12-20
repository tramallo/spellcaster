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
@onready var _hotbar: HBoxContainer = $CanvasLayer/Control/Hotbar
@onready var _capture_hint: Label = $CanvasLayer/Control/CaptureHint

## State
var _active_actions: Dictionary = {}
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
	for slot in _hotbar.get_children():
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
		_clear_actions()
		return
	
	var slot1 := _hotbar.get_node_or_null(NodePath("Slot1")) as Slot
	var slot2 := _hotbar.get_node_or_null(NodePath("Slot2")) as Slot
	var slot3 := _hotbar.get_node_or_null(NodePath("Slot3")) as Slot
	var slot4 := _hotbar.get_node_or_null(NodePath("Slot4")) as Slot
	var slot5 := _hotbar.get_node_or_null(NodePath("Slot5")) as Slot
	var slot6 := _hotbar.get_node_or_null(NodePath("Slot6")) as Slot
	assert(slot1 != null, "Error: Slot is not defined for action 'action_0'")
	assert(slot2 != null, "Error: Slot is not defined for action 'action_1'")
	assert(slot3 != null, "Error: Slot is not defined for action 'action_2'")
	assert(slot4 != null, "Error: Slot is not defined for action 'action_3'")
	assert(slot5 != null, "Error: Slot is not defined for action 'action_4'")
	assert(slot6 != null, "Error: Slot is not defined for action 'action_5'")
	
	if Keyboard.actions.get("action_0", false):
		if _active_actions.get("Slot1", null) != null and slot1.get_item() == _active_actions.get("Slot1", null):
			_active_actions.get("Slot1", null).on_hold(character.spellcaster, delta)
		else:
			if _active_actions.get("Slot1", null) != null:
				_active_actions.get("Slot1", null).on_release(character.spellcaster)
				_active_actions.erase("Slot1")
			if slot1.get_item() != null:
				_active_actions["Slot1"] = slot1.get_item()
				slot1.get_item().on_tap(character.spellcaster)
	elif _active_actions.get("Slot1", null) != null:
		_active_actions.get("Slot1", null).on_release(character.spellcaster)
		_active_actions.erase("Slot1")
	
	if Keyboard.actions.get("action_1", false):
		if _active_actions.get("Slot2", null) != null and slot2.get_item() == _active_actions.get("Slot2", null):
			_active_actions.get("Slot2", null).on_hold(character.spellcaster, delta)
		else:
			if _active_actions.get("Slot2", null) != null:
				_active_actions.get("Slot2", null).on_release(character.spellcaster)
				_active_actions.erase("Slot2")
			if slot2.get_item() != null:
				_active_actions["Slot2"] = slot2.get_item()
				slot2.get_item().on_tap(character.spellcaster)
	elif _active_actions.get("Slot2", null) != null:
		_active_actions.get("Slot2", null).on_release(character.spellcaster)
		_active_actions.erase("Slot2")
	
	if Keyboard.actions.get("action_2", false):
		if _active_actions.get("Slot3", null) != null and slot3.get_item() == _active_actions.get("Slot3", null):
			_active_actions.get("Slot3", null).on_hold(character.spellcaster, delta)
		else:
			if _active_actions.get("Slot3", null) != null:
				_active_actions.get("Slot3", null).on_release(character.spellcaster)
				_active_actions.erase("Slot3")
			if slot3.get_item() != null:
				_active_actions["Slot3"] = slot3.get_item()
				slot3.get_item().on_tap(character.spellcaster)
	elif _active_actions.get("Slot3", null) != null:
		_active_actions.get("Slot3", null).on_release(character.spellcaster)
		_active_actions.erase("Slot3")
	
	if Keyboard.actions.get("action_3", false):
		if _active_actions.get("Slot4", null) != null and slot4.get_item() == _active_actions.get("Slot4", null):
			_active_actions.get("Slot4", null).on_hold(character.spellcaster, delta)
		else:
			if _active_actions.get("Slot4", null) != null:
				_active_actions.get("Slot4", null).on_release(character.spellcaster)
				_active_actions.erase("Slot4")
			if slot4.get_item() != null:
				_active_actions["Slot4"] = slot4.get_item()
				slot4.get_item().on_tap(character.spellcaster)
	elif _active_actions.get("Slot4", null) != null:
		_active_actions.get("Slot4", null).on_release(character.spellcaster)
		_active_actions.erase("Slot4")
	
	if Keyboard.actions.get("action_4", false):
		if _active_actions.get("Slot5", null) != null and slot5.get_item() == _active_actions.get("Slot5", null):
			_active_actions.get("Slot5", null).on_hold(character.spellcaster, delta)
		else:
			if _active_actions.get("Slot5", null) != null:
				_active_actions.get("Slot5", null).on_release(character.spellcaster)
				_active_actions.erase("Slot5")
			if slot5.get_item() != null:
				_active_actions["Slot5"] = slot5.get_item()
				slot5.get_item().on_tap(character.spellcaster)
	elif _active_actions.get("Slot5", null) != null:
		_active_actions.get("Slot5", null).on_release(character.spellcaster)
		_active_actions.erase("Slot5")
	
	if Keyboard.actions.get("action_5", false):
		if _active_actions.get("Slot6", null) != null and slot6.get_item() == _active_actions.get("Slot6", null):
			_active_actions.get("Slot6", null).on_hold(character.spellcaster, delta)
		else:
			if _active_actions.get("Slot6", null) != null:
				_active_actions.get("Slot6", null).on_release(character.spellcaster)
				_active_actions.erase("Slot6")
			if slot6.get_item() != null:
				_active_actions["Slot6"] = slot6.get_item()
				slot6.get_item().on_tap(character.spellcaster)
	elif _active_actions.get("Slot6", null) != null:
		_active_actions.get("Slot6", null).on_release(character.spellcaster)
		_active_actions.erase("Slot6")
	
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) == true:
		character.spellcaster.cast(delta)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) == true:
		character.spellcaster.release_spells()

func _clear_actions():
	for action in _active_actions.keys():
		_active_actions[action].on_release(character.spellcaster)
	_active_actions.clear()

func _aim_spell():
	var aim_point: Vector3
	if _aim_ray.is_colliding():
		aim_point = _aim_ray.get_collision_point()
	else:
		aim_point = _aim_ray.to_global(_aim_ray.target_position)
	
	var spell_ray = character.spellcaster.aim_ray
	spell_ray.target_position = spell_ray.to_local(aim_point)
