extends RefCounted
class_name DungeonGraph

const ROOM_TYPES: Array[String] = ["combat", "treasure", "cursed_ritual", "corridor", "trap_hall", "elite", "boss_prep", "boss"]
const BIOMES: Array[String] = ["ash_catacombs", "rotten_arches", "abyss_temple"]
const BIOME_PROFILES := {
	"ash_catacombs": {"light":0.34, "fog":0.62, "particles":"ash", "ground":"cracked_slate", "trap_density":0.22, "enemy_pool":["ash_guard","cinder_wisp","bone_hound"]},
	"rotten_arches": {"light":0.28, "fog":0.78, "particles":"spores", "ground":"rotted_stone", "trap_density":0.31, "enemy_pool":["fungal_brute","spore_shooter","root_priest"]},
	"abyss_temple": {"light":0.18, "fog":0.54, "particles":"void_dust", "ground":"obsidian", "trap_density":0.38, "enemy_pool":["void_knight","rift_archer","echo_acolyte"]}
}

static func generate(seed_value: int, floor_index: int = 1) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var biome := BIOMES[posmod(floor_index - 1, BIOMES.size())]
	var nodes: Array[Dictionary] = [
		_room("entrance", "corridor", 0, 0, 0, biome, "safe"),
		_room("main_1", "combat", 1, 0, 1, biome, "ambush" if rng.randf() < 0.35 else "standard"),
		_room("junction", "corridor", 2, 0, 1, biome, "darkness" if rng.randf() < 0.5 else "standard"),
		_room("side_treasure", "treasure", 2, -1, 2, biome, "sealed_cache"),
		_room("ritual", "cursed_ritual", 3, -1, 3, biome, "curse_choice"),
		_room("trap_hall", "trap_hall", 3, 1, 3, biome, "timed_seal"),
		_room("main_2", "elite", 4, 0, 4, biome, "enemy_synergy"),
		_room("gauntlet", "elite", 5, 0, 5, biome, "enemy_synergy"),
		_room("boss_prep", "boss_prep", 6, 0, 5, biome, "rest_and_resupply"),
		_room("boss", "boss", 7, 0, 6, biome, "phase_arena")
	]
	nodes[3]["key_drop"] = "ritual_key"
	var edges: Array[Dictionary] = [
		_edge("entrance", "main_1"),
		_edge("main_1", "junction"),
		_edge("junction", "main_2"),
		_edge("main_2", "gauntlet"),
		_edge("gauntlet", "boss_prep"),
		_edge("boss_prep", "boss"),
		_edge("junction", "side_treasure"),
		_edge("side_treasure", "ritual"),
		_edge("ritual", "main_2"),
		_edge("junction", "trap_hall"),
		_edge("trap_hall", "main_2")
	]
	edges.append({"from":"side_treasure", "to":"boss_prep", "locked":true, "kind":"shortcut", "key_id":"ritual_key"})
	var rules := {
		"darkness": {"sight_radius": 0.72, "torch_drain": 1.25},
		"timed_seal": {"duration": 18.0 + rng.randf_range(0.0, 8.0), "failure_wave": true},
		"ambush": {"trigger_radius": 170.0, "wave_count": 2},
		"enemy_synergy": {"roles": ["tank", "ranged", "support"]},
		"phase_arena": {"boss_phases": 3, "telegraph_seconds": 1.1},
		"hazard_pool": ["poison_floor", "frost_floor", "ember_vents"],
		"ambush_roles": ["tank", "ranged", "support"]
	}
	return {
		"seed": seed_value,
		"floor": maxi(1, floor_index),
		"biome": biome,
		"biome_profile": BIOME_PROFILES.get(biome, {}).duplicate(true),
		"nodes": nodes,
		"edges": edges,
		"rules": rules,
		"start": "entrance",
		"boss": "boss"
	}

static func _room(id: String, type: String, x: int, y: int, danger: int, biome: String, rule: String) -> Dictionary:
	return {"id":id, "type":type, "x":x, "y":y, "danger":danger, "biome":biome, "rule":rule, "cleared":false, "visited":false, "reward_scale":1.0}

static func _edge(from_id: String, to_id: String) -> Dictionary:
	return {"from":from_id, "to":to_id, "locked":false, "kind":"main"}

static func validate(graph: Dictionary) -> Dictionary:
	var errors: Array[String] = []
	var nodes: Array = graph.get("nodes", [])
	var edges: Array = graph.get("edges", [])
	var ids: Array[String] = []
	for node in nodes:
		var id := String(node.get("id", ""))
		if id.is_empty() or id in ids:
			errors.append("room id missing or duplicated: " + id)
		ids.append(id)
	if not (String(graph.get("start", "")) in ids):
		errors.append("start room missing")
	if not (String(graph.get("boss", "")) in ids):
		errors.append("boss room missing")
	var adjacency: Dictionary = {}
	for id in ids:
		adjacency[id] = []
	for edge in edges:
		var from_id := String(edge.get("from", ""))
		var to_id := String(edge.get("to", ""))
		if not adjacency.has(from_id) or not adjacency.has(to_id):
			errors.append("edge references unknown room")
			continue
		if not bool(edge.get("locked", false)):
			adjacency[from_id].append(to_id)
			adjacency[to_id].append(from_id)
	var visited: Dictionary = {}
	var queue: Array[String] = []
	var start_id := String(graph.get("start", ""))
	if adjacency.has(start_id):
		queue.append(start_id)
		visited[start_id] = true
	while not queue.is_empty():
		var current: String = queue.pop_front()
		for neighbor in adjacency.get(current, []):
			if not visited.has(neighbor):
				visited[neighbor] = true
				queue.append(neighbor)
	if not visited.has(String(graph.get("boss", ""))):
		errors.append("boss is unreachable from start")
	for id in ids:
		if not visited.has(id):
			errors.append("unreachable room: " + id)
	return {"valid": errors.is_empty(), "errors": errors, "reachable_count": visited.size(), "room_count": ids.size()}



static func available_next_rooms(graph: Dictionary, current_id: String, visited: Dictionary, keys: Array[String]) -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	for edge in graph.get("edges", []):
		if String(edge.get("from", "")) != current_id:
			continue
		var target_id := String(edge.get("to", ""))
		if visited.has(target_id) or not can_traverse(edge, keys):
			continue
		for room in graph.get("nodes", []):
			if String(room.get("id", "")) == target_id:
				options.append(room)
				break
	return options

static func can_traverse(edge: Dictionary, keys: Array[String]) -> bool:
	if not bool(edge.get("locked", false)):
		return true
	return String(edge.get("key_id", "")) in keys
