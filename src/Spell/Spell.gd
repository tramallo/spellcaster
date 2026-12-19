class_name Spell extends RigidBody3D

## A spell stands in build while held and in active once released. release()
## changes it from build to active, and execute() or dissolve() change it from
## active to its end. Everything it does is a behavior: a SpellModifier child. The
## behaviors every spell has by default are children in Spell.tscn, and runes
## add more. Each phase runs them in tree order, the order they were added.

enum Phase { BUILD, ACTIVE, EXECUTE, DISSOLVE }

## Constants
const INITIAL_SIZE := 0.01

## State
var size: float = INITIAL_SIZE:
	set(value):
		if not is_node_ready():
			return
		if _shape.mesh == null:
			return
		
		size = maxf(value, 0.0)
		collider.shape.radius = size
		_shape.scale = Vector3.ONE * size
var mana: float = 0
## A 0.5 m sphere in the world, stored on the spell. It does not move with the spell.
@onready var target: Area3D = $Target
## A second 0.5 m sphere in the world, stored on the spell, apart from target. It does not move with the spell.
@onready var anchor: Area3D = $Anchor
var phase: Phase = Phase.BUILD

## Auxiliars
@onready var collider: CollisionShape3D = $CollisionShape3D
@onready var _shape: MeshInstance3D = $MeshInstance3D
var _shape_change_tween: Tween

func _ready() -> void:
	target.global_position = global_position
	anchor.global_position = global_position

func get_modifiers() -> Array[SpellModifier]:
	var modifiers: Array[SpellModifier] = []
	for child in get_children():
		if child is SpellModifier:
			modifiers.append(child)
	return modifiers

## Changes the spell from build to active. What release does is up to its behaviors.
func release() -> void:
	if phase != Phase.BUILD:
		return
	phase = Phase.ACTIVE
	for modifier in get_modifiers():
		modifier.on_active(self)

## The spell carries out its effect, then ends.
func execute(body: Node) -> void:
	if phase != Phase.ACTIVE:
		return
	phase = Phase.EXECUTE
	for modifier in get_modifiers():
		modifier.on_execute(self, body)
	queue_free()

## The spell ends without executing.
func dissolve() -> void:
	if phase != Phase.ACTIVE:
		return
	phase = Phase.DISSOLVE
	for modifier in get_modifiers():
		modifier.on_dissolve(self)
	queue_free()

func _physics_process(delta: float) -> void:
	if is_queued_for_deletion():
		return
	var current_phase := phase
	for modifier in get_modifiers():
		if phase != current_phase or is_queued_for_deletion():
			return  # a behavior changed the phase or ended the spell during this tick
		match phase:
			Phase.BUILD: modifier.at_build(self, delta)
			Phase.ACTIVE: modifier.at_active(self, delta)
			Phase.EXECUTE: modifier.at_execute(self, delta)
			Phase.DISSOLVE: modifier.at_dissolve(self, delta)

func set_shape(shape_name: String):
	var shape_index := _shape.find_blend_shape_by_name(shape_name)
	assert(shape_index != -1, "Shape: '" +shape_name+ "' not found")
	
	if _shape_change_tween != null and _shape_change_tween.is_valid():
		_shape_change_tween.kill()
	
	_shape_change_tween = create_tween()
	_shape_change_tween.set_parallel(true)
	
	for i in _shape.get_blend_shape_count():
		var from := _shape.get_blend_shape_value(i)
		var to := 1.0 if i == shape_index else 0.0
		_shape_change_tween.tween_method(func(value: float, index := i): 
			_shape.set_blend_shape_value(index, value),
			from, 
			to, 
			0.25
		)
