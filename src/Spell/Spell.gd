class_name Spell extends RigidBody3D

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
var speed: float = 0
var release_time: float = 0

## Auxiliars
@onready var collider: CollisionShape3D = $CollisionShape3D
@onready var _shape: MeshInstance3D = $MeshInstance3D
@onready var _audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
var _shape_change_tween: Tween

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(_body: Node):
	_audio_player.play()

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
