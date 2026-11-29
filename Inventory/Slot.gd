class_name Slot extends Button

## Auxiliars
@onready var icon_texture: TextureRect = %Icon
@onready var container: Node = $Container

func _ready():
	for child in get_children():
		if child is Item:
			if container.get_child_count() == 0:
				child.reparent(container)
			else:
				child.queue_free()
	refreshLayout()

func putItem(item: Item):
	if item == null:
		return
	assert(container.get_child_count() == 0, "Error: No se puede asignar item, slot ocupado")
	container.add_child(item)
	refreshLayout()

func takeItem() -> Item:
	if container.get_child_count() == 0:
		return null
	var item = container.get_child(0)
	container.remove_child(item)
	refreshLayout()
	return item

func getItem() -> Item:
	if container.get_child_count() == 0:
		return null
	return container.get_child(0)

func refreshLayout():
	if container.get_child_count() == 0:
		icon_texture.texture = null
	else:
		icon_texture.texture = container.get_child(0).icon

func setSelected(selected: bool):
	if selected:
		modulate = Color("#00ff00")
	else:
		modulate = Color.WHITE
