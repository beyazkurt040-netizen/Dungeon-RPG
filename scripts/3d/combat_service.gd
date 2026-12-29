extends Node
class_name CombatService3D

signal damage_applied(target: Node, amount: float, critical: bool)

@export var critical_chance: float = 0.08
@export var critical_multiplier: float = 1.6

var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()

func apply_damage(target: Node, base_damage: float, source_position: Vector3) -> float:
	if not is_instance_valid(target) or not target.has_method("take_damage"):
		return 0.0
	var critical := _rng.randf() < critical_chance
	var amount := maxf(base_damage, 0.0) * (critical_multiplier if critical else 1.0)
	var applied: float = target.take_damage(amount, source_position)
	damage_applied.emit(target, applied, critical)
	return applied
