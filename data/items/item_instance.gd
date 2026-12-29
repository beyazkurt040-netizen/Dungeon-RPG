extends Resource
class_name ItemInstance

@export var data: ItemData
@export_range(0, 9) var upgrade_level: int = 0
@export_range(0.0, 100.0) var durability: float = 100.0
@export var bonus_stats: Dictionary = {}
@export_range(1, 999) var stack_count: int = 1
@export var is_destroyed: bool = false
