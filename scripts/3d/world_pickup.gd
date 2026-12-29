extends Area3D
class_name WorldPickup3D

@export var item_id: String = "stone_raider_basic"
@export var amount: int = 1

func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	var hub := get_tree().get_first_node_in_group("game_services")
	if is_instance_valid(hub) and hub.has_method("add_item"):
		if hub.add_item(item_id, amount):
			queue_free()
