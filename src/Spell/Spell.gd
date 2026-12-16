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
## The moment asked for next, waiting while a behavior holds it back.
var _next_moment: Variant = null
var _execute_body: Node

func get_modifiers() -> Array[SpellModifier]:
	var modifiers: Array[SpellModifier] = []
	for child in get_children():
		if child is SpellModifier:
			modifiers.append(child)
	return modifiers

func is_released() -> bool:
	return release_time != 0

## Asks to release the spell. What release does is up to its behaviors.
func release() -> void:
	if moment == Moment.BUILD and _next_moment == null:
		_request(Moment.RELEASE)

## Asks the spell to carry out its effect, for example on hitting a body.
func execute(body: Node) -> void:
	if moment == Moment.ACTIVE and _next_moment == null:
		_execute_body = body
		_request(Moment.EXECUTE)

## Asks the spell to end without executing, for example when its mana runs out.
func dissolve() -> void:
	if moment == Moment.ACTIVE and _next_moment == null:
		_request(Moment.DISSOLVE)

## Moves to the next moment now, or keeps it waiting while a behavior holds it back (rule 2).
func _request(next: Moment) -> void:
	_next_moment = next
	_try_advance()

func _try_advance() -> void:
	while _next_moment != null:
		var next: Moment = _next_moment
		for modifier in get_modifiers():
			if modifier.is_holding_back(self, next):
				return
		_next_moment = null
		_enter(next)

func _enter(next: Moment) -> void:
	moment = next
	match next:
		Moment.RELEASE:
			release_time = Time.get_ticks_usec()
			for modifier in get_modifiers():
				modifier.on_release(self)
			_next_moment = Moment.ACTIVE
		Moment.ACTIVE:
			for modifier in get_modifiers():
				modifier.on_active(self)
		Moment.EXECUTE:
			var body := _execute_body if is_instance_valid(_execute_body) else null
			for modifier in get_modifiers():
				modifier.on_execute(self, body)
			_play_impact_sound()
			_next_moment = Moment.ENDED
		Moment.DISSOLVE:
			for modifier in get_modifiers():
				modifier.on_dissolve(self)
			_next_moment = Moment.ENDED
		Moment.ENDED:
			queue_free()

## The sound outlives the spell, so it is moved out before the spell is freed.
func _play_impact_sound() -> void:
	var player := _audio_player
	player.reparent(get_parent())
	player.finished.connect(player.queue_free)
	player.play()

func _physics_process(delta: float) -> void:
	_try_advance()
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
