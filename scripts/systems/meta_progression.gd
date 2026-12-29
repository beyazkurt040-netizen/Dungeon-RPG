extends RefCounted
class_name MetaProgression

const DEFAULT_DATA := {
	"version": 1,
	"soul_shards": 0,
	"health_level": 0,
	"damage_level": 0,
	"runs": 0,
	"total_shards_earned": 0
}
const MAX_LEVEL := 10

static func normalize(raw: Dictionary) -> Dictionary:
	var data := DEFAULT_DATA.duplicate(true)
	data["soul_shards"] = maxi(0, int(raw.get("soul_shards", 0)))
	data["health_level"] = clampi(int(raw.get("health_level", 0)), 0, MAX_LEVEL)
	data["damage_level"] = clampi(int(raw.get("damage_level", 0)), 0, MAX_LEVEL)
	data["runs"] = maxi(0, int(raw.get("runs", 0)))
	data["total_shards_earned"] = maxi(0, int(raw.get("total_shards_earned", 0)))
	return data

static func upgrade_cost(kind: String, level: int) -> int:
	var safe_level := clampi(level, 0, MAX_LEVEL)
	match kind:
		"health":
			return 30 + safe_level * 25
		"damage":
			return 35 + safe_level * 30
	return -1

static func reward_for_run(rooms: int, kills: int, won: bool) -> int:
	var safe_rooms := clampi(rooms, 0, 10)
	var safe_kills := clampi(kills, 0, 500)
	return mini(250, safe_rooms * 4 + int(safe_kills / 5) + (40 if won else 0))

static func award_run(raw: Dictionary, rooms: int, kills: int, won: bool) -> Dictionary:
	var data := normalize(raw)
	var reward := reward_for_run(rooms, kills, won)
	data["soul_shards"] = int(data["soul_shards"]) + reward
	data["total_shards_earned"] = int(data["total_shards_earned"]) + reward
	data["runs"] = int(data["runs"]) + 1
	return {"data": data, "earned": reward}

static func purchase(raw: Dictionary, kind: String) -> Dictionary:
	var data := normalize(raw)
	var level_key := "health_level" if kind == "health" else ("damage_level" if kind == "damage" else "")
	if level_key.is_empty():
		return {"success": false, "reason": "invalid_upgrade", "data": data}
	var level := int(data[level_key])
	if level >= MAX_LEVEL:
		return {"success": false, "reason": "max_level", "data": data}
	var cost := upgrade_cost(kind, level)
	if int(data["soul_shards"]) < cost:
		return {"success": false, "reason": "insufficient_shards", "cost": cost, "data": data}
	data["soul_shards"] = int(data["soul_shards"]) - cost
	data[level_key] = level + 1
	return {"success": true, "cost": cost, "data": data}

static func health_bonus(raw: Dictionary) -> int:
	return int(normalize(raw)["health_level"]) * 8

static func damage_bonus(raw: Dictionary) -> int:
	return int(normalize(raw)["damage_level"]) * 2
