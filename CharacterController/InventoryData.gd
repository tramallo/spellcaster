class_name InventoryData extends Node

signal changed
const HOTBAR_SIZE := 4
const SIZE := 24
@export var slots: Array[SpellSource] = []
func _ready() -> void:
	slots.resize(SIZE)
func swap(a: int, b: int) -> void:
	var tmp = slots[a]
	slots[a] = slots[b]
	slots[b] = tmp
	changed.emit()
