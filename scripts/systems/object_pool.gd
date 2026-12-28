extends Node
class_name ObjectPool

var scene: PackedScene
var capacity: int = 32
var available: Array[Node] = []
var active: Array[Node] = []

func configure(source: PackedScene, pool_capacity: int = 32) -> void:
	scene = source
	capacity = maxi(1, pool_capacity)
	_clear_pool()

func acquire() -> Node:
	var item: Node
	if not available.is_empty():
		item = available.pop_back()
	elif scene != null and active.size() < capacity:
		item = scene.instantiate()
		add_child(item)
	else:
		return null
	active.append(item)
	item.set_process(true)
	item.set_physics_process(true)
	if item is CanvasItem:
		(item as CanvasItem).show()
	return item

func release(item: Node) -> void:
	if item == null or not active.has(item):
		return
	active.erase(item)
	item.set_process(false)
	item.set_physics_process(false)
	if item is CanvasItem:
		(item as CanvasItem).hide()
	available.append(item)

func _clear_pool() -> void:
	for item in active + available:
		if is_instance_valid(item):
			item.queue_free()
	active.clear()
	available.clear()
