extends Node
## Upgrade policy is data/config driven; no dependency on UI or entity scripts.
@export var success_by_level: Array[float] = [1.0, 0.9, 0.8, 0.7, 0.6, 0.5, 0.4, 0.3, 0.2]
@export_range(0.0, 1.0) var downgrade_chance: float = 0.45
@export_range(0.0, 1.0) var destroy_chance: float = 0.08
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()

func try_upgrade(item_instance: Resource) -> Dictionary:
	if not item_instance is ItemInstance or item_instance.data == null:
		return _result(false, false, -1, "INVALID_ITEM")
	var old_level := clampi(item_instance.upgrade_level, 0, 9)
	if old_level >= 9:
		return _result(false, false, old_level, "MAX_LEVEL")
	var roll := _rng.randf()
	var success_rate := clampf(success_by_level[old_level] if old_level < success_by_level.size() else 0.15, 0.0, 1.0)
	var result: Dictionary
	if roll < success_rate:
		item_instance.upgrade_level = old_level + 1
		result = _result(true, false, item_instance.upgrade_level, "SUCCESS")
	elif roll < success_rate + destroy_chance:
		item_instance.is_destroyed = true
		InventoryService.remove_item_instance(item_instance)
		result = _result(false, true, old_level, "DESTROYED")
	elif roll < success_rate + destroy_chance + downgrade_chance:
		item_instance.upgrade_level = maxi(0, old_level - 1)
		result = _result(false, false, item_instance.upgrade_level, "DOWNGRADED")
	else:
		result = _result(false, false, old_level, "FAILED")
	var visual_updated := false
	for visual in get_tree().get_nodes_in_group("upgrade_visual"):
		if visual is MeshInstance3D:
			visual_updated = UpgradeVisualApplier.apply_to_mesh(visual as MeshInstance3D, item_instance.upgrade_level) or visual_updated
	result["visual_updated"] = visual_updated
	if not visual_updated:
		result["visual_error"] = "NO_COMPATIBLE_UPGRADE_MATERIAL"
		push_error("UpgradeService: upgraded item has no registered mesh with upgrade_level ShaderMaterial.")
	get_node("/root/EventBus").upgrade_resolved.emit(item_instance, result)
	return result

func _result(success: bool, destroyed: bool, new_level: int, code: String) -> Dictionary:
	return {"success": success, "destroyed": destroyed, "new_level": new_level, "code": code}
