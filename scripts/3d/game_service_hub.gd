extends Node
class_name GameServiceHub3D

@export var combat_service_path: NodePath
@export var inventory_service_path: NodePath
@export var upgrade_service_path: NodePath

@onready var combat_service: Node = get_node_or_null(combat_service_path)
@onready var inventory_service: Node = get_node_or_null(inventory_service_path)
@onready var upgrade_service: Node = get_node_or_null(upgrade_service_path)

func _ready() -> void:
	add_to_group("game_services")

func deal_damage(target: Node, amount: float, source_position: Vector3) -> float:
	if is_instance_valid(combat_service) and combat_service.has_method("apply_damage"):
		return combat_service.apply_damage(target, amount, source_position)
	return 0.0

func add_item(item_id: String, amount: int = 1) -> bool:
	if is_instance_valid(inventory_service) and inventory_service.has_method("add_item"):
		return inventory_service.add_item(item_id, amount)
	return false

func upgrade_item(item: Resource, protect_item: bool = false) -> Dictionary:
	if is_instance_valid(upgrade_service) and upgrade_service.has_method("attempt_upgrade"):
		return upgrade_service.attempt_upgrade(item, protect_item)
	return {"ok": false, "outcome": "service_unavailable"}
