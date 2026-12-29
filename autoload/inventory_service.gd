extends Node
## Data-only inventory service; UI is a subscriber, never a dependency.
signal stats_changed(total_atk: float, total_def: float)
@export_range(1, 200) var capacity: int = 40
var items: Array[Resource] = []
var equipment: Dictionary = {}
var total_atk: float = 0.0
var total_def: float = 0.0

func add_item(item_id: StringName, count: int = 1) -> bool:
	if item_id.is_empty() or count <= 0:
		return false
	var data := _find_item_data(item_id)
	if data == null:
		push_error("InventoryService: unknown item_id '%s'." % item_id)
		return false
	var stack_limit := maxi(data.max_stack, 1)
	var existing_space := 0
	if stack_limit > 1:
		for entry in items:
			var current := entry as ItemInstance
			if current != null and current.data != null and current.data.id == item_id:
				existing_space += maxi(0, stack_limit - current.stack_count)
	var required_count := maxi(0, count - existing_space)
	var required_slots: int = ceili(required_count / stack_limit)
	if required_slots > capacity - items.size():
		get_node("/root/EventBus").inventory_full.emit(item_id, count)
		return false
	var remaining := count
	if stack_limit > 1:
		for entry in items:
			var current := entry as ItemInstance
			if current != null and current.data != null and current.data.id == item_id and current.stack_count < stack_limit:
				var moved := mini(remaining, stack_limit - current.stack_count)
				current.stack_count += moved
				remaining -= moved
				if remaining <= 0:
					_emit_changed()
					return true
	while remaining > 0:
		var instance := ItemInstance.new()
		instance.data = data
		instance.stack_count = mini(remaining, stack_limit)
		items.append(instance)
		remaining -= instance.stack_count
	_emit_changed()
	return true

func equip_item(slot: StringName, item_instance: Resource) -> bool:
	var candidate := item_instance as ItemInstance
	if candidate == null or candidate.data == null or candidate.is_destroyed or candidate.data.equip_slot != slot:
		return false
	if not items.has(candidate):
		return false
	var previous := equipment.get(slot) as ItemInstance
	if previous != null and items.size() >= capacity:
		get_node("/root/EventBus").inventory_full.emit(previous.data.id, 1)
		return false
	items.erase(candidate)
	if previous != null:
		items.append(previous)
	equipment[slot] = candidate
	get_node("/root/EventBus").equipment_changed.emit(slot, candidate)
	_emit_changed()
	return true

func consume_item(item_id: StringName) -> bool:
	for i in range(items.size()):
		var instance := items[i] as ItemInstance
		if instance != null and instance.data.id == item_id and instance.stack_count > 0:
			instance.stack_count -= 1
			if instance.stack_count <= 0:
				items.remove_at(i)
			_emit_changed()
			return true
	return false

func recalculate_stats() -> void:
	total_atk = 0.0
	total_def = 0.0
	for slot in equipment:
		var instance := equipment[slot] as ItemInstance
		if instance == null or instance.data == null:
			continue
		var level := clampi(instance.upgrade_level, 0, 9)
		total_atk += instance.data.base_atk * (1.0 + 0.12 * level)
		total_def += instance.data.base_def * (1.0 + 0.10 * level)
	stats_changed.emit(total_atk, total_def)

func _emit_changed() -> void:
	recalculate_stats()
	get_node("/root/EventBus").inventory_changed.emit()

func _find_item_data(item_id: StringName) -> ItemData:
	# Register data assets here or replace with a ResourceUID/catalog loader.
	for path in ["res://data/items/"]:
		var dir := DirAccess.open(path)
		if dir == null:
			continue
		dir.list_dir_begin()
		var file := dir.get_next()
		while not file.is_empty():
			if file.ends_with(".tres"):
				var resource := load(path + file) as ItemData
				if resource != null and resource.id == item_id:
					dir.list_dir_end()
					return resource
			file = dir.get_next()
		dir.list_dir_end()
	return null

func remove_item_instance(item_instance: ItemInstance) -> bool:
	if item_instance == null:
		return false
	var removed := false
	if items.has(item_instance):
		items.erase(item_instance)
		removed = true
	for slot in equipment.keys():
		if equipment[slot] == item_instance:
			equipment.erase(slot)
			removed = true
	if removed:
		_emit_changed()
	return removed
