extends RefCounted
class_name SpecialVisuals

const PROFILES := [
	{"kind":"slash", "color":Color("#df5962"), "base_radius":84.0},
	{"kind":"volley", "color":Color("#9bc8ef"), "base_radius":150.0},
	{"kind":"shield", "color":Color("#7fd0bd"), "base_radius":54.0},
	{"kind":"shockwave", "color":Color("#e9a45e"), "base_radius":210.0},
	{"kind":"chain", "color":Color("#b59be8"), "base_radius":170.0}
]

static func profile(character_id: int) -> Dictionary:
	return PROFILES[clampi(character_id, 0, PROFILES.size() - 1)].duplicate(true)

static func make_effect(character_id: int, origin: Vector2, direction: Vector2, targets: Array[Vector2]) -> Dictionary:
	var data := profile(character_id)
	data["origin"] = origin
	data["direction"] = direction.normalized() if direction.length_squared() > 0.001 else Vector2.UP
	data["targets"] = targets.duplicate()
	data["life"] = 0.52
	data["max_life"] = 0.52
	return data

static func progress(effect: Dictionary) -> float:
	var duration := maxf(0.001, float(effect.get("max_life", 0.52)))
	return clampf(1.0 - float(effect.get("life", 0.0)) / duration, 0.0, 1.0)
