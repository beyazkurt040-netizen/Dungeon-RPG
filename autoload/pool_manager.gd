extends Node
## PackedScene keyed object pool. Released nodes are hidden and detached, not freed.
@export_range(0, 256) var max_pool_size: int = 48
@export_range(0, 64) var default_prewarm: int = 8
var _available: Dictionary = {}
var _scene_ids: Dictionary = {}

func prewarm(scene: PackedScene, count: int, parent: Node) -> void:
	if scene == null or parent == null:
		return
	var key := _key(scene)
	var bucket: Array[Node] = _get_bucket(key)
	while bucket.size() < mini(count, max_pool_size):
		var instance := scene.instantiate()
		parent.add_child(instance)
		instance.hide()
		instance.set_meta("pool_scene_key", key)
		instance.reparent(self)
		bucket.append(instance)
	_available[key] = bucket

func acquire(scene: PackedScene, parent: Node) -> Node:
	if scene == null or parent == null:
		push_error("PoolManager.acquire requires a PackedScene and parent.")
		return null
	var key := _key(scene)
	var bucket: Array[Node] = _get_bucket(key)
	var instance: Node
	if not bucket.is_empty():
		instance = bucket.pop_back()
	else:
		instance = scene.instantiate()
		instance.set_meta("pool_scene_key", key)
	if instance.get_parent() == null:
		parent.add_child(instance)
	elif instance.get_parent() != parent:
		instance.reparent(parent)
	instance.show()
	if instance.has_method("on_pool_acquired"):
		instance.on_pool_acquired()
	_available[key] = bucket
	return instance

func release(instance: Node) -> void:
	if not is_instance_valid(instance):
		return
	var key := String(instance.get_meta("pool_scene_key", ""))
	if key.is_empty():
		instance.queue_free()
		return
	if instance.has_method("on_pool_released"):
		instance.on_pool_released()
	instance.hide()
	instance.reparent(self)
	var bucket: Array[Node] = _get_bucket(key)
	if bucket.size() >= max_pool_size:
		instance.queue_free()
	else:
		bucket.append(instance)
	_available[key] = bucket

func _key(scene: PackedScene) -> String:
	var key := scene.resource_path
	if key.is_empty():
		key = str(scene.get_instance_id())
	_scene_ids[key] = scene
	return key

func _get_bucket(key: String) -> Array[Node]:
	var result: Array[Node] = []
	var stored: Variant = _available.get(key, [])
	if stored is Array:
		for candidate in stored:
			if candidate is Node:
				result.append(candidate)
	return result
