extends Resource
class_name LootEntry

@export var item_id: StringName
@export_range(0.0, 100000.0) var weight: float = 1.0
@export_range(0, 999) var min_count: int = 1
@export_range(0, 999) var max_count: int = 1
