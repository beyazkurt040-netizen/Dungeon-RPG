extends RefCounted
class_name InventoryServiceContract
## Runtime implementation is the InventoryService autoload.
static func add_item(item_id: StringName, count: int = 1) -> bool:
	return InventoryService.add_item(item_id, count)
