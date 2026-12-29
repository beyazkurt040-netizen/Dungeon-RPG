extends RefCounted
class_name BossDirector

var phase: int = 1
var max_hp: int = 1000
var hp: int = 1000
var stagger: float = 0.0
var stagger_max: float = 100.0
var telegraph: String = ""
var telegraph_left: float = 0.0
var arena_pattern: String = "outer_ring"

func setup(total_hp: int = 1000) -> void:
	max_hp = maxi(1, total_hp)
	hp = max_hp
	phase = 1
	stagger = 0.0
	telegraph = ""
	telegraph_left = 0.0
	arena_pattern = "outer_ring"

func apply_damage(amount: int, stagger_amount: float = 0.0) -> Dictionary:
	hp = maxi(0, hp - maxi(0, amount))
	stagger = minf(stagger_max, stagger + maxf(0.0, stagger_amount))
	var next_phase := 1
	var ratio := float(hp) / float(max_hp)
	if ratio <= 0.30:
		next_phase = 3
	elif ratio <= 0.65:
		next_phase = 2
	var changed := next_phase > phase
	if changed:
		phase = next_phase
		arena_pattern = ["", "outer_ring", "cross_lanes", "fractured_core"][phase]
	return {"phase": phase, "phase_changed": changed, "stagger_ready": stagger >= stagger_max, "defeated": hp <= 0}

func begin_telegraph(pattern: String, duration: float = 1.0) -> void:
	telegraph = pattern
	telegraph_left = maxf(0.1, duration)

func tick(delta: float) -> void:
	telegraph_left = maxf(0.0, telegraph_left - maxf(0.0, delta))
	if telegraph_left <= 0.0:
		telegraph = ""

func consume_stagger() -> bool:
	if stagger < stagger_max:
		return false
	stagger = 0.0
	return true
