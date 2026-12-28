extends RefCounted
class_name EnemyBrain

enum State { APPROACH, FLANK, RETREAT, AIM, SUPPORT, TELEGRAPH, ATTACK }

static func choose_state(role: String, distance: float, hp_ratio: float, cooldown: float, ally_needs_support: bool = false) -> int:
	if cooldown > 0.0:
		return State.APPROACH
	match role:
		"ranged":
			return State.AIM if distance < 260.0 else State.APPROACH
		"support":
			return State.SUPPORT if ally_needs_support else State.RETREAT
		"flanker":
			return State.FLANK if distance < 190.0 else State.APPROACH
		"tank":
			return State.TELEGRAPH if distance < 72.0 else State.APPROACH
	_:
		return State.RETREAT if hp_ratio < 0.22 else (State.ATTACK if distance < 48.0 else State.APPROACH)
