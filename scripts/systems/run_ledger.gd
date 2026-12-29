extends RefCounted
class_name RunLedger

const SAVE_PATH := "user://dungeon_run_ledger.json"

var character_id: int = 0
var rooms_cleared: int = 0
var enemies_killed: int = 0
var damage_dealt: int = 0
var damage_taken: int = 0
var best_combo: int = 0
var current_combo: int = 0
var highest_rank: String = "E"
var curses: Array[String] = []
var relics: Array[String] = []
var result: String = "in_progress"
var seed_value: int = 0
var started_unix: int = 0

func record_hit(damage: int) -> void:
	var safe_damage := maxi(0, damage)
	damage_dealt += safe_damage
	current_combo += 1
	best_combo = maxi(best_combo, current_combo)

func record_damage_taken(damage: int) -> void:
	damage_taken += maxi(0, damage)
	current_combo = 0

func record_kill() -> void:
	enemies_killed += 1

func record_room() -> void:
	rooms_cleared += 1

func finish(won: bool, final_rank: String) -> void:
	result = "victory" if won else "defeat"
	highest_rank = final_rank

func to_dictionary() -> Dictionary:
	return {
		"version": 1,
		"character_id": character_id,
		"rooms_cleared": rooms_cleared,
		"enemies_killed": enemies_killed,
		"damage_dealt": damage_dealt,
		"damage_taken": damage_taken,
		"best_combo": best_combo,
		"highest_rank": highest_rank,
		"curses": curses.duplicate(),
		"relics": relics.duplicate(),
		"result": result,
		"seed": seed_value,
		"started_unix": started_unix
	}

func save(path: String = SAVE_PATH) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("RunLedger: cannot open save path: " + path)
		return false
	file.store_string(JSON.stringify(to_dictionary()))
	return file.get_error() == OK

static func load_dictionary(path: String = SAVE_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	return parsed if parsed is Dictionary else {}

func load_from_dictionary(data: Dictionary) -> void:
	character_id = clampi(int(data.get("character_id", 0)), 0, 4)
	rooms_cleared = maxi(0, int(data.get("rooms_cleared", 0)))
	enemies_killed = maxi(0, int(data.get("enemies_killed", 0)))
	damage_dealt = maxi(0, int(data.get("damage_dealt", 0)))
	damage_taken = maxi(0, int(data.get("damage_taken", 0)))
	best_combo = maxi(0, int(data.get("best_combo", 0)))
	highest_rank = String(data.get("highest_rank", "E"))
	curses.assign(data.get("curses", []))
	relics.assign(data.get("relics", []))
	result = String(data.get("result", "in_progress"))
	seed_value = int(data.get("seed", 0))
	started_unix = maxi(0, int(data.get("started_unix", 0)))
	current_combo = 0
