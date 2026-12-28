extends Node2D

const PLAYER_SPEED := 190.0
const PLAYER_MAX_HP := 100
const JOYSTICK_RADIUS := 58.0
const ATTACK_RANGE := 76.0
const ATTACK_COOLDOWN := 0.38
const DODGE_TIME := 0.22
const ROOM_COUNT := 5

var player_position := Vector2(480, 285)
var player_direction := Vector2.UP
var player_hp := PLAYER_MAX_HP
var player_max_hp := PLAYER_MAX_HP
var player_level := 1
var player_xp := 0
var xp_to_next_level := 100
var player_gold := 0
var attack_damage := 25
var joystick_touch_id := -1
var joystick_origin := Vector2.ZERO
var joystick_vector := Vector2.ZERO
var attack_cooldown := 0.0
var attack_flash := 0.0
var dodge_timer := 0.0
var invulnerable_timer := 0.0
var room_number := 1
var enemies: Array[Dictionary] = []
var room_message := ""
var message_timer := 0.0
var game_over := false
var victory := false

func _ready() -> void:
	_spawn_room()
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			var screen_size := get_viewport_rect().size
			if game_over or victory:
				_reset_game()
			elif event.position.x < screen_size.x * 0.55 and joystick_touch_id == -1:
				joystick_touch_id = event.index
				joystick_origin = event.position
				joystick_vector = Vector2.ZERO
			elif event.position.x > screen_size.x * 0.68:
				if event.position.y > screen_size.y - 125.0:
					_try_attack()
				elif event.position.y > screen_size.y - 230.0:
					_try_dodge()
		else:
			if event.index == joystick_touch_id:
				joystick_touch_id = -1
				joystick_vector = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == joystick_touch_id:
		var offset: Vector2 = event.position - joystick_origin
		joystick_vector = offset.limit_length(JOYSTICK_RADIUS) / JOYSTICK_RADIUS

func _process(delta: float) -> void:
	if game_over or victory:
		queue_redraw()
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	attack_flash = maxf(0.0, attack_flash - delta)
	dodge_timer = maxf(0.0, dodge_timer - delta)
	invulnerable_timer = maxf(0.0, invulnerable_timer - delta)
	message_timer = maxf(0.0, message_timer - delta)

	var keyboard_vector := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	var movement := keyboard_vector if keyboard_vector.length() > 0.1 else joystick_vector
	if Input.is_action_just_pressed("ui_accept"):
		_try_attack()
	if Input.is_key_pressed(KEY_SHIFT):
		_try_dodge()
	if movement.length() > 0.05:
		player_direction = movement.normalized()
		var speed := PLAYER_SPEED * (2.25 if dodge_timer > 0.0 else 1.0)
		player_position += player_direction * speed * delta

	var bounds := get_viewport_rect().size
	player_position.x = clampf(player_position.x, 34.0, bounds.x - 34.0)
	player_position.y = clampf(player_position.y, 52.0, bounds.y - 42.0)
	_update_enemies(delta)
	_check_room_exit()
	queue_redraw()

func _reset_game() -> void:
	player_max_hp = PLAYER_MAX_HP
	player_hp = player_max_hp
	player_level = 1
	player_xp = 0
	xp_to_next_level = 100
	player_gold = 0
	attack_damage = 25
	room_number = 1
	game_over = false
	victory = false
	_spawn_room()

func _spawn_room() -> void:
	enemies.clear()
	player_position = Vector2(480, 285)
	if room_number == ROOM_COUNT:
		_add_enemy(Vector2(480, 175), 220, 48.0, Color("#a63d42"), true)
	else:
		var count := mini(2 + room_number, 6)
		for i in range(count):
			var x := 220.0 + float((i % 3) * 250)
			var y := 150.0 + float((i / 3) * 180)
			_add_enemy(Vector2(x, y), 35 + room_number * 8, 32.0, Color("#8b7770"), false)
	room_message = "BOSS ODASI" if room_number == ROOM_COUNT else "ODA %d" % room_number
	message_timer = 1.8

func _add_enemy(pos: Vector2, hp: int, speed: float, tint: Color, is_boss: bool) -> void:
	enemies.append({"pos": pos, "hp": hp, "max_hp": hp, "speed": speed, "tint": tint, "boss": is_boss, "xp": 100 if is_boss else 20, "gold": 50 if is_boss else 5 + room_number * 2, "hit_timer": 0.0, "attack_timer": 0.0})

func _update_enemies(delta: float) -> void:
	for i in range(enemies.size() - 1, -1, -1):
		var enemy: Dictionary = enemies[i]
		enemy["hit_timer"] = maxf(0.0, float(enemy["hit_timer"]) - delta)
		enemy["attack_timer"] = maxf(0.0, float(enemy["attack_timer"]) - delta)
		var enemy_pos: Vector2 = enemy["pos"]
		var offset := player_position - enemy_pos
		var distance := offset.length()
		if distance > (48.0 if enemy["boss"] else 30.0):
			if distance > 0.01:
				enemy_pos += offset.normalized() * float(enemy["speed"]) * delta
		elif float(enemy["attack_timer"]) <= 0.0 and invulnerable_timer <= 0.0:
			player_hp = maxi(0, player_hp - (18 if enemy["boss"] else 8))
			enemy["attack_timer"] = 1.15 if enemy["boss"] else 1.0
			invulnerable_timer = 0.55
			if player_hp <= 0:
				game_over = true
		enemy["pos"] = enemy_pos
		enemies[i] = enemy

func _try_attack() -> void:
	if attack_cooldown > 0.0 or game_over or victory:
		return
	attack_cooldown = ATTACK_COOLDOWN
	attack_flash = 0.16
	for i in range(enemies.size() - 1, -1, -1):
		var enemy: Dictionary = enemies[i]
		var offset: Vector2 = enemy["pos"] - player_position
		if offset.length() <= ATTACK_RANGE and (offset.length() < 0.01 or player_direction.dot(offset.normalized()) > -0.15):
			enemy["hp"] = int(enemy["hp"]) - attack_damage
			enemy["hit_timer"] = 0.12
			if int(enemy["hp"]) <= 0:
				_grant_enemy_rewards(enemy)
				enemies.remove_at(i)
			else:
				enemies[i] = enemy
	if enemies.is_empty():
		room_message = "ODA TEMIZLENDI - KUZEY KAPISINA GIT"
		message_timer = 5.0


func _grant_enemy_rewards(enemy: Dictionary) -> void:
	player_xp += int(enemy.get("xp", 0))
	player_gold += int(enemy.get("gold", 0))
	while player_xp >= xp_to_next_level:
		player_xp -= xp_to_next_level
		player_level += 1
		xp_to_next_level = int(round(float(xp_to_next_level) * 1.35))
		player_max_hp += 10
		player_hp = mini(player_max_hp, player_hp + 25)
		attack_damage += 3
		room_message = "SEVIYE ATLADIN! SEVIYE %d" % player_level
		message_timer = 3.0

func _try_dodge() -> void:
	if dodge_timer <= 0.0 and invulnerable_timer <= 0.0 and not game_over and not victory:
		dodge_timer = DODGE_TIME
		invulnerable_timer = 0.35

func _check_room_exit() -> void:
	if enemies.is_empty() and player_position.y < 66.0:
		if room_number >= ROOM_COUNT:
			victory = true
			room_message = "ZINDAN TAMAMLANDI"
		else:
			room_number += 1
			_spawn_room()

func _draw() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, size), Color("#121214"))
	for x in range(32, int(size.x), 32):
		for y in range(48, int(size.y), 32):
			if (x / 32 + y / 32) % 2 == 0:
				draw_rect(Rect2(x, y, 31, 31), Color("#1b1b1f"))
	draw_rect(Rect2(24, 46, size.x - 48, size.y - 70), Color("#625b55"), false, 5.0)
	draw_rect(Rect2(size.x * 0.5 - 38, 42, 76, 10), Color("#b28a48") if enemies.is_empty() else Color("#383438"))

	for enemy in enemies:
		var p: Vector2 = enemy["pos"]
		var tint: Color = enemy["tint"]
		if float(enemy["hit_timer"]) > 0.0:
			tint = Color("#f2d6a0")
		var half := 19.0 if enemy["boss"] else 13.0
		draw_rect(Rect2(p - Vector2(half, half), Vector2.ONE * half * 2.0), tint)
		draw_rect(Rect2(p.x - half, p.y - half - 9, half * 2.0, 4), Color("#352629"))
		draw_rect(Rect2(p.x - half, p.y - half - 9, half * 2.0 * float(enemy["hp"]) / float(enemy["max_hp"]), 4), Color("#b94a4a"))

	var player_color := Color("#8d969f") if invulnerable_timer <= 0.0 else Color("#e2d5bd")
	draw_rect(Rect2(player_position - Vector2(11, 13), Vector2(22, 26)), player_color)
	draw_line(player_position, player_position + player_direction * 22.0, Color("#a73b40"), 5.0)
	if attack_flash > 0.0:
		draw_arc(player_position + player_direction * 28.0, 42.0, -1.1, 1.1, 18, Color("#e2b65d"), 5.0)

	draw_rect(Rect2(18, 14, 190, 16), Color("#3b282b"))
	draw_rect(Rect2(18, 14, 190.0 * float(player_hp) / PLAYER_MAX_HP, 16), Color("#a43d45"))
	draw_string(ThemeDB.fallback_font, Vector2(20, 44), "CAN %d/%d   LV %d   XP %d/%d   ALTIN %d   ODA %d/%d" % [player_hp, player_max_hp, player_level, player_xp, xp_to_next_level, player_gold, room_number, ROOM_COUNT], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#eee4dc"))
	if message_timer > 0.0 or enemies.is_empty():
		draw_string(ThemeDB.fallback_font, Vector2(250, 30), room_message, HORIZONTAL_ALIGNMENT_CENTER, 460, 16, Color("#e2c68d"))

	var button_y := size.y - 76.0
	draw_circle(Vector2(size.x - 86, button_y), 43.0, Color(0.55, 0.16, 0.18, 0.78))
	draw_string(ThemeDB.fallback_font, Vector2(size.x - 111, button_y + 6), "SALDIR", HORIZONTAL_ALIGNMENT_CENTER, 50, 14, Color.WHITE)
	draw_circle(Vector2(size.x - 86, button_y - 102), 34.0, Color(0.3, 0.32, 0.38, 0.78))
	draw_string(ThemeDB.fallback_font, Vector2(size.x - 111, button_y - 97), "KAC", HORIZONTAL_ALIGNMENT_CENTER, 50, 14, Color.WHITE)
	if joystick_touch_id != -1:
		draw_circle(joystick_origin, JOYSTICK_RADIUS, Color(0.7, 0.7, 0.7, 0.18))
		draw_circle(joystick_origin + joystick_vector * JOYSTICK_RADIUS, 19.0, Color(0.85, 0.85, 0.85, 0.65))

	if game_over or victory:
		draw_rect(Rect2(0, 0, size.x, size.y), Color(0, 0, 0, 0.72))
		var end_text := "YENILDIN - YENIDEN BASLAT" if game_over else "ZINDAN TAMAMLANDI!"
		draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.5), end_text, HORIZONTAL_ALIGNMENT_CENTER, size.x, 30, Color("#f0d9b0"))
		draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.5 + 34), "YENIDEN BASLAMAK ICIN DOKUN", HORIZONTAL_ALIGNMENT_CENTER, size.x, 16, Color("#d4c8b8"))
