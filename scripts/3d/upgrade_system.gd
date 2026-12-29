extends Node
class_name UpgradeSystem3D

signal upgrade_resolved(item: Resource, old_level: int, new_level: int, outcome: String)

@export_range(0.0, 1.0) var base_success_chance: float = 0.90
@export_range(0.0, 1.0) var success_decay: float = 0.075
@export_range(0.0, 1.0) var burn_chance: float = 0.0
@export_range(0.0, 1.0) var break_chance: float = 0.0
@export var upgrade_material_path: NodePath

var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()

# Returns a result dictionary; item data is expected to expose upgrade_level.
func attempt_upgrade(item: Resource, protect_item: bool = false) -> Dictionary:
	if item == null or not _has_property(item, "upgrade_level"):
		return {"ok": false, "outcome": "invalid_item"}
	var old_level := int(item.get("upgrade_level"))
	if old_level >= 9:
		return {"ok": false, "outcome": "max_level"}
	var success := clampf(base_success_chance - float(old_level) * success_decay, 0.05, 0.95)
	var burn := 0.0 if protect_item else burn_chance
	var broken := 0.0 if protect_item else break_chance
	var roll := _rng.randf()
	var outcome := "success"
	var new_level := old_level
	if roll < success:
		new_level += 1
	elif roll < success + burn:
		outcome = "burn"
		new_level = maxi(0, old_level - 1)
	elif roll < success + burn + broken:
		outcome = "broken"
	else:
		outcome = "failed"
	item.set("upgrade_level", new_level)
	_apply_level_shader(item, new_level)
	upgrade_resolved.emit(item, old_level, new_level, outcome)
	return {"ok": true, "outcome": outcome, "old_level": old_level, "new_level": new_level}

func _has_property(object: Object, property_name: String) -> bool:
	for property_info in object.get_property_list():
		if String(property_info.name) == property_name:
			return true
	return false

func _apply_level_shader(item: Resource, level: int) -> void:
	var target := get_node_or_null(upgrade_material_path) as MeshInstance3D
	if not is_instance_valid(target):
		return
	var material := target.get_active_material(0) as ShaderMaterial
	if is_instance_valid(material):
		material.set_shader_parameter("upgrade_level", clampi(level, 0, 9))
