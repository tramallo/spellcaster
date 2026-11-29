class_name Spell extends RigidBody3D

## Auxiliars
@onready var collider: CollisionShape3D = $CollisionShape3D
@onready var shape: MeshInstance3D = $MeshInstance3D

## State
var mana: float = 0
var speed: float = 0
var density: float = 0
