extends Node3D
class_name LootSpawner3D

const PICKUP_SCENE: PackedScene = preload("res://scenes/3d/world_pickup.tscn")
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	add_to_group("loot_spawner")
	_rng.randomize()

func spawn_from_table(table: Array[LootEntry], origin: Vector3) -> void:
	var total_weight := 0.0
	for entry in table:
		if entry != null:
			total_weight += maxf(entry.weight, 0.0)
	if total_weight <= 0.0:
		return
	var roll := _rng.randf_range(0.0, total_weight)
	for entry in table:
		if entry == null:
			continue
		roll -= maxf(entry.weight, 0.0)
		if roll <= 0.0:
			var pickup := PICKUP_SCENE.instantiate() as Area3D
			if pickup == null:
				push_error("LootSpawner3D: pickup scene root must be Area3D.")
				return
			pickup.set("item_id", String(entry.item_id))
			pickup.set("amount", _rng.randi_range(entry.min_count, maxi(entry.min_count, entry.max_count)))
			add_child(pickup)
			var scatter := Vector3(_rng.randf_range(-0.8, 0.8), 0.25, _rng.randf_range(-0.8, 0.8))
			pickup.global_position = origin + scatter
			return
