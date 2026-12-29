extends RefCounted
class_name DifficultySystem

const LEVELS: Array[Dictionary] = [
	{"id":"easy","name":"BASIT","enemy_hp":0.82,"enemy_speed":0.90,"incoming_damage":0.75,"rewards":0.90},
	{"id":"normal","name":"NORMAL","enemy_hp":1.0,"enemy_speed":1.0,"incoming_damage":1.0,"rewards":1.0},
	{"id":"hard","name":"ZOR","enemy_hp":1.25,"enemy_speed":1.08,"incoming_damage":1.20,"rewards":1.20},
	{"id":"ultra","name":"ULTRA","enemy_hp":1.55,"enemy_speed":1.16,"incoming_damage":1.50,"rewards":1.45},
	{"id":"impossible","name":"IMKANSIZ","enemy_hp":1.90,"enemy_speed":1.25,"incoming_damage":1.85,"rewards":1.80}
]

static func clamp_index(index: int) -> int:
	return clampi(index, 0, LEVELS.size() - 1)

static func profile(index: int) -> Dictionary:
	return LEVELS[clamp_index(index)].duplicate(true)

static func scale_value(value: int, multiplier: float, minimum: int = 1) -> int:
	return maxi(minimum, int(round(float(value) * multiplier)))
