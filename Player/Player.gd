extends CharacterBody3D

@export var move_speed: float = 5.0
@export var jump_velocity: float = 4.5
@export var rotation_speed: float = 10.0

var gravity: float = ProjectSettings.get_setting(
    "physics/3d/default_gravity"
)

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

func turn_toward(target_angle: float, delta: float) -> void:
	global_rotation.y = lerp_angle(
		global_rotation.y,
		target_angle,
		rotation_speed * delta
	)

func _physics_process(delta):
	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Physics movement
	move_and_slide()
