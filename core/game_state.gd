extends Node
class_name GameState3D

signal level_changed(level: int)
signal experience_changed(current: int, required: int)

var level: int = 1
var experience: int = 0
var experience_required: int = 100
var player_hp: float = 100.0
var player_sp: float = 100.0

func add_experience(amount: int) -> void:
	if amount <= 0:
		return
	experience += amount
	while experience >= experience_required:
		experience -= experience_required
		level += 1
		experience_required = roundi(experience_required * 1.18)
		level_changed.emit(level)
	experience_changed.emit(experience, experience_required)
