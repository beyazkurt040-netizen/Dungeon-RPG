extends RefCounted
class_name SaveService

const SCHEMA_VERSION := 2
const SAVE_PATH := "user://dungeon_profile.json"
const BACKUP_PATH := "user://dungeon_profile.backup.json"

static func save_profile(data: Dictionary, path: String = SAVE_PATH) -> bool:
	var payload := {"schema_version":SCHEMA_VERSION, "profile":data.duplicate(true)}
	var encoded := JSON.stringify(payload)
	var backup_path := BACKUP_PATH if path == SAVE_PATH else path + ".bak"
	if FileAccess.file_exists(path):
		var old := FileAccess.open(path, FileAccess.READ)
		if old != null:
			var backup := FileAccess.open(backup_path, FileAccess.WRITE)
			if backup != null:
				backup.store_string(old.get_as_text())
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(encoded)
	return file.get_error() == OK

static func load_profile(path: String = SAVE_PATH) -> Dictionary:
	var primary := _read_payload(path)
	if not primary.is_empty():
		return primary
	var backup_path := BACKUP_PATH if path == SAVE_PATH else path + ".bak"
	var backup := _read_payload(backup_path)
	if not backup.is_empty():
		return backup
	return {"schema_version":SCHEMA_VERSION, "profile":{}, "recovered":false}

static func _read_payload(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parser := JSON.new()
	var parse_error := parser.parse(file.get_as_text())
	if parse_error != OK:
		return {}
	var parsed: Variant = parser.data
	if not parsed is Dictionary:
		return {}
	var version := int(parsed.get("schema_version", 0))
	if version < 1 or version > SCHEMA_VERSION:
		return {}
	var profile: Variant = parsed.get("profile", {})
	if not profile is Dictionary:
		return {}
	return {"schema_version":SCHEMA_VERSION, "profile":profile, "recovered":version != SCHEMA_VERSION}
