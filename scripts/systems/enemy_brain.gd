extends RefCounted
class_name EnemyBrain

enum State { APPROACH, FLANK, RETREAT, AIM, SUPPORT, TELEGRAPH, ATTACK }

static func choose_state(role: String, distance: float, hp_ratio: float, cooldown: float, ally_needs_support: bool = false) -> int:
	if cooldown > 0.0:
		return State.APPROACH
	if role == "ranged":
		return State.AIM if distance < 260.0 else State.APPROACH
	if role == "support":
		return State.SUPPORT if ally_needs_support else State.RETREAT
	if role == "flanker":
		return State.FLANK if distance < 190.0 else State.APPROACH
	if role == "tank":
		return State.TELEGRAPH if distance < 72.0 else State.APPROACH
	if hp_ratio < 0.22:
		return State.RETREAT
	return State.ATTACK if distance < 48.0 else State.APPROACH
