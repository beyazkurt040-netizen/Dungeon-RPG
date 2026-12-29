extends Area3D
class_name WorldPickup3D

@export var item_id: StringName = &"stone_raider_basic"
@export var amount: int = 1

func _ready() -> void:
	collision_layer = 1 << 5
	collision_mask = 1 << 1
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	if InventoryService.add_item(item_id, amount):
		queue_free()
