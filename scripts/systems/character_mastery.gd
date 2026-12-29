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
		"best_combo": maxi(0, int(source.get("best_combo", 0))),
		"task_reward_claimed": bool(source.get("task_reward_claimed", false))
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
	var task := task_info(updated, character_id)
	var task_reward := 0
	if bool(task["complete"]) and not bool(entry["task_reward_claimed"]):
		task_reward = int(task["reward"])
		entry["points"] = int(entry["points"]) + task_reward
		entry["task_reward_claimed"] = true
		all[key] = entry
		updated["character_mastery"] = all
	return {"profile": updated, "earned": earned, "task_reward": task_reward, "level": level_for_points(int(entry["points"])), "entry": entry}

static func get_character(profile: Dictionary, character_id: int) -> Dictionary:
	var all: Dictionary = profile.get("character_mastery", {})
	return normalize(all.get(str(clampi(character_id, 0, 4)), {}))

static func task_info(profile: Dictionary, character_id: int) -> Dictionary:
	var entry := get_character(profile, character_id)
	var definitions := [
		{"title":"Golge avcisi", "stat":"kills", "target":100, "reward":40},
		{"title":"Nisan ustasi", "stat":"rooms", "target":50, "reward":40},
		{"title":"Son savunma", "stat":"victories", "target":5, "reward":40},
		{"title":"Kesintisiz yikim", "stat":"best_combo", "target":15, "reward":40},
		{"title":"Ruh dokumacisi", "stat":"runs", "target":10, "reward":40}
	]
	var definition: Dictionary = definitions[clampi(character_id, 0, definitions.size() - 1)]
	var current := int(entry.get(String(definition["stat"]), 0))
	return {
		"title": definition["title"],
		"current": current,
		"target": int(definition["target"]),
		"reward": int(definition["reward"]),
		"complete": current >= int(definition["target"]),
		"claimed": bool(entry["task_reward_claimed"])
	}

static func title_info(character_id: int, level: int) -> Dictionary:
	var titles := [
		["Golgesiz", "Kan Avcisi", "Gece Celladi"],
		["Gezgin Nisan", "Firtina Nisancisi", "Ufuk Hakimi"],
		["Tas Cekirdek", "Siper Ustasi", "Son Kale"],
		["Zincir Kirici", "Savascilarin Kabusu", "Yikim Efsanesi"],
		["Cirilti", "Ruh Dokumacisi", "Kadim Rezonans"]
	]
	var milestones := [3, 6, 9]
	var character_titles: Array = titles[clampi(character_id, 0, titles.size() - 1)]
	var unlocked := 0
	for index in range(milestones.size()):
		if level >= int(milestones[index]):
			unlocked = index + 1
	var current_title := "Acemi"
	if unlocked > 0:
		current_title = String(character_titles[unlocked - 1])
	var next_level := 0
	var next_title := "Maksimum"
	if unlocked < milestones.size():
		next_level = int(milestones[unlocked])
		next_title = String(character_titles[unlocked])
	return {
		"title": current_title,
		"unlocked_count": unlocked,
		"next_level": next_level,
		"next_title": next_title,
		"maxed": unlocked == milestones.size()
	}

static func progress_to_next(points: int) -> Dictionary:
	var level := level_for_points(points)
	if level >= LEVEL_THRESHOLDS.size() - 1:
		return {"level": level, "current": points, "needed": points, "ratio": 1.0}
	var start := int(LEVEL_THRESHOLDS[level])
	var finish := int(LEVEL_THRESHOLDS[level + 1])
	return {"level": level, "current": maxi(0, points - start), "needed": finish - start, "ratio": clampf(float(points - start) / float(finish - start), 0.0, 1.0)}
