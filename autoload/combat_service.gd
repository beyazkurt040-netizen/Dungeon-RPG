extends Node
## Combat authority. Does not depend on entity scripts or UI.
@export_range(0.0, 1.0) var critical_chance: float = 0.08
@export_range(1.0, 5.0) var critical_multiplier: float = 1.75
@export_range(0.0, 0.95) var defense_reduction_cap: float = 0.75
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()

func apply_damage(attacker: Node, target: Node, amount: float, is_crit: bool = false, knockback_vec: Vector3 = Vector3.ZERO, element: StringName = &"physical") -> float:
	if not is_instance_valid(target) or not target.has_method("take_damage") or amount <= 0.0:
		return 0.0
	var crit := is_crit or _rng.randf() < critical_chance
	var defense := 0.0
	if target.has_method("get_defense"):
		defense = maxf(float(target.get_defense()), 0.0)
	var reduced := amount * (1.0 - minf(defense / (defense + 100.0), defense_reduction_cap))
	var final_damage := reduced * (critical_multiplier if crit else 1.0)
	var applied := float(target.take_damage(final_damage, attacker))
	if knockback_vec.length_squared() > 0.0 and target.has_method("apply_knockback"):
		target.apply_knockback(knockback_vec)
	get_node("/root/EventBus").damage_dealt.emit(attacker, target, applied, crit, element)
	return applied
