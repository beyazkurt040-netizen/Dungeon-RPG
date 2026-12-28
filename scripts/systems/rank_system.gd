extends RefCounted
class_name RankSystem

const Catalog = preload("res://scripts/data/rank_catalog.gd")

static func create_state(character_id: int) -> Dictionary:
	var safe_id := clampi(character_id, 0, 4)
	return {
		"character_id": safe_id,
		"rank_index": 0,
		"rank_xp": 0,
		"branch_id": "",
		"mutations": [],
		"completed_trials": [],
		"rank_history": ["E"]
	}

static func xp_required(rank_index: int) -> int:
	var safe_index := clampi(rank_index, 0, Catalog.RANKS.size() - 1)
	return 100 + safe_index * safe_index * 65 + safe_index * 35

static func rank_name(state: Dictionary) -> String:
	var index := clampi(int(state.get("rank_index", 0)), 0, Catalog.RANKS.size() - 1)
	return Catalog.RANKS[index]

static func grant_xp(state: Dictionary, amount: int) -> Dictionary:
	var gained := maxi(0, amount)
	state["rank_xp"] = int(state.get("rank_xp", 0)) + gained
	var old_index := clampi(int(state.get("rank_index", 0)), 0, Catalog.RANKS.size() - 1)
	var new_index := old_index
	while new_index < Catalog.RANKS.size() - 1 and int(state["rank_xp"]) >= xp_required(new_index):
		state["rank_xp"] = int(state["rank_xp"]) - xp_required(new_index)
		new_index += 1
	if new_index != old_index:
		state["rank_index"] = new_index
		var history: Array = state.get("rank_history", []).duplicate()
		for i in range(old_index + 1, new_index + 1):
			history.append(Catalog.RANKS[i])
		state["rank_history"] = history
	return {"old_rank": Catalog.RANKS[old_index], "new_rank": Catalog.RANKS[new_index], "rank_ups": new_index - old_index, "xp_left": int(state["rank_xp"]), "xp_required": xp_required(new_index)}

static func character_profile(character_id: int) -> Dictionary:
	return Catalog.CHARACTERS.get(clampi(character_id, 0, 4), {}).duplicate(true)

static func get_rank_choices(state: Dictionary, mood: String, seed: int) -> Array[Dictionary]:
	var profile := character_profile(int(state.get("character_id", 0)))
	var mutations: Array = profile.get("mutations", []).duplicate(true)
	var owned: Array = state.get("mutations", [])
	for i in range(mutations.size() - 1, -1, -1):
		if String(mutations[i].get("id", "")) in owned:
			mutations.remove_at(i)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var result: Array[Dictionary] = []
	var target_count := mini(3, mutations.size())
	var rare_bonus := 0.18 if mood == "KARARLI" else (0.12 if mood == "MUTLU" else 0.0)
	while result.size() < target_count:
		var total_weight := 0.0
		var weights: Array[float] = []
		for mutation in mutations:
			var weight := 1.0
			if bool(mutation.get("rare", false)):
				weight += rare_bonus
			if String(mutation.get("mood", "")) == mood:
				weight += 0.65
			weights.append(weight)
			total_weight += weight
		var roll := rng.randf() * total_weight
		var selected_index := 0
		for i in range(weights.size()):
			roll -= weights[i]
			if roll <= 0.0:
				selected_index = i
				break
		var selected: Dictionary = mutations[selected_index]
		result.append(selected.duplicate(true))
		mutations.remove_at(selected_index)
	return result

static func choose_branch(state: Dictionary, branch_id: String) -> bool:
	var profile := character_profile(int(state.get("character_id", 0)))
	for branch in profile.get("branches", []):
		if String(branch.get("id", "")) == branch_id:
			state["branch_id"] = branch_id
			return true
	return false

static func choose_mutation(state: Dictionary, mutation_id: String, offered: Array[Dictionary]) -> bool:
	for mutation in offered:
		if String(mutation.get("id", "")) == mutation_id:
			var selected: Array = state.get("mutations", []).duplicate()
			if mutation_id in selected:
				return false
			selected.append(mutation_id)
			state["mutations"] = selected
			return true
	return false

static func combat_modifiers(character_id: int, mood: String, rank_index: int) -> Dictionary:
	var profile := character_profile(character_id)
	var rank_factor := 1.0 + float(clampi(rank_index, 0, 8)) * 0.025
	var mood_factor := 1.0
	match mood:
		"OFKELI":
			mood_factor = 1.12
		"MUTLU":
			mood_factor = 1.06
		"HUZUNLU":
			mood_factor = 0.94
		_:
			mood_factor = 1.0
	var dodge: Dictionary = profile.get("dodge", {})
	return {
		"attack_speed": mood_factor * rank_factor,
		"dodge_cancel_window": float(dodge.get("cancel_window", 0.12)) * (1.15 if mood == "KARARLI" else 1.0),
		"enemy_aggro_multiplier": 0.9 if mood == "HUZUNLU" else (1.08 if mood == "OFKELI" else 1.0),
		"rare_card_weight": 1.18 if mood in ["KARARLI", "MUTLU"] else 1.0,
		"resource_name": String(profile.get("resource", "Odak")),
		"resource_max": int(profile.get("resource_max", 100))
	}


static func evaluate_trial(state: Dictionary, stats: Dictionary) -> bool:
	var profile := character_profile(int(state.get("character_id", 0)))
	var trial: Dictionary = profile.get("trial", {})
	if trial.is_empty():
		return false
	var trial_id := String(trial.get("id", ""))
	var completed: Array = state.get("completed_trials", [])
	if trial_id in completed:
		return true
	var stat_key := String(trial.get("stat", ""))
	var required := int(trial.get("required", 1))
	if int(stats.get(stat_key, 0)) < required:
		return false
	completed.append(trial_id)
	state["completed_trials"] = completed
	return true
