extends Resource
class_name MobData

@export var id: StringName
@export_range(1.0, 1000000.0) var max_hp: float = 100.0
@export_range(0.0, 100000.0) var atk: float = 10.0
@export_range(0.0, 100000.0) var def: float = 0.0
@export_range(0.0, 100.0) var move_speed: float = 3.0
@export_range(0.0, 1000.0) var aggro_radius: float = 8.0
@export_range(1.0, 2000.0) var leash_radius: float = 18.0
@export_range(0.05, 120.0) var attack_cooldown: float = 1.5
@export_range(0, 1000000) var exp_reward: int = 5
@export var loot_table: Array[LootEntry] = []
