extends RefCounted
class_name CharacterMastery

const LEVEL_THRESHOLDS := [0, 50, 125, 250, 450, 700, 1000, 1400, 1900, 2500]

static func normalize(raw: Variant) -> Dictionary:
	var source: Dictionary = raw if raw is Dictionary else {}
	var result := {
		"runs": maxi(0, int(source.get("runs", 0))),
		"victories": maxi(0, int(source.get("victories", 0))),
		"kills": maxi(0, int(source.get("kills", 0))),
		"rooms": maxi(0, int(source.get("rooms", 0))),
		"points": maxi(0, int(source.get("points", 0))),
		"best_rank_index": clampi(int(source.get("best_rank_index", 0)), 0, 8),
		"best_combo": maxi(0, int(source.get("best_combo", 0)))
	}
	result["victories"] = mini(int(result["victories"]), int(result["runs"]))
	return result

static func level_for_points(points: int) -> int:
	var level := 0
	for index in range(LEVEL_THRESHOLDS.size()):
		if points >= int(LEVEL_THRESHOLDS[index]):
			level = index
	return level

static func points_for_run(rooms: int, kills: int, won: bool) -> int:
	return maxi(0, rooms) * 5 + maxi(0, kills) * 2 + (30 if won else 0)

static func record_run(profile: Dictionary, character_id: int, rooms: int, kills: int, won: bool, best_combo: int, rank_index: int) -> Dictionary:
	var updated := profile.duplicate(true)
	var all: Dictionary = updated.get("character_mastery", {})
	var key := str(clampi(character_id, 0, 4))
	var entry := normalize(all.get(key, {}))
	var earned := points_for_run(rooms, kills, won)
	entry["runs"] = int(entry["runs"]) + 1
	entry["victories"] = int(entry["victories"]) + (1 if won else 0)
	entry["kills"] = int(entry["kills"]) + maxi(0, kills)
	entry["rooms"] = int(entry["rooms"]) + maxi(0, rooms)
	entry["points"] = int(entry["points"]) + earned
	entry["best_combo"] = maxi(int(entry["best_combo"]), maxi(0, best_combo))
	entry["best_rank_index"] = maxi(int(entry["best_rank_index"]), clampi(rank_index, 0, 8))
	all[key] = entry
	updated["character_mastery"] = all
	return {"profile": updated, "earned": earned, "level": level_for_points(int(entry["points"])), "entry": entry}

static func get_character(profile: Dictionary, character_id: int) -> Dictionary:
	var all: Dictionary = profile.get("character_mastery", {})
	return normalize(all.get(str(clampi(character_id, 0, 4)), {}))
