class_name Slot extends Button

## Auxiliars
@onready var _container: Node = $Container

func _ready():
	for child in get_children():
		if child is Item:
			if _container.get_child_count() == 0:
				child.reparent(_container)
			else:
				child.queue_free()

func put_item(item: Item):
	if item == null:
		return
	assert(_container.get_child_count() == 0, "Error: No se puede asignar item, slot ocupado")
	_container.add_child(item)

func take_item() -> Item:
	if _container.get_child_count() == 0:
		return null
	var item = _container.get_child(0)
	_container.remove_child(item)
	return item

func get_item() -> Item:
	if _container.get_child_count() == 0:
		return null
	return _container.get_child(0)

func set_selected(selected: bool):
	if selected:
		modulate = Color("#00ff00")
	else:
		modulate = Color.WHITE
