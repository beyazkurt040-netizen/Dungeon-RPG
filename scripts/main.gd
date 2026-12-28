extends Node2D

const PLAYER_SPEED := 190.0
const PLAYER_MAX_HP := 100
const JOYSTICK_RADIUS := 58.0
const ATTACK_RANGE := 76.0
const ATTACK_COOLDOWN := 0.38
const DODGE_TIME := 0.22
const ROOM_COUNT := 5
const Progression = preload("res://scripts/game/progression.gd")
const PixelArt = preload("res://scripts/game/pixel_art.gd")

const SFX_SAMPLE_RATE := 22050
const DIALOGUE := [
	{"speaker": "YARALI MUHAFIZ", "text": "Sonunda biri geldi... Bu mezarligin altinda eski bir kralin mezari var."},
	{"speaker": "YARALI MUHAFIZ", "text": "Iskeletler gecitleri tuttu. Odalari temizlemeden kuzey kapilari acilmaz."},
	{"speaker": "YARALI MUHAFIZ", "text": "Dikkatli ol. Kralin muhafizi hala taht salonunda..."},
	{"speaker": "SEN", "text": "O halde bu laneti burada bitirecegim."}
]

var player_position := Vector2(480, 285)
var player_direction := Vector2.UP
var player_hp := PLAYER_MAX_HP
var progression = Progression.new()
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
var animation_time := 0.0
var attack_animation_timer := 0.0
var moving := false
var hit_effects: Array[Dictionary] = []
var sound_players: Dictionary = {}
var dialogue_active := true
var dialogue_index := 0

func _ready() -> void:
	_setup_audio()
	_spawn_room()
	queue_redraw()

func _setup_audio() -> void:
	for kind in ["swing", "hit", "hurt", "dodge", "ambient"]:
		var player := AudioStreamPlayer.new()
		player.name = "SFX_" + kind
		add_child(player)
		sound_players[kind] = player
		if kind == "ambient":
			player.volume_db = -29.0
			player.stream = _make_tone(54.0, 2.0, 0.10, true)
			player.play()
		else:
			player.volume_db = -9.0
			var settings := {
				"swing": [260.0, 0.16],
				"hit": [105.0, 0.13],
				"hurt": [78.0, 0.24],
				"dodge": [420.0, 0.12]
			}
			player.stream = _make_tone(settings[kind][0], settings[kind][1], 0.32, false)

func _make_tone(frequency: float, duration: float, volume: float, looping: bool) -> AudioStreamWAV:
	var sample_count := int(SFX_SAMPLE_RATE * duration)
	var samples := PackedByteArray()
	samples.resize(sample_count * 2)
	for i in range(sample_count):
		var t := float(i) / float(SFX_SAMPLE_RATE)
		var envelope := 1.0 if looping else (1.0 - float(i) / float(sample_count))
		var bend := 1.0 + (0.45 * (1.0 - float(i) / float(sample_count)) if not looping else 0.0)
		var wave := sin(TAU * frequency * bend * t)
		if not looping:
			wave = wave * 0.78 + sin(TAU * frequency * 2.1 * t) * 0.22
		var sample := int(clampf(wave * envelope * volume, -1.0, 1.0) * 32767.0)
		samples.encode_s16(i * 2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SFX_SAMPLE_RATE
	stream.stereo = false
	stream.data = samples
	if looping:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = sample_count
	return stream

func _play_sfx(kind: String) -> void:
	if sound_players.has(kind):
		var player: AudioStreamPlayer = sound_players[kind]
		player.stop()
		player.play()

func _advance_dialogue() -> void:
	dialogue_index += 1
	if dialogue_index >= DIALOGUE.size():
		dialogue_active = false
		room_message = "ZINDANA GIRIS"
		message_timer = 2.0
	queue_redraw()

func _input(event: InputEvent) -> void:
	if dialogue_active:
		if event is InputEventScreenTouch and event.pressed:
			_advance_dialogue()
		elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER, KEY_SPACE]:
			_advance_dialogue()
		return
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
	animation_time += delta
	if dialogue_active:
		queue_redraw()
		return
	if game_over or victory:
		queue_redraw()
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	attack_flash = maxf(0.0, attack_flash - delta)
	attack_animation_timer = maxf(0.0, attack_animation_timer - delta)
	for i in range(hit_effects.size() - 1, -1, -1):
		hit_effects[i]["life"] = float(hit_effects[i]["life"]) - delta
		hit_effects[i]["pos"] = hit_effects[i]["pos"] + hit_effects[i]["velocity"] * delta
		hit_effects[i]["velocity"] = hit_effects[i]["velocity"] * 0.88
		if float(hit_effects[i]["life"]) <= 0.0:
			hit_effects.remove_at(i)
	dodge_timer = maxf(0.0, dodge_timer - delta)
	invulnerable_timer = maxf(0.0, invulnerable_timer - delta)
	message_timer = maxf(0.0, message_timer - delta)

	var keyboard_vector := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	var movement := keyboard_vector if keyboard_vector.length() > 0.1 else joystick_vector
	if Input.is_action_just_pressed("ui_accept"):
		_try_attack()
	if Input.is_key_pressed(KEY_SHIFT):
		_try_dodge()
	moving = movement.length() > 0.05
	if moving:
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
	progression = Progression.new()
	player_hp = progression.max_hp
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
	enemies.append({"pos": pos, "hp": hp, "max_hp": hp, "speed": speed, "tint": tint, "boss": is_boss, "xp": 100 if is_boss else 20, "gold": 50 if is_boss else 5 + room_number * 2, "hit_timer": 0.0, "attack_timer": 0.0, "knockback": Vector2.ZERO})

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
			var damage := 18 if enemy["boss"] else 8
			player_hp = maxi(0, player_hp - damage)
			_spawn_hit_effect(player_position, "-%d" % damage, Color("#ff6b70"))
			_play_sfx("hurt")
			enemy["attack_timer"] = 1.15 if enemy["boss"] else 1.0
			invulnerable_timer = 0.55
			if player_hp <= 0:
				game_over = true
		var knockback: Vector2 = enemy.get("knockback", Vector2.ZERO)
		enemy_pos += knockback * delta
		enemy["knockback"] = knockback.move_toward(Vector2.ZERO, 520.0 * delta)
		enemy["pos"] = enemy_pos
		enemies[i] = enemy

func _try_attack() -> void:
	if attack_cooldown > 0.0 or game_over or victory:
		return
	attack_cooldown = ATTACK_COOLDOWN
	attack_flash = 0.22
	attack_animation_timer = 0.22
	_play_sfx("swing")
	for i in range(enemies.size() - 1, -1, -1):
		var enemy: Dictionary = enemies[i]
		var offset: Vector2 = enemy["pos"] - player_position
		var distance := offset.length()
		# Melee hits only enemies inside the forward-facing attack cone.
		var in_front := distance > 0.01 and player_direction.dot(offset / distance) >= 0.65
		if distance <= ATTACK_RANGE and in_front:
			enemy["hp"] = int(enemy["hp"]) - progression.attack_damage
			enemy["hit_timer"] = 0.18
			enemy["knockback"] = (offset / maxf(distance, 0.01)) * (210.0 if enemy["boss"] else 285.0)
			_spawn_hit_effect(enemy["pos"], str(progression.attack_damage), Color("#ffe09a"))
			_play_sfx("hit")
			if int(enemy["hp"]) <= 0:
				_grant_enemy_rewards(enemy)
				enemies.remove_at(i)
			else:
				enemies[i] = enemy
	if enemies.is_empty():
		room_message = "ODA TEMIZLENDI - KUZEY KAPISINA GIT"
		message_timer = 5.0


func _spawn_hit_effect(pos: Vector2, label_text: String, tint: Color) -> void:
	hit_effects.append({"pos": pos, "velocity": Vector2(0, -34), "life": 0.62, "max_life": 0.62, "text": label_text, "color": tint})
	for i in range(7):
		var angle := randf_range(0.0, TAU)
		var speed := randf_range(45.0, 145.0)
		hit_effects.append({"pos": pos, "velocity": Vector2.RIGHT.rotated(angle) * speed, "life": randf_range(0.18, 0.34), "max_life": 0.34, "text": "", "color": tint})

func _grant_enemy_rewards(enemy: Dictionary) -> void:
	var levels_gained: int = progression.grant_rewards(int(enemy.get("xp", 0)), int(enemy.get("gold", 0)))
	if levels_gained > 0:
		player_hp = mini(progression.max_hp, player_hp + 25 * levels_gained)
		room_message = "SEVIYE ATLADIN! SEVIYE %d" % progression.level
		message_timer = 3.0

func _try_dodge() -> void:
	if dodge_timer <= 0.0 and invulnerable_timer <= 0.0 and not game_over and not victory:
		dodge_timer = DODGE_TIME
		invulnerable_timer = 0.35
		_play_sfx("dodge")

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
		var hit := float(enemy["hit_timer"]) > 0.0
		if enemy["boss"]:
			PixelArt.draw_boss(self, p, hit)
		else:
			PixelArt.draw_skeleton(self, p, hit)
		var bar_width := 46.0 if enemy["boss"] else 34.0
		draw_rect(Rect2(p.x - bar_width * 0.5, p.y - 31.0, bar_width, 4), Color("#352629"))
		draw_rect(Rect2(p.x - bar_width * 0.5, p.y - 31.0, bar_width * float(enemy["hp"]) / float(enemy["max_hp"]), 4), Color("#b94a4a"))

	var bob := sin(animation_time * (13.0 if moving else 3.0)) * (2.0 if moving else 0.8)
	var draw_position := player_position + Vector2(0, bob)
	PixelArt.draw_player(self, draw_position, invulnerable_timer > 0.0)
	if attack_animation_timer > 0.0:
		var progress := 1.0 - attack_animation_timer / 0.22
		var swing_angle := player_direction.angle() + lerpf(-1.15, 1.15, progress)
		var blade_start := draw_position + player_direction * 12.0
		var blade_end := draw_position + Vector2.RIGHT.rotated(swing_angle) * 66.0
		draw_line(blade_start, blade_end, Color("#f6d58c"), 8.0, false)
		draw_line(blade_start, blade_end, Color("#fff4d4"), 2.0, false)
		draw_arc(draw_position + player_direction * 22.0, 45.0, player_direction.angle() - 1.0 + progress * 0.3, player_direction.angle() + 0.2 + progress * 0.7, 16, Color(0.9, 0.72, 0.35, 0.85), 3.0)
	for effect in hit_effects:
		var effect_pos: Vector2 = effect["pos"]
		var life_ratio: float = clampf(float(effect["life"]) / float(effect["max_life"]), 0.0, 1.0)
		var tint: Color = effect["color"]
		if String(effect["text"]) == "":
			draw_circle(effect_pos, 2.0 + life_ratio * 2.0, Color(tint.r, tint.g, tint.b, life_ratio))
		else:
			draw_string(ThemeDB.fallback_font, effect_pos, String(effect["text"]), HORIZONTAL_ALIGNMENT_CENTER, -1, 17, Color(tint.r, tint.g, tint.b, life_ratio))

	draw_rect(Rect2(18, 14, 190, 16), Color("#3b282b"))
	draw_rect(Rect2(18, 14, 190.0 * float(player_hp) / float(progression.max_hp), 16), Color("#a43d45"))
	draw_string(ThemeDB.fallback_font, Vector2(20, 44), "CAN %d/%d   LV %d   XP %d/%d   ALTIN %d   ODA %d/%d" % [player_hp, progression.max_hp, progression.level, progression.xp, progression.xp_to_next, progression.gold, room_number, ROOM_COUNT], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#eee4dc"))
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

	if dialogue_active:
		draw_rect(Rect2(0, size.y - 156, size.x, 156), Color(0.035, 0.03, 0.035, 0.96))
		draw_rect(Rect2(18, size.y - 146, size.x - 36, 2), Color("#a63d42"))
		var line: Dictionary = DIALOGUE[dialogue_index]
		draw_string(ThemeDB.fallback_font, Vector2(34, size.y - 112), String(line["speaker"]), HORIZONTAL_ALIGNMENT_LEFT, size.x - 68, 18, Color("#e2b65d"))
		draw_multiline_string(ThemeDB.fallback_font, Vector2(34, size.y - 80), String(line["text"]), HORIZONTAL_ALIGNMENT_LEFT, size.x - 68, 19, 17, Color("#eee4dc"))
		draw_string(ThemeDB.fallback_font, Vector2(size.x - 190, size.y - 18), "DEVAM ET  > ", HORIZONTAL_ALIGNMENT_RIGHT, 150, 14, Color("#d7b778"))
	if game_over or victory:
		draw_rect(Rect2(0, 0, size.x, size.y), Color(0, 0, 0, 0.72))
		var end_text := "YENILDIN - YENIDEN BASLAT" if game_over else "ZINDAN TAMAMLANDI!"
		draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.5), end_text, HORIZONTAL_ALIGNMENT_CENTER, size.x, 30, Color("#f0d9b0"))
		draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.5 + 34), "YENIDEN BASLAMAK ICIN DOKUN", HORIZONTAL_ALIGNMENT_CENTER, size.x, 16, Color("#d4c8b8"))
