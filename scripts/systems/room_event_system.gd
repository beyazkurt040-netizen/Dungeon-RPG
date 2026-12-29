extends RefCounted
class_name RoomEventSystem

var kind := "standard"
var remaining := 0.0
var active := false
var ambush_triggered := false
var failure_triggered := false

func begin(rule: String, duration: float = 22.0) -> void:
	kind = rule
	remaining = maxf(1.0, duration) if rule == "timed_seal" else 0.0
	active = rule == "timed_seal"
	ambush_triggered = false
	failure_triggered = false

func on_enemy_defeated() -> bool:
	if kind != "ambush" or ambush_triggered:
		return false
	ambush_triggered = true
	return true

func tick(delta: float) -> Dictionary:
	if kind != "timed_seal" or not active:
		return {"remaining": remaining, "failure_wave": false}
	remaining = maxf(0.0, remaining - maxf(0.0, delta))
	if remaining <= 0.0 and not failure_triggered:
		failure_triggered = true
		active = false
		return {"remaining": 0.0, "failure_wave": true}
	return {"remaining": remaining, "failure_wave": false}

func is_timed() -> bool:
	return kind == "timed_seal" and (active or failure_triggered)
