class_name Spell extends RigidBody3D

## A spell lives through five moments: build, release, active, execute and
## dissolve. Everything it does is a behavior: a SpellModifier child. The
## behaviors every spell has by default are children in Spell.tscn, and runes
## add more. Each moment runs them in tree order, the order they were added.

enum Moment { BUILD, RELEASE, ACTIVE, EXECUTE, DISSOLVE, ENDED }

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
var release_time: float = 0
## Where the spell's front points while it is held. Set by the Spellcaster.
var aim_point: Vector3
var moment: Moment = Moment.BUILD

## Auxiliars
@onready var collider: CollisionShape3D = $CollisionShape3D
@onready var _shape: MeshInstance3D = $MeshInstance3D
@onready var _audio_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
var _shape_change_tween: Tween

func get_modifiers() -> Array[SpellModifier]:
	var modifiers: Array[SpellModifier] = []
	for child in get_children():
		if child is SpellModifier:
			modifiers.append(child)
	return modifiers

func is_released() -> bool:
	return release_time != 0

## Releases the spell. What release does is up to its behaviors.
func release() -> void:
	if moment != Moment.BUILD:
		return
	_enter(Moment.RELEASE)
	for modifier in get_modifiers():
		modifier.on_release(self)
	_enter(Moment.ACTIVE)
	for modifier in get_modifiers():
		modifier.on_active(self)

## The spell carries out its effect, for example on hitting a body, then ends.
func execute(body: Node) -> void:
	if moment != Moment.ACTIVE:
		return
	_enter(Moment.EXECUTE)
	for modifier in get_modifiers():
		modifier.on_execute(self, body)
	_play_impact_sound()
	_end()

## The spell ends without executing, for example when its mana runs out.
func dissolve() -> void:
	if moment != Moment.ACTIVE:
		return
	_enter(Moment.DISSOLVE)
	for modifier in get_modifiers():
		modifier.on_dissolve(self)
	_end()

func _enter(next: Moment) -> void:
	moment = next
	if next == Moment.RELEASE:
		release_time = Time.get_ticks_usec()

func _end() -> void:
	_enter(Moment.ENDED)
	queue_free()

## The sound outlives the spell, so it is moved out before the spell is freed.
func _play_impact_sound() -> void:
	var player := _audio_player
	player.reparent(get_parent())
	player.finished.connect(player.queue_free)
	player.play()

func _physics_process(delta: float) -> void:
	if moment == Moment.ENDED:
		return
	for modifier in get_modifiers():
		match moment:
			Moment.BUILD: modifier.at_build(self, delta)
			Moment.RELEASE: modifier.at_release(self, delta)
			Moment.ACTIVE: modifier.at_active(self, delta)
			Moment.EXECUTE: modifier.at_execute(self, delta)
			Moment.DISSOLVE: modifier.at_dissolve(self, delta)
	if moment == Moment.ACTIVE and mana <= 0.0:
		dissolve()

## While held, turns the front toward aim_point with the shortest rotation,
## leaving angular_velocity untouched so the spin is kept.
func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	if moment != Moment.BUILD:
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
