extends RefCounted
class_name CombatFeedback

var buffered_action: String = ""
var buffer_left: float = 0.0
var shake_strength: float = 0.0
var shake_left: float = 0.0
var hitstop_left: float = 0.0

func buffer_action(action: String, duration: float = 0.16) -> void:
	buffered_action = action
	buffer_left = maxf(buffer_left, duration)

func consume_buffered_action() -> String:
	if buffer_left <= 0.0:
		return ""
	var action := buffered_action
	buffered_action = ""
	buffer_left = 0.0
	return action

func add_hit_feedback(power: float, duration: float = 0.12) -> void:
	var safe_power := clampf(power, 0.0, 1.0)
	shake_strength = maxf(shake_strength, safe_power * 7.0)
	shake_left = maxf(shake_left, duration)
	hitstop_left = maxf(hitstop_left, duration * safe_power * 0.35)

func tick(delta: float) -> void:
	var step := maxf(0.0, delta)
	buffer_left = maxf(0.0, buffer_left - step)
	shake_left = maxf(0.0, shake_left - step)
	hitstop_left = maxf(0.0, hitstop_left - step)
	if shake_left <= 0.0:
		shake_strength = 0.0

func shake_offset(seed_value: float) -> Vector2:
	if shake_left <= 0.0:
		return Vector2.ZERO
	return Vector2(sin(seed_value * 71.0), cos(seed_value * 93.0)) * shake_strength
