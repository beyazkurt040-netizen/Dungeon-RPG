extends RefCounted
class_name CombatServiceContract
## Documentation-only typed contract for callers; runtime singleton is /root/CombatService.
static func apply_damage(attacker: Node, target: Node, amount: float, is_crit: bool, knockback_vec: Vector3, element: StringName) -> float:
	return CombatService.apply_damage(attacker, target, amount, is_crit, knockback_vec, element)
