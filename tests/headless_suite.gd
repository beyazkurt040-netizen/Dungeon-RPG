extends SceneTree

const RankCatalog = preload("res://scripts/data/rank_catalog.gd")
const RankSystem = preload("res://scripts/systems/rank_system.gd")
const DungeonGraph = preload("res://scripts/systems/dungeon_graph.gd")
const RunLedger = preload("res://scripts/systems/run_ledger.gd")
const MoodEngine = preload("res://scripts/systems/mood_engine.gd")
const BossDirector = preload("res://scripts/systems/boss_director.gd")
const RelicEngine = preload("res://scripts/systems/relic_engine.gd")
const LightEconomy = preload("res://scripts/systems/light_economy.gd")
const EnemyBrain = preload("res://scripts/systems/enemy_brain.gd")
const SaveService = preload("res://scripts/systems/save_service.gd")
const CombatFeedback = preload("res://scripts/systems/combat_feedback.gd")
const ObjectPool = preload("res://scripts/systems/object_pool.gd")
const ChoiceLayout = preload("res://scripts/systems/choice_layout.gd")
const Progression = preload("res://scripts/game/progression.gd")
const DifficultySystem = preload("res://scripts/systems/difficulty_system.gd")
const RoomEventSystem = preload("res://scripts/systems/room_event_system.gd")
const MetaProgression = preload("res://scripts/systems/meta_progression.gd")
const CharacterMastery = preload("res://scripts/systems/character_mastery.gd")
const SpecialVisuals = preload("res://scripts/systems/special_visuals.gd")
const HERO_SHEET: Texture2D = preload("res://assets/hero_sheet.svg")
const ENEMY_SHEET: Texture2D = preload("res://assets/enemy_sheet.svg")
const STONE_FLOOR: Texture2D = preload("res://assets/stone_floor.svg")
const DUNGEON_LOGO: Texture2D = preload("res://assets/dungeon_logo.svg")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var failures: Array[String] = []
	_test_character_matrix(failures)
	_test_choice_layout_and_xp_spending(failures)
	_test_difficulty_scaling(failures)
	_test_room_events(failures)
	_test_meta_progression(failures)
	_test_character_mastery(failures)
	_test_special_visual_profiles(failures)
	_test_visual_assets(failures)
	_test_dungeon_seeds(failures)
	_test_dungeon_routes(failures)
	_test_run_ledger(failures)
	_test_runtime_systems(failures)
	_test_object_pool(failures)
	_test_project_inventory(failures)
	if failures.is_empty():
		print("DUNGEON_TESTS: PASS characters=5 special_visuals=5 ranks=9 class_trials=5 dungeon_seeds=300 route_paths=4 runtime_systems=7 enemy_roles=5 inventory=checked")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _test_choice_layout_and_xp_spending(failures: Array[String]) -> void:
	var viewport := Vector2(960.0, 540.0)
	for option_count in range(1, 7):
		var rects: Array[Rect2] = []
		for option_index in range(option_count):
			var rect := ChoiceLayout.card_rect(viewport, option_count, option_index)
			if rect.size.x <= 0.0 or rect.size.y <= 0.0:
				failures.append("Choice card has invalid dimensions: count=%d index=%d" % [option_count, option_index])
				continue
			if ChoiceLayout.index_at(viewport, option_count, rect.get_center()) != option_index:
				failures.append("Choice hit target mismatch: count=%d index=%d" % [option_count, option_index])
			for previous in rects:
				if rect.intersects(previous):
					failures.append("Choice cards overlap: count=%d" % option_count)
			rects.append(rect)
	if ChoiceLayout.index_at(viewport, 6, Vector2.ZERO) != -1:
		failures.append("Choice hit test accepted a point outside every card")

	var progression = Progression.new()
	progression.xp = 120
	if not progression.spend_xp(80) or progression.xp != 40:
		failures.append("XP purchase did not deduct the exact cost")
	if progression.spend_xp(80) or progression.xp != 40:
		failures.append("XP purchase allowed an unaffordable purchase")
	if not progression.spend_xp(0):
		failures.append("Zero-cost XP transaction should be valid")


func _test_difficulty_scaling(failures: Array[String]) -> void:
	if DifficultySystem.LEVELS.size() != 5:
		failures.append("Difficulty system must expose five tiers")
		return
	var previous_hp := 0.0
	var previous_damage := 0.0
	for index in range(DifficultySystem.LEVELS.size()):
		var profile := DifficultySystem.profile(index)
		var hp := float(profile.get("enemy_hp", 0.0))
		var damage := float(profile.get("incoming_damage", 0.0))
		if hp <= 0.0 or damage <= 0.0:
			failures.append("Difficulty profile has invalid combat multipliers: %d" % index)
		if index > 0 and (hp <= previous_hp or damage <= previous_damage):
			failures.append("Difficulty tiers are not progressively harder: %d" % index)
		previous_hp = hp
		previous_damage = damage
	if String(DifficultySystem.profile(0).get("name", "")) != "BASIT" or String(DifficultySystem.profile(4).get("name", "")) != "IMKANSIZ":
		failures.append("Difficulty tier labels are incorrect")
	if DifficultySystem.scale_value(100, 1.5) != 150 or DifficultySystem.scale_value(1, 0.1) != 1:
		failures.append("Difficulty value scaling failed")
	if DifficultySystem.clamp_index(99) != 4 or DifficultySystem.clamp_index(-1) != 0:
		failures.append("Difficulty index clamping failed")

func _test_meta_progression(failures: Array[String]) -> void:
	var empty := MetaProgression.normalize({})
	if int(empty["soul_shards"]) != 0 or int(empty["health_level"]) != 0:
		failures.append("Meta progression defaults are invalid")
	var awarded := MetaProgression.award_run({}, 5, 20, false)
	var meta: Dictionary = awarded["data"]
	if int(awarded["earned"]) != 24 or int(meta["soul_shards"]) != 24:
		failures.append("Defeat run shard reward calculation failed")
	var victory := MetaProgression.award_run(meta, 10, 50, true)
	meta = victory["data"]
	if int(victory["earned"]) != 90 or int(meta["runs"]) != 2:
		failures.append("Victory run reward or run counter failed")
	meta["soul_shards"] = 1000
	var health_purchase := MetaProgression.purchase(meta, "health")
	if not bool(health_purchase.get("success", false)):
		failures.append("Affordable permanent health upgrade failed")
	meta = health_purchase["data"]
	if int(meta["health_level"]) != 1 or int(meta["soul_shards"]) != 970 or MetaProgression.health_bonus(meta) != 8:
		failures.append("Health upgrade cost or stat bonus failed")
	var damage_purchase := MetaProgression.purchase(meta, "damage")
	if not bool(damage_purchase.get("success", false)):
		failures.append("Affordable permanent damage upgrade failed")
	meta = damage_purchase["data"]
	if int(meta["damage_level"]) != 1 or MetaProgression.damage_bonus(meta) != 2:
		failures.append("Damage upgrade stat bonus failed")
	meta["soul_shards"] = 0
	var rejected := MetaProgression.purchase(meta, "damage")
	if bool(rejected.get("success", true)) or String(rejected.get("reason", "")) != "insufficient_shards":
		failures.append("Meta progression allowed an unaffordable purchase")
	meta["health_level"] = MetaProgression.MAX_LEVEL
	var capped := MetaProgression.purchase(meta, "health")
	if bool(capped.get("success", true)) or String(capped.get("reason", "")) != "max_level":
		failures.append("Meta progression exceeded maximum upgrade level")
	var invalid := MetaProgression.purchase(meta, "unknown")
	if bool(invalid.get("success", true)):
		failures.append("Meta progression accepted an unknown upgrade")

func _test_visual_assets(failures: Array[String]) -> void:
	# Atlas geometry is part of the rendering contract: each creature occupies one 112x96 cell.
	if HERO_SHEET.get_width() != 560 or HERO_SHEET.get_height() != 96:
		failures.append("Hero atlas dimensions changed; expected five 112x96 cells")
	if ENEMY_SHEET.get_width() != 672 or ENEMY_SHEET.get_height() != 96:
		failures.append("Enemy atlas dimensions changed; expected six 112x96 cells")
	if STONE_FLOOR.get_width() != 128 or STONE_FLOOR.get_height() != 128:
		failures.append("Stone floor texture dimensions changed; expected 128x128 tile")
	if DUNGEON_LOGO.get_width() != 1200 or DUNGEON_LOGO.get_height() != 360:
		failures.append("Dungeon title logo dimensions changed; expected 1200x360")
	for resource_path in ["res://assets/hero_sheet.svg", "res://assets/enemy_sheet.svg", "res://assets/stone_floor.svg", "res://assets/dungeon_logo.svg"]:
		if not ResourceLoader.exists(resource_path):
			failures.append("Required visual resource is missing: " + resource_path)

func _test_special_visual_profiles(failures: Array[String]) -> void:
	var kinds: Dictionary = {}
	for character_id in range(5):
		var profile := SpecialVisuals.profile(character_id)
		var kind := String(profile.get("kind", ""))
		if kind.is_empty() or kinds.has(kind):
			failures.append("Hero special visual profile is missing or duplicated: %d" % character_id)
		kinds[kind] = true
		var effect := SpecialVisuals.make_effect(character_id, Vector2(10, 20), Vector2.RIGHT, [Vector2(30, 40)])
		if String(effect.get("kind", "")) != kind or effect.get("origin", Vector2.ZERO) != Vector2(10, 20):
			failures.append("Hero special visual effect data was not initialized: %d" % character_id)
		if absf(SpecialVisuals.progress(effect)) > 0.001:
			failures.append("Hero special visual effect started at an invalid animation phase: %d" % character_id)
		effect["life"] = 0.0
		if absf(SpecialVisuals.progress(effect) - 1.0) > 0.001:
			failures.append("Hero special visual effect did not finish its animation: %d" % character_id)

func _test_character_mastery(failures: Array[String]) -> void:
	var first := CharacterMastery.record_run({}, 0, 5, 10, false, 4, 2)
	var profile: Dictionary = first["profile"]
	var kara := CharacterMastery.get_character(profile, 0)
	if int(first["earned"]) != 45 or int(kara["runs"]) != 1 or int(kara["kills"]) != 10:
		failures.append("Character mastery did not record a defeat run correctly")
	var second := CharacterMastery.record_run(profile, 0, 8, 15, true, 9, 5)
	profile = second["profile"]
	kara = CharacterMastery.get_character(profile, 0)
	if int(kara["runs"]) != 2 or int(kara["victories"]) != 1 or int(kara["rooms"]) != 13:
		failures.append("Character mastery cumulative counters are incorrect")
	if int(kara["points"]) != 145 or int(second["level"]) != 2:
		failures.append("Character mastery points or level threshold failed")
	var sera := CharacterMastery.get_character(profile, 1)
	if int(sera["runs"]) != 0 or int(sera["points"]) != 0:
		failures.append("Character mastery leaked progress between characters")
	var normalized := CharacterMastery.normalize({"runs":-4,"victories":9,"points":-10})
	if int(normalized["runs"]) != 0 or int(normalized["victories"]) != 0 or int(normalized["points"]) != 0:
		failures.append("Character mastery did not sanitize invalid save data")
	var task_profile := {"character_mastery":{"0":{"kills":100,"runs":1,"points":20}}}
	var task := CharacterMastery.task_info(task_profile, 0)
	if not bool(task["complete"]) or int(task["reward"]) != 40:
		failures.append("Character-specific task did not complete at its target")
	var rewarded := CharacterMastery.record_run(task_profile, 0, 1, 1, false, 1, 1)
	var rewarded_entry: Dictionary = CharacterMastery.get_character(rewarded["profile"], 0)
	if int(rewarded["task_reward"]) != 40 or not bool(rewarded_entry["task_reward_claimed"]):
		failures.append("Character-specific task reward was not granted exactly once")
	var repeated := CharacterMastery.record_run(rewarded["profile"], 0, 1, 1, false, 1, 1)
	if int(repeated["task_reward"]) != 0:
		failures.append("Character-specific task reward was granted more than once")
	for character_id in range(5):
		var novice_title := CharacterMastery.title_info(character_id, 0)
		var veteran_title := CharacterMastery.title_info(character_id, 6)
		var legend_title := CharacterMastery.title_info(character_id, 9)
		if String(novice_title["title"]) != "Acemi":
			failures.append("Character mastery novice title is incorrect: %d" % character_id)
		if String(veteran_title["title"]) == "Acemi" or String(veteran_title["title"]) == String(legend_title["title"]):
			failures.append("Character-specific mastery titles did not unlock distinctly: %d" % character_id)
		if int(CharacterMastery.title_info(character_id, 2)["next_level"]) != 3:
			failures.append("First mastery title milestone is incorrect: %d" % character_id)
		if not bool(legend_title["maxed"]) or String(legend_title["next_title"]) != "Maksimum":
			failures.append("Legendary mastery title did not cap correctly: %d" % character_id)
	var capped_progress := CharacterMastery.progress_to_next(2500)
	if int(capped_progress["level"]) != 9 or float(capped_progress["ratio"]) != 1.0:
		failures.append("Mastery progress bar did not handle maximum level")

func _test_room_events(failures: Array[String]) -> void:
	var ambush := RoomEventSystem.new()
	ambush.begin("ambush")
	if not ambush.on_enemy_defeated():
		failures.append("Ambush did not trigger after first enemy defeat")
	if ambush.on_enemy_defeated():
		failures.append("Ambush triggered more than once")
	var seal := RoomEventSystem.new()
	seal.begin("timed_seal", 2.0)
	var first_tick := seal.tick(0.75)
	if bool(first_tick.get("failure_wave", true)) or absf(float(first_tick.get("remaining", 0.0)) - 1.25) > 0.01:
		failures.append("Timed seal countdown failed")
	var expiry := seal.tick(1.3)
	if not bool(expiry.get("failure_wave", false)) or seal.active:
		failures.append("Timed seal did not trigger its failure wave")
	if bool(seal.tick(1.0).get("failure_wave", true)):
		failures.append("Timed seal failure wave repeated")

func _test_character_matrix(failures: Array[String]) -> void:
	var all_mutation_ids: Dictionary = {}
	for character_id in range(5):
		var profile: Dictionary = RankCatalog.CHARACTERS.get(character_id, {})
		if profile.is_empty():
			failures.append("Missing character profile: %d" % character_id)
			continue
		if profile.get("branches", []).size() < 3 or profile.get("mutations", []).size() < 3:
			failures.append("Insufficient branch/mutation pool: %s" % profile.get("id", "unknown"))
		for mutation in profile.get("mutations", []):
			var mutation_id := String(mutation.get("id", ""))
			if all_mutation_ids.has(mutation_id):
				failures.append("Mutation pool collision: " + mutation_id)
			all_mutation_ids[mutation_id] = true
			var mutation_state := RankSystem.create_state(character_id)
			mutation_state["mutations"] = [mutation_id]
			var mutation_effects := RankSystem.build_modifiers(mutation_state)
			var mutation_has_effect := float(mutation_effects.get("damage_mult", 1.0)) != 1.0 or float(mutation_effects.get("attack_speed_mult", 1.0)) != 1.0 or float(mutation_effects.get("incoming_damage_mult", 1.0)) != 1.0 or float(mutation_effects.get("special_mult", 1.0)) != 1.0 or float(mutation_effects.get("crit_bonus", 0.0)) != 0.0 or float(mutation_effects.get("crit_damage_bonus", 0.0)) != 0.0 or float(mutation_effects.get("heal_on_kill", 0.0)) != 0.0 or float(mutation_effects.get("enemy_speed_mult", 1.0)) != 1.0
			if not mutation_has_effect:
				failures.append("Mutation has no combat implementation: " + mutation_id)
		var state := RankSystem.create_state(character_id)
		var trial: Dictionary = profile.get("trial", {})
		var trial_stats: Dictionary = {}
		trial_stats[String(trial.get("stat", ""))] = int(trial.get("required", 1))
		if not RankSystem.evaluate_trial(state, trial_stats):
			failures.append("Class rank trial failed: %s" % profile.get("id", "unknown"))
		var rank_result := RankSystem.grant_xp(state, 1000000)
		if RankSystem.rank_name(state) != "APEX" or int(rank_result["rank_ups"]) != 8:
			failures.append("Rank progression did not reach APEX: %s" % profile.get("id", "unknown"))
		var choices := RankSystem.get_rank_choices(state, "KARARLI", character_id * 7919 + 31)
		if choices.size() != 3:
			failures.append("Rank draft did not return three choices: %s" % profile.get("id", "unknown"))
		var ids: Array[String] = []
		for choice in choices:
			ids.append(String(choice.get("id", "")))
		var unique_ids: Dictionary = {}
		for mutation_id in ids:
			unique_ids[mutation_id] = true
		if unique_ids.size() != ids.size():
			failures.append("Duplicate mutation choice: %s" % profile.get("id", "unknown"))
		var branch_id := String(profile["branches"][0]["id"])
		for branch in profile.get("branches", []):
			var branch_state := RankSystem.create_state(character_id)
			if not RankSystem.choose_branch(branch_state, String(branch.get("id", ""))):
				failures.append("Branch selection rejected valid branch: %s" % branch.get("id", "unknown"))
				continue
			var branch_modifiers := RankSystem.build_modifiers(branch_state)
			var branch_changed := float(branch_modifiers.get("damage_mult", 1.0)) != 1.0 or float(branch_modifiers.get("attack_speed_mult", 1.0)) != 1.0 or float(branch_modifiers.get("incoming_damage_mult", 1.0)) != 1.0 or float(branch_modifiers.get("special_mult", 1.0)) != 1.0 or float(branch_modifiers.get("crit_bonus", 0.0)) != 0.0
			if not branch_changed:
				failures.append("Selected branch has no combat effect: %s" % branch.get("id", "unknown"))
		if not RankSystem.choose_branch(state, branch_id):
			failures.append("Character branch selection failed: %s" % profile.get("id", "unknown"))
		if not RankSystem.choose_mutation(state, String(choices[0]["id"]), choices):
			failures.append("Mutation selection failed: %s" % profile.get("id", "unknown"))
		var mutation_modifiers := RankSystem.build_modifiers(state)
		var mutation_changed := float(mutation_modifiers.get("damage_mult", 1.0)) != 1.0 or float(mutation_modifiers.get("attack_speed_mult", 1.0)) != 1.0 or float(mutation_modifiers.get("incoming_damage_mult", 1.0)) != 1.0 or float(mutation_modifiers.get("special_mult", 1.0)) != 1.0 or float(mutation_modifiers.get("crit_bonus", 0.0)) != 0.0 or float(mutation_modifiers.get("crit_damage_bonus", 0.0)) != 0.0 or float(mutation_modifiers.get("heal_on_kill", 0.0)) != 0.0 or float(mutation_modifiers.get("enemy_speed_mult", 1.0)) != 1.0
		if not mutation_changed:
			failures.append("Selected mutation has no combat effect: %s" % choices[0].get("id", "unknown"))
		var next_choices := RankSystem.get_rank_choices(state, "KARARLI", character_id * 7919 + 97)
		for next_choice in next_choices:
			if String(next_choice.get("id", "")) == String(choices[0].get("id", "")):
				failures.append("Owned mutation was offered again: %s" % profile.get("id", "unknown"))
		var modifiers := RankSystem.combat_modifiers(character_id, "OFKELI", 7)
		if float(modifiers.get("attack_speed", 0.0)) <= 0.0 or float(modifiers.get("dodge_cancel_window", 0.0)) <= 0.0:
			failures.append("Invalid combat modifiers: %s" % profile.get("id", "unknown"))

func _test_dungeon_seeds(failures: Array[String]) -> void:
	for seed_value in range(300):
		var graph := DungeonGraph.generate(seed_value * 104729 + 17, (seed_value % 8) + 1)
		var report := DungeonGraph.validate(graph)
		var duplicate := DungeonGraph.generate(seed_value * 104729 + 17, (seed_value % 8) + 1)
		if JSON.stringify(graph) != JSON.stringify(duplicate):
			failures.append("Dungeon seed is not deterministic: %d" % seed_value)
			return
		if not bool(report.get("valid", false)):
			failures.append("Dungeon seed failed %d: %s" % [seed_value, str(report.get("errors", []))])
			return
	var sample := DungeonGraph.generate(77)
	if sample.get("nodes", []).size() != 10:
		failures.append("Dungeon floor does not contain the expanded 10-room layout")
	var has_gauntlet := false
	for room in sample.get("nodes", []):
		if String(room.get("id", "")) == "gauntlet":
			has_gauntlet = true
	if not has_gauntlet:
		failures.append("Dungeon gauntlet room is missing")
	var locked_edge: Dictionary = {}
	for edge in sample.get("edges", []):
		if bool(edge.get("locked", false)):
			locked_edge = edge
			break
	if locked_edge.is_empty() or DungeonGraph.can_traverse(locked_edge, []) or not DungeonGraph.can_traverse(locked_edge, ["ritual_key"]):
		failures.append("Dungeon key/lock traversal failed")
	if not DungeonGraph.BIOME_PROFILES.has(String(sample.get("biome", ""))):
		failures.append("Dungeon biome profile missing")

func _test_dungeon_routes(failures: Array[String]) -> void:
	for seed_value in range(80):
		var graph := DungeonGraph.generate(seed_value * 65537 + 29, 1)
		for route_kind in range(4):
			var current := "main_1"
			var visited := {"main_1": true}
			var keys: Array[String] = []
			var reached_boss := false
			for step in range(10):
				if current == "boss":
					reached_boss = true
					break
				var options := DungeonGraph.available_next_rooms(graph, current, visited, keys)
				if options.is_empty():
					break
				var selected: Dictionary = options[0]
				if current == "junction":
					var desired: String = ["main_2", "trap_hall", "side_treasure", "side_treasure"][route_kind]
					for candidate in options:
						if String(candidate.get("id", "")) == desired:
							selected = candidate
							break
				elif current == "side_treasure":
					var desired_side: String = "boss_prep" if route_kind == 3 else "ritual"
					for candidate in options:
						if String(candidate.get("id", "")) == desired_side:
							selected = candidate
							break
				current = String(selected.get("id", ""))
				visited[current] = true
				if String(selected.get("key_drop", "")) == "ritual_key":
					keys.append("ritual_key")
			if not reached_boss:
				failures.append("Dungeon branch route failed: seed=%d route=%d" % [seed_value, route_kind])
				return

func _test_run_ledger(failures: Array[String]) -> void:
	var ledger = RunLedger.new()
	ledger.record_hit(17)
	ledger.record_hit(23)
	ledger.record_damage_taken(5)
	ledger.record_room()
	ledger.record_kill()
	ledger.finish(true, "SS")
	var restored = RunLedger.new()
	restored.load_from_dictionary(ledger.to_dictionary())
	if restored.best_combo != 2 or restored.damage_dealt != 40 or restored.rooms_cleared != 1 or restored.highest_rank != "SS":
		failures.append("Run ledger round-trip failed")

func _test_runtime_systems(failures: Array[String]) -> void:
	var furious := MoodEngine.combat_profile(0, "FURIOUS", 7)
	var focused := MoodEngine.combat_profile(1, "FOCUSED", 2)
	if float(furious.get("aggro_radius", 0.0)) <= 1.0 or float(focused.get("attack_cancel", 0.0)) <= 0.12:
		failures.append("Mood combat profile failed")

	var boss := BossDirector.new()
	boss.setup(1000)
	var phase_two := boss.apply_damage(400, 35.0)
	var phase_three := boss.apply_damage(350, 70.0)
	if int(phase_two.get("phase", 0)) != 2 or int(phase_three.get("phase", 0)) != 3:
		failures.append("Boss phase transition failed")
	if not bool(phase_three.get("stagger_ready", false)) or not boss.consume_stagger():
		failures.append("Boss stagger window failed")

	var available_relics := RelicEngine.available_relics(["echo_step", "glass_fang"])
	if available_relics.has("echo_step") or available_relics.has("glass_fang") or available_relics.size() != RelicEngine.RELICS.size() - 2:
		failures.append("Treasure cache offered an owned or missing relic")
	var relic_events := RelicEngine.resolve("on_dodge", ["echo_step"], ["black_bargain"])
	if relic_events.size() != 1 or String(relic_events[0].get("effect", "")) != "shockwave":
		failures.append("Relic trigger resolution failed")
	var curse_events := RelicEngine.resolve("on_room_clear", [], ["black_bargain"])
	if curse_events.size() != 1 or String(curse_events[0].get("effect", "")) != "rank_xp":
		failures.append("Curse trigger resolution failed")

	var light := LightEconomy.new()
	light.fuel = 1.0
	var light_state := light.tick(5.0, true)
	if float(light_state.get("fuel", 100.0)) >= 1.0 or float(light_state.get("radius", 0.0)) < light.minimum_radius:
		failures.append("Light economy failed")
	light.add_fuel(1.0)
	if not light.spend_for_burst(0.2):
		failures.append("Light burst spend failed")

	if EnemyBrain.choose_state("support", 80.0, 0.8, 0.0, true) != EnemyBrain.State.SUPPORT:
		failures.append("Enemy support AI state failed")
	if EnemyBrain.choose_state("ranged", 120.0, 1.0, 0.0) != EnemyBrain.State.AIM:
		failures.append("Enemy ranged AI state failed")
	if EnemyBrain.choose_state("flanker", 120.0, 1.0, 0.0) != EnemyBrain.State.FLANK:
		failures.append("Enemy flanker AI state failed")
	if EnemyBrain.choose_state("tank", 60.0, 1.0, 0.0) != EnemyBrain.State.TELEGRAPH:
		failures.append("Enemy tank telegraph state failed")
	if EnemyBrain.choose_state("bruiser", 30.0, 0.1, 0.0) != EnemyBrain.State.RETREAT:
		failures.append("Enemy low-health retreat state failed")
	if EnemyBrain.choose_state("ranged", 120.0, 1.0, 0.5) != EnemyBrain.State.APPROACH:
		failures.append("Enemy cooldown recovery state failed")

	var feedback := CombatFeedback.new()
	feedback.buffer_action("attack", 0.2)
	feedback.tick(0.05)
	if feedback.consume_buffered_action() != "attack":
		failures.append("Buffered attack input failed")
	feedback.add_hit_feedback(1.0)
	feedback.tick(0.02)
	if feedback.shake_strength <= 0.0:
		failures.append("Combat feedback shake failed")

	var save_path := "user://test_profile_architecture.json"
	var payload := {"mastery":{"highest_rank":"ULTRA","best_combo":17}}
	if not SaveService.save_profile(payload, save_path):
		failures.append("Versioned profile save failed")
	var newer_payload := {"mastery":{"highest_rank":"APEX","best_combo":22}}
	if not SaveService.save_profile(newer_payload, save_path):
		failures.append("Profile backup creation failed")
	var damaged := FileAccess.open(save_path, FileAccess.WRITE)
	if damaged != null:
		damaged.store_string("{broken json")
	var restored := SaveService.load_profile(save_path)
	if int(restored.get("profile", {}).get("mastery", {}).get("best_combo", 0)) != 17:
		failures.append("Versioned profile backup recovery failed")
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	if FileAccess.file_exists(save_path + ".bak"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path + ".bak"))

func _test_object_pool(failures: Array[String]) -> void:
	var pool = ObjectPool.new()
	root.add_child(pool)
	pool.configure_data_capacity(2)
	var first: Dictionary = pool.acquire_data({"text": "HIT", "life": 0.2})
	pool.release_data(first)
	if not first.is_empty():
		failures.append("Released pooled effect was not cleared")
	var reused: Dictionary = pool.acquire_data({"text": "CRIT", "life": 0.4})
	if String(reused.get("text", "")) != "CRIT" or String(first.get("text", "")) != "CRIT":
		failures.append("Pooled effect dictionary was not reused/reset")
	pool.release_data(reused)
	pool.queue_free()

func _test_project_inventory(failures: Array[String]) -> void:
	var script_paths: Array[String] = []
	var scene_paths: Array[String] = []
	_collect_resources("res://", script_paths, scene_paths)
	if script_paths.is_empty() or scene_paths.is_empty():
		failures.append("Project script/scene inventory unexpectedly empty")
		return
	for path in script_paths:
		if ResourceLoader.load(path) == null:
			failures.append("Script failed to load: " + path)
	for path in scene_paths:
		if ResourceLoader.load(path) == null:
			failures.append("Scene failed to load: " + path)

func _collect_resources(folder: String, scripts: Array[String], scenes: Array[String]) -> void:
	var directory := DirAccess.open(folder)
	if directory == null:
		return
	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		if entry != "." and entry != "..":
			var full_path := folder.path_join(entry)
			if directory.current_is_dir():
				if not entry.begins_with("."):
					_collect_resources(full_path, scripts, scenes)
			elif entry.ends_with(".gd"):
				scripts.append(full_path)
			elif entry.ends_with(".tscn"):
				scenes.append(full_path)
		entry = directory.get_next()
	directory.list_dir_end()
