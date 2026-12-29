extends RefCounted
class_name RelicEngine

const RELICS := {
	"echo_step": {"trigger":"on_dodge", "effect":"shockwave", "power":18},
	"glass_fang": {"trigger":"on_crit", "effect":"bonus_damage", "power":22},
	"last_cinder": {"trigger":"on_low_hp", "effect":"attack_speed", "power":0.18},
	"golden_heart": {"trigger":"on_gold_spend", "effect":"temporary_shield", "power":12},
	"room_soul": {"trigger":"on_room_clear", "effect":"heal", "power":8}
}
const CURSES := {
	"black_bargain": {"trigger":"on_room_clear", "effect":"rank_xp", "power":35, "cost":"max_hp", "cost_value":5},
	"hungry_coin": {"trigger":"on_gold_spend", "effect":"gold_echo", "power":1, "cost":"incoming_damage", "cost_value":0.08},
	"fading_light": {"trigger":"on_low_hp", "effect":"shadow_damage", "power":20, "cost":"torch_radius", "cost_value":0.25}
}

static func available_relics(owned_ids: Array) -> Array[String]:
	var available: Array[String] = []
	for relic_id in RELICS.keys():
		if not String(relic_id) in owned_ids:
			available.append(String(relic_id))
	available.sort()
	return available

static func resolve(trigger: String, relic_ids: Array, curse_ids: Array, context: Dictionary = {}) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	for id in relic_ids:
		var relic: Dictionary = RELICS.get(id, {})
		if String(relic.get("trigger", "")) == trigger:
			results.append({"source":id, "effect":relic.effect, "power":relic.power, "kind":"relic"})
	for id in curse_ids:
		var curse: Dictionary = CURSES.get(id, {})
		if String(curse.get("trigger", "")) == trigger:
			results.append({"source":id, "effect":curse.effect, "power":curse.power, "cost":curse.cost, "cost_value":curse.cost_value, "kind":"curse"})
	return results
