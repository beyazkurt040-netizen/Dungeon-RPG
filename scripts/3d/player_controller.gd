extends CharacterBody3D
class_name PlayerController3D

signal health_changed(current: float, maximum: float)
signal sp_changed(current: float, maximum: float)
signal attack_started(combo_index: int)
signal hit_confirmed(target: Node, damage: float, critical: bool)
signal died

enum CombatState { IDLE, COMBO_1, COMBO_2, COMBO_3, SKILL, STAGGER, DEAD }

@export var move_speed: float = 5.5
@export var acceleration: float = 18.0
@export var rotation_speed: float = 12.0
@export var gravity: float = 18.0
@export var max_health: float = 100.0
@export var max_sp: float = 100.0
@export var attack_damage: float = 18.0
@export var attack_range: float = 2.2
@export var attack_radius: float = 1.15
@export var combo_reset_time: float = 0.85
@export var hit_stop_scale: float = 0.08
@export var hit_stop_duration: float = 0.045
@export_range(0.001, 0.02) var camera_sensitivity: float = 0.006
@export_range(-80.0, -5.0) var camera_pitch_min: float = -45.0
@export_range(5.0, 80.0) var camera_pitch_max: float = 35.0
@export var camera_pivot: Node3D
@export var attack_origin: Node3D
@export var attack_area: Area3D

var health: float
var sp: float
var _skill_cooldowns: Dictionary = {}
var combat_state: CombatState = CombatState.IDLE
var _camera_dragging: bool = false
var _combo_index: int = 0
var _combo_timer: float = 0.0
var _attack_cooldown: float = 0.0
var _is_attacking: bool = false
var _hit_stop_active: bool = false

func _ready() -> void:
	_ensure_input_actions()
	health = max_health
	sp = max_sp
	floor_snap_length = 0.4
	add_to_group("player")
	collision_layer = 1 << 1
	collision_mask = (1 << 0) | (1 << 2)
	health_changed.emit(health, max_health)
	sp_changed.emit(sp, max_sp)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		_camera_dragging = event.pressed
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if _camera_dragging else Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and _camera_dragging and is_instance_valid(camera_pivot):
		camera_pivot.rotation.y -= event.relative.x * camera_sensitivity
		camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - event.relative.y * camera_sensitivity, deg_to_rad(camera_pitch_min), deg_to_rad(camera_pitch_max))

func _physics_process(delta: float) -> void:
	_combo_timer = maxf(0.0, _combo_timer - delta)
	for skill_id in _skill_cooldowns.keys():
		var remaining: float = _skill_cooldowns[skill_id]
		remaining = maxf(0.0, remaining - delta)
		if remaining <= 0.0:
			_skill_cooldowns.erase(skill_id)
		else:
			_skill_cooldowns[skill_id] = remaining
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	if _combo_timer <= 0.0:
		_combo_index = 0
		if combat_state in [CombatState.COMBO_1, CombatState.COMBO_2, CombatState.COMBO_3]:
			combat_state = CombatState.IDLE
	_move_camera_relative(delta)
	if Input.is_action_just_pressed("attack"):
		try_attack()
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = minf(velocity.y, 0.0)
	move_and_slide()

func _ensure_input_actions() -> void:
	var bindings := {"move_forward": KEY_W, "move_back": KEY_S, "move_left": KEY_A, "move_right": KEY_D, "attack": KEY_SPACE}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		if InputMap.action_get_events(action).is_empty():
			var event := InputEventKey.new()
			event.physical_keycode = bindings[action]
			InputMap.action_add_event(action, event)

func _move_camera_relative(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var basis := global_transform.basis
	if is_instance_valid(camera_pivot):
		basis = camera_pivot.global_transform.basis
	var forward := -basis.z
	var right := basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()
	var direction := (right * input_vector.x + forward * -input_vector.y).normalized()
	var target_velocity := direction * move_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)
	if direction.length_squared() > 0.001:
		var target_yaw := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, rotation_speed * delta)

func try_attack() -> void:
	if _attack_cooldown > 0.0 or _is_attacking:
		return
	_combo_index = (_combo_index % 3) + 1
	combat_state = [CombatState.IDLE, CombatState.COMBO_1, CombatState.COMBO_2, CombatState.COMBO_3][_combo_index]
	_combo_timer = combo_reset_time
	_attack_cooldown = 0.28
	_is_attacking = true
	attack_started.emit(_combo_index)
	await get_tree().create_timer(0.12).timeout
	var hits := _collect_attack_targets()
	for target in hits:
		if target.has_method("take_damage"):
			var damage := attack_damage * (1.0 + 0.15 * (_combo_index - 1))
			var target_3d := target as Node3D
			if target_3d == null:
				continue
			var direction := (target_3d.global_position - global_position).normalized()
			var applied := CombatService.apply_damage(self, target, damage, false, direction * 3.5, &"physical")
			hit_confirmed.emit(target, applied, false)
			_start_hit_stop()
	await get_tree().create_timer(0.16).timeout
	_is_attacking = false
	if combat_state != CombatState.DEAD:
		combat_state = CombatState.IDLE

func activate_skill(skill: SkillData) -> bool:
	if skill == null or combat_state == CombatState.DEAD or sp < skill.sp_cost:
		return false
	var cooldown_left: float = _skill_cooldowns.get(skill.id, 0.0)
	if cooldown_left > 0.0:
		return false
	sp -= skill.sp_cost
	sp_changed.emit(sp, max_sp)
	_skill_cooldowns[skill.id] = skill.cooldown
	combat_state = CombatState.SKILL
	var effect_node: Node3D
	if skill.vfx_scene != null:
		effect_node = PoolManager.acquire(skill.vfx_scene, get_tree().current_scene) as Node3D
		if is_instance_valid(effect_node):
			effect_node.global_position = global_position
	for target in _collect_attack_targets():
		var target_3d := target as Node3D
		if target_3d == null:
			continue
		var direction := (target_3d.global_position - global_position).normalized()
		CombatService.apply_damage(self, target, attack_damage * skill.damage_mult, false, direction * skill.knockback_force, &"physical")
	await get_tree().create_timer(0.25).timeout
	if is_instance_valid(effect_node):
		PoolManager.release(effect_node)
	if combat_state == CombatState.SKILL:
		combat_state = CombatState.IDLE
	return true

func _collect_attack_targets() -> Array[Node]:
	var result: Array[Node] = []
	if is_instance_valid(attack_area):
		for body in attack_area.get_overlapping_bodies():
			if body.is_in_group("mob") or body.is_in_group("mobs"):
				result.append(body)
		return result
	var origin := global_position
	if is_instance_valid(attack_origin):
		origin = attack_origin.global_position
	for node in get_tree().get_nodes_in_group("mobs"):
		if not node is Node3D:
			continue
		var mob := node as Node3D
		var offset := mob.global_position - origin
		var flat := Vector3(offset.x, 0.0, offset.z)
		if flat.length() <= attack_range and flat.normalized().dot(-global_transform.basis.z) > 0.15:
			if flat.length() <= attack_range and absf(offset.y) <= 2.0:
				result.append(node)
	return result

func _start_hit_stop() -> void:
	if _hit_stop_active:
		return
	_hit_stop_active = true
	var previous_scale := Engine.time_scale
	Engine.time_scale = hit_stop_scale
	await get_tree().create_timer(hit_stop_duration, true, false, true).timeout
	Engine.time_scale = previous_scale
	_hit_stop_active = false

func receive_damage(amount: float) -> void:
	health = clampf(health - maxf(amount, 0.0), 0.0, max_health)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		combat_state = CombatState.DEAD
		died.emit()
		set_physics_process(false)
