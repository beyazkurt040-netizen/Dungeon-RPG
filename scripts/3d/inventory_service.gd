extends Node
class_name InventoryService3D

signal inventory_changed
signal equipment_changed(slot: String, item: Dictionary)

@export_range(1, 100) var capacity: int = 30

var items: Array[Dictionary] = []
var equipment: Dictionary = {}

func add_item(item_id: String, amount: int = 1) -> bool:
	if item_id.is_empty() or amount <= 0:
		return false
	for entry in items:
		if entry.id == item_id:
			entry.count = int(entry.count) + amount
			inventory_changed.emit()
			return true
	if items.size() >= capacity:
		return false
	items.append({"id": item_id, "count": amount})
	inventory_changed.emit()
	return true

func equip_item(item_id: String, slot: String) -> bool:
	for index in range(items.size()):
		if String(items[index].id) == item_id:
			var equipped: Dictionary = items[index].duplicate(true)
			equipment[slot] = equipped
			equipment_changed.emit(slot, equipped)
			return true
	return false
