extends Node2D

const PLAYER_SPEED := 190.0
const PLAYER_SIZE := Vector2(22, 22)
const JOYSTICK_RADIUS := 58.0

var player_position := Vector2(480, 270)
var joystick_touch_id := -1
var joystick_origin := Vector2.ZERO
var joystick_vector := Vector2.ZERO
var attack_flash := 0.0
var attack_cooldown := 0.0

func _ready() -> void:
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < get_viewport_rect().size.x * 0.55 and joystick_touch_id == -1:
				joystick_touch_id = event.index
				joystick_origin = event.position
				joystick_vector = Vector2.ZERO
			else:
				_try_attack()
		else:
			if event.index == joystick_touch_id:
				joystick_touch_id = -1
				joystick_vector = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == joystick_touch_id:
		var offset: Vector2 = event.position - joystick_origin
		joystick_vector = offset.limit_length(JOYSTICK_RADIUS) / JOYSTICK_RADIUS

func _process(delta: float) -> void:
	var keyboard_vector := Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)
	var movement := keyboard_vector if keyboard_vector.length() > 0.1 else joystick_vector
	if movement.length() > 0.05:
		player_position += movement.normalized() * PLAYER_SPEED * delta

	var bounds := get_viewport_rect().size
	player_position.x = clampf(player_position.x, 18.0, bounds.x - 18.0)
	player_position.y = clampf(player_position.y, 18.0, bounds.y - 18.0)
	attack_flash = maxf(0.0, attack_flash - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	queue_redraw()

func _try_attack() -> void:
	if attack_cooldown <= 0.0:
		attack_flash = 0.16
		attack_cooldown = 0.35

func _draw() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, size), Color("#171719"))

	var tile_size := 32
	for x in range(0, int(size.x) + tile_size, tile_size):
		for y in range(0, int(size.y) + tile_size, tile_size):
			if (x / tile_size + y / tile_size) % 2 == 0:
				draw_rect(Rect2(x, y, tile_size - 1, tile_size - 1), Color("#202023"))

	# Temporary training-room markings.
	draw_rect(Rect2(24, 24, size.x - 48, size.y - 48), Color("#77716a"), false, 3.0)
	draw_rect(Rect2(player_position - PLAYER_SIZE / 2.0, PLAYER_SIZE), Color("#c7cbd1"))
	draw_rect(Rect2(player_position - Vector2(5, 15), Vector2(10, 7)), Color("#8e252b"))

	if attack_flash > 0.0:
		draw_arc(player_position, 42.0, -0.8, 0.8, 16, Color("#d6a34a"), 5.0)

	if joystick_touch_id != -1:
		draw_circle(joystick_origin, JOYSTICK_RADIUS, Color(0.7, 0.7, 0.7, 0.18))
		draw_circle(joystick_origin + joystick_vector * JOYSTICK_RADIUS, 19.0, Color(0.85, 0.85, 0.85, 0.65))

	draw_string(ThemeDB.fallback_font, Vector2(22, 22), "DUNGEON-RPG  |  TEST ROOM", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#e5dddd"))
	draw_string(ThemeDB.fallback_font, Vector2(22, size.y - 18), "Sol taraf: hareket  |  Sağ taraf: deneme saldırısı", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#b7b0aa"))
