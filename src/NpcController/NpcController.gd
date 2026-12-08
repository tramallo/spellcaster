extends Node3D

## Parameters
@export var character: Character
@export var inventory_size: int = 24

## Auxiliars
@onready var _inventory: GridContainer = $CanvasLayer/Control/Inventory
