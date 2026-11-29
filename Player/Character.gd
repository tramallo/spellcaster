class_name Character extends CharacterBody3D

## Parameters
@export var move_speed: float = 5.0
@export var jump_velocity: float = 4.5
@export var rotation_speed: float = 10.0

## Auxiliars
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
@onready var spellcaster = $Spellcaster
@onready var inventory = $Control/Inventory

## State
var actions: Dictionary = {}

func jump():
	if is_on_floor():
		velocity.y = jump_velocity

func move_character(direction: Vector3):
	direction = direction.normalized()

	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed

func stop_movement():
	velocity.x = move_toward(velocity.x, 0, move_speed)
	velocity.z = move_toward(velocity.z, 0, move_speed)

func turn_toward(target_angle: float, delta: float):
	global_rotation.y = lerp_angle(
		global_rotation.y,
		target_angle,
		rotation_speed * delta
	)

func applyGravity(delta):
	if not is_on_floor():
		velocity.y -= gravity * delta

func set_action(actionIndex: int, isPressed: bool, delta: float):
	var slot = inventory.get_child(actionIndex) as Slot
	assert(slot != null, "Error: Slot is not defined for action N° %d" % actionIndex)
	
	var item = slot.getItem()
	if item == null:
		return
	
	assert(item.has_method("on_tap"), "Error: Item on slot N° %d doesnt have on_tap() function" % actionIndex)
	assert(item.has_method("on_tap"), "Error: Item on slot N° %d doesnt have on_hold() function" % actionIndex)
	assert(item.has_method("on_tap"), "Error: Item on slot N° %d doesnt have on_release() function" % actionIndex)
	
	var actionAlreadyPressed: bool = actions.get(actionIndex, false)
	if isPressed and not actionAlreadyPressed:
		actions[actionIndex] = true
		item.on_tap(spellcaster)
	if isPressed and actionAlreadyPressed:
		item.on_hold(spellcaster, delta)
	if not isPressed and actionAlreadyPressed:
		actions.erase(actionIndex)
		item.on_release(spellcaster)

func clear_actions():
	for actionIndex in actions.keys():
		# release action
		pass
	actions.clear()

func _physics_process(delta):
	applyGravity(delta)
	move_and_slide()
