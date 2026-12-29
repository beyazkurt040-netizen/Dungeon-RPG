extends Resource
class_name ItemData

enum Category { WEAPON, ARMOR, CONSUMABLE, MATERIAL }

@export var id: StringName
@export var display_name: String = ""
@export var category: Category = Category.MATERIAL
@export var equip_slot: StringName = &""
@export_range(0.0, 100000.0) var base_atk: float = 0.0
@export_range(0.0, 100000.0) var base_def: float = 0.0
@export_range(1, 999) var max_stack: int = 1
@export var upgrade_table_id: StringName = &""
@export var icon: Texture2D
