extends RefCounted
class_name MoodEngine

const STATES := ["FOCUSED", "FURIOUS", "UNEASY", "ELATED", "EXHAUSTED", "TRANCE"]

static func combat_profile(character_id: int, mood: String, rank_index: int) -> Dictionary:
	var rank_scale := 1.0 + clampf(float(rank_index), 0.0, 7.0) * 0.018
	var profile := {
		"animation_speed": 1.0,
		"attack_cancel": 0.12,
		"dodge_iframes": 0.22,
		"aggro_radius": 1.0,
		"crit_threshold": 1.0,
		"rare_card_weight": 1.0
	}
	match mood:
		"FOCUSED", "KARARLI":
			profile.attack_cancel = 0.18
			profile.dodge_iframes = 0.24
			profile.rare_card_weight = 1.25
		"FURIOUS", "OFKELI":
			profile.animation_speed = 1.18
			profile.attack_cancel = 0.10
			profile.aggro_radius = 1.22
			profile.crit_threshold = 0.92
		"UNEASY", "TEDIRGIN":
			profile.animation_speed = 0.92
			profile.dodge_iframes = 0.28
			profile.aggro_radius = 0.82
		"ELATED", "MUTLU":
			profile.animation_speed = 1.08
			profile.rare_card_weight = 1.18
		"EXHAUSTED", "TUKENMIS":
			profile.animation_speed = 0.82
			profile.attack_cancel = 0.08
			profile.dodge_iframes = 0.16
		"TRANCE", "TRANS":
			profile.animation_speed = 1.12
			profile.attack_cancel = 0.20
			profile.rare_card_weight = 1.35
	profile.animation_speed = float(profile.animation_speed) * rank_scale
	return profile

static func event_transition(current: String, event_name: String) -> String:
	match event_name:
		"room_clear", "perfect_dodge":
			return "ELATED"
		"damage_taken":
			return "UNEASY"
		"gold_spent":
			return "FOCUSED"
		"curse_taken":
			return "TRANCE"
		"low_health":
			return "FURIOUS"
	return current
