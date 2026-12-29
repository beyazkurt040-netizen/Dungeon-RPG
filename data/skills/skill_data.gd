extends Resource
class_name SkillData

@export var id: StringName
@export_range(0, 100000) var sp_cost: int = 10
@export_range(0.0, 300.0) var cooldown: float = 5.0
@export_range(0.0, 100.0) var damage_mult: float = 1.0
@export_range(0.0, 100.0) var aoe_radius: float = 0.0
@export_range(0.0, 1000.0) var knockback_force: float = 0.0
@export var vfx_scene: PackedScene
