class_name Spell extends RigidBody3D

## A spell lives through five moments: build, release, active, execute and
## dissolve. Runes add behaviors to it as SpellModifier children, and each
## moment runs them in tree order, which is the order they were added.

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
## Where the spell's front points while it is held. Set by the Spellcaster.
var aim_point: Vector3

## Derived properties, never stored
## Mana per unit of size. Higher hits harder for its size.
var density: float:
	get:
		return mana / size if size > 0.0 else 0.0
## Rotation speed in radians per second, read from the physics body.
var spin: float:
	get:
		return angular_velocity.length()

## Auxiliars
@onready var collider: CollisionShape3D = $CollisionShape3D
@onready var _shape: MeshInstance3D = $MeshInstance3D
@onready var _audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
var _shape_change_tween: Tween
## The next moment, waiting while a modifier holds it back (ordering rule 2).
var _pending_moment: Callable
var _ended := false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node):
	execute(body)

func get_modifiers() -> Array[SpellModifier]:
	var modifiers: Array[SpellModifier] = []
	for child in get_children():
		if child is SpellModifier:
			modifiers.append(child)
	return modifiers

func is_released() -> bool:
	return release_time != 0

## Release: the spell leaves the caster's hands and becomes active.
func release() -> void:
	if is_released() or _pending_moment.is_valid():
		return
	_advance(_do_release)

## Execute: the spell carries out its effect, such as hitting a body.
func execute(body: Node) -> void:
	if not is_released() or _ended or _pending_moment.is_valid():
		return
	_advance(_do_execute.bind(body))

## Dissolve: the spell ends without executing, for example when its mana runs out.
func dissolve() -> void:
	if not is_released() or _ended or _pending_moment.is_valid():
		return
	_advance(_do_dissolve)

## Moves on to the next moment now, or keeps it waiting while a modifier holds it back.
func _advance(moment: Callable) -> void:
	if _is_held_back():
		_pending_moment = moment
		return
	_pending_moment = Callable()
	moment.call()

func _is_held_back() -> bool:
	for modifier in get_modifiers():
		if modifier.is_holding_back(self):
			return true
	return false

func _do_release() -> void:
	release_time = Time.get_ticks_usec()
	var launch_direction := -global_transform.basis.z
	reparent(World.get_world())
	linear_velocity = launch_direction * speed
	gravity_scale = 1
	collider.disabled = false
	for modifier in get_modifiers():
		modifier.on_release(self)

func _do_execute(body: Node) -> void:
	_ended = true
	for modifier in get_modifiers():
		modifier.on_execute(self, body if is_instance_valid(body) else null)
	_play_impact_sound()
	queue_free()

func _do_dissolve() -> void:
	_ended = true
	for modifier in get_modifiers():
		modifier.on_dissolve(self)
	queue_free()

## The sound outlives the spell, so it is moved to the world before the spell is freed.
func _play_impact_sound() -> void:
	var player := _audio_player
	player.reparent(get_parent())
	player.finished.connect(player.queue_free)
	player.play()

func _physics_process(delta: float) -> void:
	if not is_released() or _ended:
		return
	if _pending_moment.is_valid():
		_advance(_pending_moment)
		if _ended:
			return
	for modifier in get_modifiers():
		modifier.on_active(self, delta)
	if mana <= 0.0:
		dissolve()

## While held, turns the front toward aim_point with the shortest rotation,
## leaving angular_velocity untouched so the spin is kept.
func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if is_released():
		return
	var forward := -state.transform.basis.z
	var desired := state.transform.origin.direction_to(aim_point)
	if desired == Vector3.ZERO or forward.is_equal_approx(desired):
		return
	var turn := Quaternion(forward, desired)
	state.transform.basis = Basis(turn) * state.transform.basis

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
