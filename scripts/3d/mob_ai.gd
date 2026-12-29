extends CharacterBody3D
class_name MobAI3D

const LOOT_PICKUP_SCENE: PackedScene = preload("res://scenes/3d/world_pickup.tscn")

signal health_changed(current: float, maximum: float)
signal died(loot_id: String, world_position: Vector3)

enum State { IDLE, PATROL, CHASE, ATTACK, RETURN, DEAD }

@export var mob_data: MobData
@export var max_health: float = 65.0
@export var attack_damage: float = 8.0
@export var move_speed: float = 3.2
@export var aggro_radius: float = 9.0
@export var attack_range: float = 1.8
@export var attack_cooldown: float = 1.4
@export var leash_distance: float = 16.0
@export var knockback_strength: float = 4.0
@export var loot_id: String = "stone_raider_basic"
@export var navigation_agent: NavigationAgent3D
@export var player_path: NodePath

var health: float
var state: State = State.IDLE
var spawn_position: Vector3
var _player: Node3D
var _attack_timer: float = 0.0
var _knockback: Vector3 = Vector3.ZERO

func _ready() -> void:
	if mob_data != null:
		max_health = mob_data.max_hp
		attack_damage = mob_data.atk
		move_speed = mob_data.move_speed
		aggro_radius = mob_data.aggro_radius
		leash_distance = mob_data.leash_radius
		attack_cooldown = mob_data.attack_cooldown
	health = max_health
	spawn_position = global_position
	add_to_group("mob")
	add_to_group("mobs")
	collision_layer = 1 << 2
	collision_mask = (1 << 0) | (1 << 1)
	if not player_path.is_empty():
		_player = get_node_or_null(player_path) as Node3D
	if navigation_agent:
		navigation_agent.path_desired_distance = 0.5
		navigation_agent.target_desired_distance = 1.2
		navigation_agent.avoidance_enabled = true
	health_changed.emit(health, max_health)

func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return
	_attack_timer = maxf(0.0, _attack_timer - delta)
	if _knockback.length() > 0.05:
		velocity.x = _knockback.x
		velocity.z = _knockback.z
		_knockback = _knockback.move_toward(Vector3.ZERO, 14.0 * delta)
	else:
		_update_ai(delta)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = minf(velocity.y, 0.0)
	move_and_slide()

func _update_ai(_delta: float) -> void:
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if not is_instance_valid(_player):
		state = State.IDLE
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)
		return
	var distance := global_position.distance_to(_player.global_position)
	if _player.global_position.distance_to(spawn_position) > leash_distance:
		state = State.RETURN
	elif distance <= aggro_radius:
		state = State.CHASE
	else:
		state = State.IDLE
	if state == State.RETURN:
		_move_to(spawn_position)
		if global_position.distance_to(spawn_position) <= 1.0:
			health = max_health
			state = State.IDLE
			health_changed.emit(health, max_health)
	elif state == State.CHASE:
		if distance <= attack_range:
			state = State.ATTACK
			velocity.x = 0.0
			velocity.z = 0.0
			_face(_player.global_position)
			if _attack_timer <= 0.0:
				_attack_timer = attack_cooldown
				if _player.has_method("receive_damage"):
					_player.receive_damage(attack_damage)
		else:
			_move_to(_player.global_position)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)

func _move_to(destination: Vector3) -> void:
	if navigation_agent and navigation_agent.get_navigation_map().is_valid():
		navigation_agent.target_position = destination
		if navigation_agent.is_navigation_finished():
			return
		var next := navigation_agent.get_next_path_position()
		var direction := (next - global_position)
		direction.y = 0.0
		if direction.length_squared() > 0.01:
			direction = direction.normalized()
			velocity.x = direction.x * move_speed
			velocity.z = direction.z * move_speed
			_face(global_position + direction)
	else:
		var direction := destination - global_position
		direction.y = 0.0
		if direction.length_squared() > 0.1:
			direction = direction.normalized()
			velocity.x = direction.x * move_speed
			velocity.z = direction.z * move_speed
			_face(destination)

func _spawn_loot() -> void:
	if mob_data != null and not mob_data.loot_table.is_empty():
		var spawner := get_tree().get_first_node_in_group("loot_spawner")
		if is_instance_valid(spawner) and spawner.has_method("spawn_from_table"):
			spawner.spawn_from_table(mob_data.loot_table, global_position)
			return
	var pickup := LOOT_PICKUP_SCENE.instantiate() as Area3D
	if pickup == null:
		return
	pickup.set("item_id", StringName(loot_id))
	get_tree().current_scene.add_child(pickup)
	pickup.global_position = global_position + Vector3(0.0, 0.35, 0.0)

func _face(point: Vector3) -> void:
	var direction := point - global_position
	direction.y = 0.0
	if direction.length_squared() > 0.001:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), 0.18)

func get_defense() -> float:
	return mob_data.def if mob_data != null else 0.0

func apply_knockback(impulse: Vector3) -> void:
	_knockback = impulse

func take_damage(amount: float, attacker: Node) -> float:
	if state == State.DEAD:
		return 0.0
	var applied := maxf(amount, 0.0)
	health = clampf(health - applied, 0.0, max_health)
	var source_position := (attacker as Node3D).global_position if attacker is Node3D else global_position - Vector3.FORWARD
	var away := global_position - source_position
	away.y = 0.0
	if away.length_squared() > 0.001:
		_knockback = away.normalized() * knockback_strength
	health_changed.emit(health, max_health)
	if health <= 0.0:
		state = State.DEAD
		died.emit(loot_id, global_position)
		_spawn_loot()
		queue_free()
	return applied
