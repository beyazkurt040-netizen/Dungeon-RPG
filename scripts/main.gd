extends Node2D

const PLAYER_SPEED := 190.0
const PLAYER_MAX_HP := 100
const JOYSTICK_RADIUS := 58.0
const ATTACK_RANGE := 76.0
const ATTACK_COOLDOWN := 0.38
const DODGE_TIME := 0.22
const ROOM_COUNT := 10
const Progression = preload("res://scripts/game/progression.gd")
const PixelArt = preload("res://scripts/game/pixel_art.gd")
const RankSystem = preload("res://scripts/systems/rank_system.gd")
const MoodEngine = preload("res://scripts/systems/mood_engine.gd")
const CombatFeedback = preload("res://scripts/systems/combat_feedback.gd")
const DungeonGraph = preload("res://scripts/systems/dungeon_graph.gd")
const RelicEngine = preload("res://scripts/systems/relic_engine.gd")
const LightEconomy = preload("res://scripts/systems/light_economy.gd")
const BossDirector = preload("res://scripts/systems/boss_director.gd")
const EnemyBrain = preload("res://scripts/systems/enemy_brain.gd")
const SaveService = preload("res://scripts/systems/save_service.gd")
const RunLedger = preload("res://scripts/systems/run_ledger.gd")
const ObjectPool = preload("res://scripts/systems/object_pool.gd")
const ChoiceLayout = preload("res://scripts/systems/choice_layout.gd")
const DifficultySystem = preload("res://scripts/systems/difficulty_system.gd")
const RoomEventSystem = preload("res://scripts/systems/room_event_system.gd")
const MetaProgression = preload("res://scripts/systems/meta_progression.gd")
const CharacterMastery = preload("res://scripts/systems/character_mastery.gd")
const SpecialVisuals = preload("res://scripts/systems/special_visuals.gd")
const DUNGEON_LOGO: Texture2D = preload("res://assets/dungeon_logo.svg")

const SFX_SAMPLE_RATE := 22050
const DIALOGUE := [
	{"speaker": "YARALI MUHAFIZ", "text": "Dur... Ben Arven. Mezara girenlerin cogu geri donmedi."},
	{"speaker": "ARVEN", "text": "Kral Vaelor'un muhurlu mezari burasi. Muhafizlari artik onu korumuyor; laneti koruyor."},
	{"speaker": "SEN", "text": "Peki bu laneti nasil durduracagim?"},
	{"speaker": "ARVEN", "text": "Odalarin muhurlarini kir. Guclenmek icin ganimet topla. Taht salonunda ne oldugunu ben de bilmiyorum."},
	{"speaker": "SEN", "text": "O zaman daha fazla beklemeyecegim."}
]

var player_position := Vector2(480, 285)
var player_direction := Vector2.UP
var player_hp := PLAYER_MAX_HP
var progression = Progression.new()
var rank_state: Dictionary = {}
var rank_choice_active := false
var rank_choice_mode := "mutation"
var rank_choice_options: Array[Dictionary] = []
var combat_feedback = CombatFeedback.new()
var dungeon_graph: Dictionary = {}
var current_room_id := "main_1"
var current_room_data: Dictionary = {}
var visited_rooms: Dictionary = {}
var dungeon_keys: Array[String] = []
var path_choice_active := false
var path_choice_options: Array[Dictionary] = []
var owned_relics: Array[String] = []
var owned_curses: Array[String] = []
var light_economy = LightEconomy.new()
var boss_director = BossDirector.new()
var boss_stagger_timer := 0.0
var enemy_spawn_index := 0
var run_ledger = null
var effect_pool = null
var next_attack_bonus := 0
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
var special_effects: Array[Dictionary] = []
var sound_players: Dictionary = {}
var dialogue_active := false
var dialogue_index := 0
var game_state := "menu"
var selected_character := 0
var selected_difficulty := 1
var room_event = RoomEventSystem.new()
var meta_profile: Dictionary = {}
var last_run_shards := 0
var last_run_mastery_bonus := 0
var room_reward_paid := false
var reward_choice_active := false
var special_cooldown := 0.0
var special_power_bonus := 1.0
var attack_sequence := 0
var defense := 0
var total_kills := 0
var menu_time := 0.0
var audio_enabled := true
var game_paused := false
var audio_volume := 0.75
var fallback_hide_queued := false
var current_mood := "KARARLI"
var mood_timer := 0.0
var character_data := [
 {"name":"KARA - KAN KESICISI","role":"GOLGE / INFAZ SUIKASTCISI","story":"Kara, eski bir cellat hanedaninin son varisi. Kan izi ve golge adimiyla hedeflerini avlar.","hp":105,"damage":30,"speed":205.0,"color":Color("#a63d42")},
 {"name":"SERA - RITIM NISANCISI","role":"MENZILLI / ELEMENT KONTROLCUSU","story":"Sera, kuzey kulelerinin keskin nisancisi. Her atisi ritimle guclenir; buz ve prizma izleri birakir.","hp":90,"damage":27,"speed":195.0,"color":Color("#7960a6")},
 {"name":"ORIN - SIPER MUHAFIZI","role":"TAKTIK MUHENDIS / ON CEPHE","story":"Orin, kusatma hatlarinda yetismis bir muhendis. Darbeleri kinetik yuke cevirip siperini dusmanlara karsi kullanir.","hp":135,"damage":24,"speed":165.0,"color":Color("#4b8f9c")},
 {"name":"BOR - YIKAN","role":"MOMENTUM / YIKIM SAVASCISI","story":"Bor, kuzey madenlerinin zincirlerinden kurtuldu. Her darbede ivme ve ofke biriktiren bir yikim savascisi.","hp":145,"damage":32,"speed":155.0,"color":Color("#a87843")},
 {"name":"LYRA - REZONANS MISTIGI","role":"AKIS / ZINCIRLEME BUYUCU","story":"Lyra, kayip bir tapinagin son muhafizi. Ruh akislarini muhurleyerek alanlari ve elementleri birbirine baglar.","hp":100,"damage":28,"speed":185.0,"color":Color("#6d9462")}
]

func _ready() -> void:
	print("DUNGEON_BOOT: main scene _ready entered")
	# Draw the title screen before creating any generated audio buffers.
	RenderingServer.set_default_clear_color(Color("#100f12"))
	game_state = "menu"
	set_process(true)
	set_process_input(true)
	_load_audio_settings()
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, audio_volume)))
	AudioServer.set_bus_mute(0, not audio_enabled)
	# Keep the fallback visible until the first successful menu draw.
	# If rendering fails, the player sees this diagnostic instead of a blank screen.
	print("DUNGEON_BOOT: waiting for first successful draw")
	effect_pool = ObjectPool.new()
	effect_pool.name = "CombatEffectPool"
	add_child(effect_pool)
	effect_pool.configure_data_capacity(256)
	queue_redraw()
	_initialize_audio_after_first_frame()

func _initialize_audio_after_first_frame() -> void:
	await get_tree().process_frame
	await get_tree().create_timer(0.8).timeout
	_setup_audio()

func _load_audio_settings() -> void:
	var profile: Dictionary = SaveService.load_profile().get("profile", {})
	var settings: Dictionary = profile.get("settings", {})
	audio_volume = clampf(float(settings.get("audio_volume", 0.75)), 0.0, 1.0)
	audio_enabled = bool(settings.get("audio_enabled", true))

func _save_audio_settings() -> void:
	var loaded := SaveService.load_profile()
	var profile: Dictionary = loaded.get("profile", {})
	var settings: Dictionary = profile.get("settings", {})
	settings["audio_volume"] = audio_volume
	settings["audio_enabled"] = audio_enabled
	profile["settings"] = settings
	if not SaveService.save_profile(profile):
		push_warning("Audio settings could not be saved.")

func _setup_audio() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, audio_volume)))
	AudioServer.set_bus_mute(0, not audio_enabled)
	for kind in ["swing", "hit", "hurt", "dodge", "magic", "ambient"]:
		var player := AudioStreamPlayer.new()
		player.name = "SFX_" + kind
		add_child(player)
		sound_players[kind] = player
		if kind == "ambient":
			player.volume_db = -18.0
			player.stream = _make_classical_theme()
			player.play()
		else:
			player.volume_db = -9.0
			var settings := {
				"swing": [260.0, 0.16],
				"hit": [105.0, 0.13],
				"hurt": [78.0, 0.24],
				"dodge": [420.0, 0.12],
				"magic": [620.0, 0.28]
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
			var transient := sin(TAU * (frequency * 5.3 + 170.0) * t) * exp(-t * 18.0)
			var grit := sin(TAU * (frequency * 13.7 + 731.0) * t) * exp(-t * 27.0)
			wave = wave * 0.54 + sin(TAU * frequency * 2.1 * t) * 0.21 + transient * 0.17 + grit * 0.08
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

func _make_classical_theme() -> AudioStreamWAV:
	# Soft procedural rendition of Beethoven's public-domain Moonlight Sonata motif.
	var notes := [69.30, 103.83, 138.59, 164.81, 207.65, 277.18, 329.63, 415.30,
		69.30, 103.83, 138.59, 164.81, 207.65, 277.18, 329.63, 415.30]
	var note_length := 0.72
	var count := int(SFX_SAMPLE_RATE * note_length * notes.size())
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in range(count):
		var t := float(i) / float(SFX_SAMPLE_RATE)
		var n := mini(int(t / note_length), notes.size() - 1)
		var local_t := fposmod(t, note_length)
		var envelope := exp(-local_t * 2.5) * minf(1.0, local_t * 16.0)
		var frequency: float = notes[n]
		var tone := sin(TAU * frequency * t) * 0.68 + sin(TAU * frequency * 2.0 * t) * 0.22 + sin(TAU * frequency * 3.0 * t) * 0.10
		data.encode_s16(i * 2, int(clampf(tone * envelope * 0.12, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SFX_SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = count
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

func _start_game() -> void:
	game_state = "game"
	var saved_profile := SaveService.load_profile()
	meta_profile = MetaProgression.normalize(saved_profile.get("profile", {}).get("meta", {}))
	var data: Dictionary = character_data[selected_character]
	progression = Progression.new()
	rank_state = RankSystem.create_state(selected_character)
	var run_seed := int(Time.get_unix_time_from_system())
	dungeon_graph = DungeonGraph.generate(run_seed, 1)
	run_ledger = RunLedger.new()
	run_ledger.character_id = selected_character
	run_ledger.seed_value = run_seed
	run_ledger.started_unix = run_seed
	current_room_id = "entrance"
	visited_rooms = {"entrance": true}
	dungeon_keys.clear()
	owned_relics.clear()
	owned_curses.clear()
	light_economy = LightEconomy.new()
	next_attack_bonus = 0
	special_power_bonus = 1.0
	attack_sequence = 0
	path_choice_active = false
	path_choice_options.clear()
	rank_choice_active = false
	rank_choice_options.clear()
	progression.max_hp = int(data["hp"]) + MetaProgression.health_bonus(meta_profile)
	progression.attack_damage = int(data["damage"]) + MetaProgression.damage_bonus(meta_profile)
	player_hp = progression.max_hp
	room_number = 1
	game_over = false
	victory = false
	total_kills = 0
	current_mood = "KARARLI"
	mood_timer = 0.0
	defense = 0
	dialogue_active = true
	dialogue_index = 0
	_spawn_room()

func _buy_meta_upgrade(kind: String) -> void:
	var loaded := SaveService.load_profile()
	var profile: Dictionary = loaded.get("profile", {})
	var meta := MetaProgression.normalize(profile.get("meta", {}))
	var result := MetaProgression.purchase(meta, kind)
	if not bool(result.get("success", false)):
		match String(result.get("reason", "")):
			"max_level":
				room_message = "KALICI GELISIM MAKSIMUM SEVIYEDE"
			"insufficient_shards":
				room_message = "YETERSIZ RUH PARCASI: %d GEREKLI" % int(result.get("cost", 0))
			_:
				room_message = "GELISIM SATIN ALINAMADI"
		message_timer = 2.0
		queue_redraw()
		return
	profile["meta"] = result["data"]
	if SaveService.save_profile(profile):
		room_message = "KALICI %s GELISTIRILDI" % ("CAN" if kind == "health" else "HASAR")
	else:
		room_message = "KAYIT HATASI: GELISIM UYGULANMADI"
	message_timer = 2.0
	queue_redraw()

func _buy_upgrade(kind: String) -> void:
	match kind:
		"damage":
			if progression.gold < 35:
				room_message = "HASAR GELISIMI ICIN 35 ALTIN GEREKLI"
			else:
				progression.gold -= 35
				_fire_relic_event("on_gold_spend")
				progression.attack_damage += 5
				room_message = "HASAR GELISTIRILDI: +5"
		"armor":
			if progression.gold < 30:
				room_message = "SAVUNMA GELISIMI ICIN 30 ALTIN GEREKLI"
			else:
				progression.gold -= 30
				_fire_relic_event("on_gold_spend")
				progression.max_hp += 20
				player_hp = mini(progression.max_hp, player_hp + 20)
				defense += 1
				room_message = "SAVUNMA GELISTIRILDI: +20 CAN / +1 SAVUNMA"
		"focus":
			if progression.xp < 80:
				room_message = "ODAK GELISIMI ICIN 80 XP GEREKLI"
			else:
				progression.spend_xp(80)
				special_power_bonus += 0.15
				room_message = "ODAK GELISTIRILDI: OZEL YETENEK +15%"
		_:
			room_message = "GECERSIZ GELISIM"
	message_timer = 2.0
	queue_redraw()

func _input(event: InputEvent) -> void:
	if game_state != "game":
		if event is InputEventScreenTouch and event.pressed:
			var p: Vector2 = event.position
			var size := get_viewport_rect().size
			if game_state == "menu":
				if p.y > size.y * 0.53 and p.y < size.y * 0.70:
					game_state = "select"
				elif p.y > size.y * 0.72:
					audio_enabled = not audio_enabled
					AudioServer.set_bus_mute(0, not audio_enabled)
					_save_audio_settings()
			elif game_state == "select":
				if p.y > size.y * 0.10 and p.y < size.y * 0.20:
					selected_difficulty = posmod(selected_difficulty + 1, DifficultySystem.LEVELS.size())
				elif p.y > size.y * 0.82 and p.y < size.y * 0.87:
					_buy_meta_upgrade("health" if p.x < size.x * 0.5 else "damage")
				elif p.y > size.y * 0.87:
					_start_game()
				elif p.x < size.x * 0.22:
					selected_character = (selected_character + character_data.size() - 1) % character_data.size()
				elif p.x > size.x * 0.78:
					selected_character = (selected_character + 1) % character_data.size()
				else:
					_start_game()
			queue_redraw()
		elif event is InputEventKey and event.pressed and not event.echo:
			if event.keycode in [KEY_ENTER, KEY_SPACE]:
				if game_state == "menu":
					game_state = "select"
				elif game_state == "select":
					_start_game()
			elif game_state == "select" and event.keycode in [KEY_LEFT, KEY_A]:
				selected_character = (selected_character + character_data.size() - 1) % character_data.size()
			elif game_state == "select" and event.keycode in [KEY_RIGHT, KEY_D]:
				selected_character = (selected_character + 1) % character_data.size()
			elif game_state == "select" and event.keycode in [KEY_UP, KEY_W, KEY_DOWN, KEY_S]:
				var direction := 1 if event.keycode in [KEY_UP, KEY_W] else -1
				selected_difficulty = posmod(selected_difficulty + direction, DifficultySystem.LEVELS.size())
			queue_redraw()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_toggle_pause()
		return
	if game_paused:
		if event is InputEventScreenTouch and event.pressed:
			var pause_size := get_viewport_rect().size
			var pause_point: Vector2 = event.position
			if pause_point.y > pause_size.y * 0.38 and pause_point.y < pause_size.y * 0.53:
				game_paused = false
			elif pause_point.y > pause_size.y * 0.53 and pause_point.y < pause_size.y * 0.66:
				game_paused = false
				_reset_game()
			elif pause_point.y > pause_size.y * 0.68 and pause_point.y < pause_size.y * 0.78:
				if pause_point.x < pause_size.x * 0.5:
					audio_volume = maxf(0.0, audio_volume - 0.1)
				else:
					audio_volume = minf(1.0, audio_volume + 0.1)
				AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, audio_volume)))
				_save_audio_settings()
			elif pause_point.y > pause_size.y * 0.78 and pause_point.y < pause_size.y * 0.90:
				audio_enabled = not audio_enabled
				AudioServer.set_bus_mute(0, not audio_enabled)
				_save_audio_settings()
			queue_redraw()
		elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER, KEY_SPACE]:
			game_paused = false
		return
	if event is InputEventScreenTouch and event.pressed and event.position.x > get_viewport_rect().size.x - 78.0 and event.position.y >= 56.0 and event.position.y <= 108.0:
		_toggle_pause()
		return
	if rank_choice_active:
		if event is InputEventScreenTouch and event.pressed:
			var size := get_viewport_rect().size
			var selected := ChoiceLayout.index_at(size, rank_choice_options.size(), event.position)
			if selected >= 0:
				_choose_rank_choice(selected)
		elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_1, KEY_2, KEY_3]:
			_choose_rank_choice(int(event.keycode - KEY_1))
		return
	if path_choice_active:
		if event is InputEventScreenTouch and event.pressed:
			var size := get_viewport_rect().size
			var selected := ChoiceLayout.index_at(size, path_choice_options.size(), event.position)
			if selected >= 0:
				_choose_dungeon_path(selected)
		elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6]:
			_choose_dungeon_path(int(event.keycode - KEY_1))
		return
	if reward_choice_active:
		if event is InputEventScreenTouch and event.pressed:
			var size := get_viewport_rect().size
			var selected := ChoiceLayout.index_at(size, 3, event.position)
			if selected >= 0:
				_choose_room_reward(selected)
		elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_1, KEY_2, KEY_3]:
			_choose_room_reward(int(event.keycode - KEY_1))
		return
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
			elif event.position.x > screen_size.x - 250.0 and event.position.y < 60.0:
				if event.position.x < screen_size.x - 164.0:
					_buy_upgrade("focus")
				elif event.position.x < screen_size.x - 86.0:
					_buy_upgrade("damage")
				else:
					_buy_upgrade("armor")
			elif event.position.x > screen_size.x * 0.68:
				if event.position.y > screen_size.y - 125.0:
					_try_attack()
				elif event.position.y > screen_size.y - 230.0:
					_try_dodge()
				elif event.position.y > screen_size.y - 330.0:
					_use_special()
		else:
			if event.index == joystick_touch_id:
				joystick_touch_id = -1
				joystick_vector = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == joystick_touch_id:
		var offset: Vector2 = event.position - joystick_origin
		joystick_vector = offset.limit_length(JOYSTICK_RADIUS) / JOYSTICK_RADIUS

func _process(delta: float) -> void:
	animation_time += delta
	menu_time += delta
	if game_state != "game":
		queue_redraw()
		return
	if game_paused:
		queue_redraw()
		return
	if dialogue_active or reward_choice_active or rank_choice_active or path_choice_active:
		queue_redraw()
		return
	if game_over or victory:
		queue_redraw()
		return
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	var in_darkness := String(current_room_data.get("rule", "")) == "darkness"
	light_economy.tick(delta, in_darkness)
	boss_director.tick(delta)
	boss_stagger_timer = maxf(0.0, boss_stagger_timer - delta)
	combat_feedback.tick(delta)
	if attack_cooldown <= 0.0 and not combat_feedback.buffered_action.is_empty():
		if combat_feedback.consume_buffered_action() == "attack":
			_try_attack()
	special_cooldown = maxf(0.0, special_cooldown - delta * (1.2 if current_mood == "KARARLI" else 1.0))
	if mood_timer > 0.0:
		mood_timer = maxf(0.0, mood_timer - delta)
	var room_event_result := room_event.tick(delta)
	if bool(room_event_result.get("failure_wave", false)):
		_spawn_event_wave(3, "MUHUR BOZULDU: TAKVIYE DALGASI")
		if mood_timer <= 0.0:
			current_mood = "KARARLI"
	attack_flash = maxf(0.0, attack_flash - delta)
	attack_animation_timer = maxf(0.0, attack_animation_timer - delta)
	for i in range(special_effects.size() - 1, -1, -1):
		special_effects[i]["life"] = float(special_effects[i]["life"]) - delta
		if float(special_effects[i]["life"]) <= 0.0:
			special_effects.remove_at(i)
	for i in range(hit_effects.size() - 1, -1, -1):
		hit_effects[i]["life"] = float(hit_effects[i]["life"]) - delta
		hit_effects[i]["pos"] = hit_effects[i]["pos"] + hit_effects[i]["velocity"] * delta
		hit_effects[i]["velocity"] = hit_effects[i]["velocity"] * 0.88
		if float(hit_effects[i]["life"]) <= 0.0:
			effect_pool.release_data(hit_effects[i])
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
		var base_speed := float(character_data[selected_character]["speed"])
		var mood_speed := 1.15 if current_mood == "MUTLU" else 1.0
		var build := RankSystem.build_modifiers(rank_state)
		var speed := base_speed * mood_speed * float(build.get("move_speed_mult", 1.0)) * (2.25 if dodge_timer > 0.0 else 1.0)
		player_position += player_direction * speed * delta

	var bounds := get_viewport_rect().size
	player_position.x = clampf(player_position.x, 34.0, bounds.x - 34.0)
	player_position.y = clampf(player_position.y, 52.0, bounds.y - 42.0)
	_update_enemies(delta)
	_check_room_exit()
	queue_redraw()

func _toggle_pause() -> void:
	if game_state != "game" or dialogue_active or reward_choice_active or rank_choice_active or path_choice_active or game_over or victory:
		return
	game_paused = not game_paused
	queue_redraw()

func _reset_game() -> void:
	game_paused = false
	game_state = "menu"
	dialogue_active = false
	queue_redraw()

func _spawn_room() -> void:
	enemies.clear()
	enemy_spawn_index = 0
	room_reward_paid = false
	special_effects.clear()
	reward_choice_active = false
	path_choice_active = false
	player_position = Vector2(480, 285)
	current_room_data = {}
	for room in dungeon_graph.get("nodes", []):
		if String(room.get("id", "")) == current_room_id:
			current_room_data = room
			break
	if current_room_data.is_empty():
		push_error("Dungeon room node missing: " + current_room_id)
		game_over = true
		return
	var room_type := String(current_room_data.get("type", "combat"))
	var danger := int(current_room_data.get("danger", 1))
	var room_rule := String(current_room_data.get("rule", "standard"))
	var timed_rules: Dictionary = dungeon_graph.get("rules", {}).get("timed_seal", {})
	room_event.begin(room_rule, float(timed_rules.get("duration", 22.0)))
	if room_type == "boss":
		boss_director = BossDirector.new()
		boss_director.setup(DifficultySystem.scale_value(1050, float(DifficultySystem.profile(selected_difficulty).get("enemy_hp", 1.0)), 1))
		boss_stagger_timer = 0.0
		_add_enemy(Vector2(480, 175), 1050, 58.0, Color("#a63d42"), true)
		_add_enemy(Vector2(340, 190), 210, 42.0, Color("#76505c"), false)
		_add_enemy(Vector2(620, 190), 210, 42.0, Color("#76505c"), false)
		_add_enemy(Vector2(480, 340), 260, 36.0, Color("#76505c"), false)
	elif room_type == "treasure":
		_add_enemy(Vector2(390, 250), 92 + danger * 12, 37.0, Color("#b58b4e"), false)
		_add_enemy(Vector2(570, 310), 104 + danger * 14, 34.0, Color("#8f6b4f"), false)
	elif room_type not in ["boss_prep", "corridor"]:
		var count := clampi(2 + danger + room_number / 2 + selected_difficulty, 2, 12)
		for i in range(count):
			var angle := TAU * float(i) / float(count)
			var spawn_pos := Vector2(480, 285) + Vector2.RIGHT.rotated(angle) * (105.0 + float(i % 3) * 24.0)
			_add_enemy(spawn_pos, 52 + danger * 16, 36.0 + danger * 3.0, Color("#8b7770"), false)
	var biome_name := String(dungeon_graph.get("biome", "unknown")).to_upper()
	room_message = "%s  |  %s" % [room_type.to_upper(), biome_name]
	message_timer = 1.8

func _spawn_event_wave(count: int, message: String) -> void:
	for i in range(count):
		var angle := TAU * float(i) / float(maxi(1, count)) + randf_range(-0.22, 0.22)
		var spawn_pos := player_position + Vector2.RIGHT.rotated(angle) * 205.0
		var bounds := get_viewport_rect().size
		spawn_pos.x = clampf(spawn_pos.x, 48.0, bounds.x - 48.0)
		spawn_pos.y = clampf(spawn_pos.y, 100.0, bounds.y - 70.0)
		_add_enemy(spawn_pos, 66 + room_number * 8, 39.0 + room_number * 2.0, Color("#b56c55"), false)
	room_message = message
	message_timer = 2.4
	queue_redraw()

func _add_enemy(pos: Vector2, hp: int, speed: float, tint: Color, is_boss: bool) -> void:
	var roles := ["bruiser", "flanker", "ranged", "support", "tank"]
	var difficulty := DifficultySystem.profile(selected_difficulty)
	var scaled_hp := DifficultySystem.scale_value(hp, float(difficulty.get("enemy_hp", 1.0)), 1)
	var scaled_speed := speed * float(difficulty.get("enemy_speed", 1.0))
	var role: String = "boss" if is_boss else String(roles[enemy_spawn_index % roles.size()])
	enemy_spawn_index += 1
	enemies.append({"pos": pos, "hp": scaled_hp, "max_hp": scaled_hp, "speed": scaled_speed, "tint": tint, "boss": is_boss, "role": role, "strafe_side": -1.0 if enemy_spawn_index % 2 == 0 else 1.0, "xp": 100 if is_boss else 20, "gold": 50 if is_boss else 5 + room_number * 2, "hit_timer": 0.0, "attack_timer": 0.0, "telegraph_timer": 0.0, "knockback": Vector2.ZERO})

func _update_enemies(delta: float) -> void:
	for i in range(enemies.size() - 1, -1, -1):
		var enemy: Dictionary = enemies[i]
		enemy["hit_timer"] = maxf(0.0, float(enemy["hit_timer"]) - delta)
		enemy["attack_timer"] = maxf(0.0, float(enemy["attack_timer"]) - delta)
		var was_telegraphing := float(enemy.get("telegraph_timer", 0.0)) > 0.0
		enemy["telegraph_timer"] = maxf(0.0, float(enemy.get("telegraph_timer", 0.0)) - delta)
		var enemy_pos: Vector2 = enemy["pos"]
		var offset := player_position - enemy_pos
		var distance := offset.length()
		var enemy_speed_multiplier := float(RankSystem.build_modifiers(rank_state).get("enemy_speed_mult", 1.0))
		if bool(enemy["boss"]):
			if boss_stagger_timer <= 0.0 and not was_telegraphing and float(enemy["attack_timer"]) <= 0.0 and distance <= 190.0:
				var pattern: String = String(["ring_burst", "cross_lanes", "fractured_core"][clampi(boss_director.phase - 1, 0, 2)])
				enemy["telegraph_timer"] = 0.9
				boss_director.begin_telegraph(pattern, 0.9)
			elif was_telegraphing and float(enemy["telegraph_timer"]) <= 0.0:
				_resolve_boss_attack(enemy_pos, distance)
				enemy["attack_timer"] = 1.35
			if distance > 48.0 and boss_stagger_timer <= 0.0 and not was_telegraphing and distance > 0.01:
				var boss_ratio := float(enemy["hp"]) / float(enemy["max_hp"])
				var chase_speed := float(enemy["speed"]) * (1.0 if boss_ratio > 0.55 else 1.45)
				enemy_pos += offset.normalized() * chase_speed * enemy_speed_multiplier * delta
		else:
			var role := String(enemy.get("role", "bruiser"))
			var ally_needs_support := _nearest_wounded_ally(enemy_pos) >= 0
			var ai_state := EnemyBrain.choose_state(role, distance, float(enemy["hp"]) / float(enemy["max_hp"]), float(enemy["attack_timer"]), ally_needs_support)
			match ai_state:
				EnemyBrain.State.APPROACH:
					if distance > 0.01:
						enemy_pos += offset.normalized() * float(enemy["speed"]) * enemy_speed_multiplier * delta
				EnemyBrain.State.FLANK:
					if distance > 0.01:
						var tangent := Vector2(-offset.y, offset.x).normalized() * float(enemy.get("strafe_side", 1.0))
						var radial := offset.normalized() * (0.65 if distance > 100.0 else -0.25)
						enemy_pos += (tangent * 0.82 + radial).normalized() * float(enemy["speed"]) * enemy_speed_multiplier * delta
				EnemyBrain.State.AIM:
					if distance < 112.0 and distance > 0.01:
						enemy_pos -= offset.normalized() * float(enemy["speed"]) * 0.65 * enemy_speed_multiplier * delta
					if distance <= 255.0 and float(enemy["attack_timer"]) <= 0.0 and not was_telegraphing:
						enemy["telegraph_timer"] = 0.72
				EnemyBrain.State.SUPPORT:
					var ally_index := _nearest_wounded_ally(enemy_pos)
					if ally_index >= 0:
						var ally: Dictionary = enemies[ally_index]
						if enemy_pos.distance_to(ally["pos"]) > 46.0:
							enemy_pos += (ally["pos"] - enemy_pos).normalized() * float(enemy["speed"]) * enemy_speed_multiplier * delta
						elif float(enemy["attack_timer"]) <= 0.0:
							ally["hp"] = mini(int(ally["max_hp"]), int(ally["hp"]) + 28)
							ally["hit_timer"] = 0.25
							enemies[ally_index] = ally
							enemy["attack_timer"] = 4.5
							_spawn_hit_effect(ally["pos"], "+28", Color("#83c99a"))
					elif distance > 0.01:
						enemy_pos -= offset.normalized() * float(enemy["speed"]) * 0.7 * enemy_speed_multiplier * delta
				EnemyBrain.State.TELEGRAPH:
					if distance > 0.01:
						enemy_pos += offset.normalized() * float(enemy["speed"]) * 0.35 * enemy_speed_multiplier * delta
					if not was_telegraphing and float(enemy["attack_timer"]) <= 0.0:
						enemy["telegraph_timer"] = 0.85
				EnemyBrain.State.ATTACK:
					if distance > 0.01:
						enemy_pos += offset.normalized() * float(enemy["speed"]) * enemy_speed_multiplier * delta
			if was_telegraphing and float(enemy["telegraph_timer"]) <= 0.0:
				if role == "ranged":
					if distance <= 285.0:
						_apply_player_damage(11)
						_spawn_hit_effect(player_position, "UZAK VURUS", Color("#c58ee0"))
				elif role == "tank":
					if distance <= 94.0:
						_apply_player_damage(15)
						_spawn_hit_effect(player_position, "AGIR DARBE", Color("#e0a35f"))
				enemy["attack_timer"] = 2.1 if role == "tank" else 1.7
			elif distance <= 32.0 and role in ["bruiser", "flanker"] and float(enemy["attack_timer"]) <= 0.0:
				_apply_player_damage(8)
				enemy["attack_timer"] = 1.1
		var knockback: Vector2 = enemy.get("knockback", Vector2.ZERO)
		enemy_pos += knockback * delta
		enemy["knockback"] = knockback.move_toward(Vector2.ZERO, 520.0 * delta)
		enemy["pos"] = enemy_pos
		enemies[i] = enemy

func _nearest_wounded_ally(from_position: Vector2) -> int:
	var best_index := -1
	var best_distance := 180.0
	for ally_index in range(enemies.size()):
		var ally: Dictionary = enemies[ally_index]
		if bool(ally.get("boss", false)) or int(ally["hp"]) >= int(ally["max_hp"]):
			continue
		var distance := from_position.distance_to(ally["pos"])
		if distance < best_distance:
			best_distance = distance
			best_index = ally_index
	return best_index

func _apply_player_damage(raw_damage: int) -> void:
	if invulnerable_timer > 0.0:
		return
	var mood_guard := 0.25 if current_mood == "HUZUNLU" else 0.0
	var build := RankSystem.build_modifiers(rank_state)
	var difficulty := DifficultySystem.profile(selected_difficulty)
	var scaled_raw_damage := DifficultySystem.scale_value(raw_damage, float(difficulty.get("incoming_damage", 1.0)), 1)
	var damage := maxi(1, int(round(float(scaled_raw_damage - defense) * (1.0 - mood_guard) * float(build.get("incoming_damage_mult", 1.0)))))
	player_hp = maxi(0, player_hp - damage)
	if run_ledger != null:
		run_ledger.record_damage_taken(damage)
	if player_hp <= int(progression.max_hp * 0.30):
		next_attack_bonus = mini(40, next_attack_bonus + _fire_relic_event("on_low_hp"))
	_set_mood("HUZUNLU" if player_hp <= int(progression.max_hp * 0.30) else "OFKELI", 5.0)
	_spawn_hit_effect(player_position, "-%d" % damage, Color("#ff6b70"))
	_play_sfx("hurt")
	invulnerable_timer = 0.55
	if player_hp <= 0:
		game_over = true
		_save_run_result(false)

func _resolve_boss_attack(boss_position: Vector2, distance: float) -> void:
	if invulnerable_timer > 0.0 or boss_stagger_timer > 0.0:
		return
	var phase: int = int(boss_director.phase)
	var hits := false
	if phase == 1:
		hits = distance <= 150.0
	elif phase == 2:
		var delta_position := player_position - boss_position
		hits = absf(delta_position.x) <= 58.0 or absf(delta_position.y) <= 58.0
	else:
		hits = distance <= 205.0
	if hits:
		_apply_player_damage(18 if phase < 3 else 25)
		_spawn_hit_effect(boss_position, "BOSS FAZI %d" % phase, Color("#d77b83"))


func _damage_enemy(index: int, amount: int, force: float) -> void:
	var enemy: Dictionary = enemies[index]
	if bool(enemy.get("boss", false)):
		var boss_result := boss_director.apply_damage(amount, maxf(4.0, float(amount) * 0.35))
		if bool(boss_result.get("phase_changed", false)):
			room_message = "BOSS FAZI %d: %s" % [boss_director.phase, boss_director.arena_pattern.to_upper()]
			message_timer = 2.0
		if bool(boss_result.get("stagger_ready", false)) and boss_director.consume_stagger():
			boss_stagger_timer = 1.8
			enemy["telegraph_timer"] = 0.0
			boss_director.telegraph = ""
			boss_director.telegraph_left = 0.0
			room_message = "BOSS SARSILDI! SALDIRI FIRSATI"
			message_timer = 1.8
	combat_feedback.add_hit_feedback(float(amount) / 55.0)
	var offset: Vector2 = enemy["pos"] - player_position
	enemy["hp"] = int(enemy["hp"]) - amount
	enemy["hit_timer"] = 0.24
	enemy["knockback"] = offset.normalized() * force
	_spawn_hit_effect(enemy["pos"], str(amount), Color("#ffe09a"))
	_play_sfx("hit")
	run_ledger.record_hit(amount)
	if int(enemy["hp"]) <= 0:
		run_ledger.record_kill()
		_grant_enemy_rewards(enemy)
		var kill_build := RankSystem.build_modifiers(rank_state)
		var kill_heal := int(round(float(progression.max_hp) * float(kill_build.get("heal_on_kill", 0.0))))
		if kill_heal > 0:
			player_hp = mini(progression.max_hp, player_hp + kill_heal)
			_spawn_hit_effect(player_position, "+%d" % kill_heal, Color("#83c99a"))
		enemies.remove_at(index)
		if room_event.on_enemy_defeated():
			_spawn_event_wave(2, "PUSU! IKINCI DALGA GELIYOR")
	else:
		enemies[index] = enemy

func _try_attack() -> void:
	if attack_cooldown > 0.0:
		combat_feedback.buffer_action("attack")
		return
	if game_over or victory or reward_choice_active or rank_choice_active:
		return
	var data: Dictionary = character_data[selected_character]
	var build := RankSystem.build_modifiers(rank_state)
	var combat_profile := MoodEngine.combat_profile(selected_character, current_mood, int(rank_state.get("rank_index", 0)))
	attack_cooldown = ATTACK_COOLDOWN * (0.72 if selected_character == 1 else 1.0) / maxf(0.5, float(combat_profile.get("animation_speed", 1.0)) * float(build.get("attack_speed_mult", 1.0)))
	attack_sequence += 1
	attack_flash = 0.22
	attack_animation_timer = 0.22
	_play_sfx("swing")
	for i in range(enemies.size() - 1, -1, -1):
		var enemy: Dictionary = enemies[i]
		var offset: Vector2 = enemy["pos"] - player_position
		var distance := offset.length()
		var in_front := distance > 0.01 and player_direction.dot(offset / distance) >= 0.35
		var reach := 82.0
		var damage: int = int(round(float(progression.attack_damage) * (1.0 + float(rank_state.get("rank_index", 0)) * 0.025) * float(build.get("damage_mult", 1.0))))
		if current_mood == "OFKELI":
			damage = int(round(float(damage) * 1.25))
		match selected_character:
			1:
				reach = 280.0
				damage = int(damage * 0.82)
			2:
				reach = 96.0
				damage = int(damage * 1.05)
			3:
				reach = 104.0
				damage = int(damage * 1.35)
			4:
				reach = 235.0
				damage = int(damage * 0.90)
		if distance <= reach and in_front:
			var final_damage := damage + next_attack_bonus
			next_attack_bonus = 0
			var crit_chance := clampf(0.10 + float(rank_state.get("rank_index", 0)) * 0.005 + float(build.get("crit_bonus", 0.0)), 0.0, 0.75)
			if selected_character == 1 and not moving and "still_focus" in rank_state.get("mutations", []):
				crit_chance = minf(0.75, crit_chance + 0.08)
			if randf() < crit_chance:
				final_damage = int(round(float(final_damage) * (1.55 + float(build.get("crit_damage_bonus", 0.0))))) + _fire_relic_event("on_crit")
				_spawn_hit_effect(enemy["pos"], "KRITIK", Color("#ffe36e"))
			_damage_enemy(i, final_damage, 180.0 if selected_character == 3 else 110.0)
	if selected_character == 2:
		_play_sfx("magic")
	if enemies.is_empty():
		room_message = "ODA TEMIZLENDI"
		message_timer = 2.5

func _use_special() -> void:
	if special_cooldown > 0.0 or game_over or victory or reward_choice_active or rank_choice_active:
		return
	special_cooldown = 8.0 / maxf(0.75, float(RankSystem.build_modifiers(rank_state).get("attack_speed_mult", 1.0)))
	var build := RankSystem.build_modifiers(rank_state)
	var special_multiplier := special_power_bonus * float(build.get("special_mult", 1.0))
	var visual_targets: Array[Vector2] = []
	for enemy in enemies:
		visual_targets.append(enemy["pos"])
	special_effects.append(SpecialVisuals.make_effect(selected_character, player_position, player_direction, visual_targets))
	_play_sfx("magic")
	match selected_character:
		0:
			var target_index := -1
			var target_distance := 260.0
			for i in range(enemies.size()):
				var distance: float = player_position.distance_to(enemies[i]["pos"])
				if distance < target_distance:
					target_distance = distance
					target_index = i
			if target_index >= 0:
				player_position = enemies[target_index]["pos"] - player_direction * 28.0
				_damage_enemy(target_index, int(progression.attack_damage * 2.1 * special_multiplier), 260.0)
			room_message = "KIZIL GOLGE: ARKA KESIK"
		1:
			var volley_hits := 0
			for i in range(enemies.size() - 1, -1, -1):
				var offset: Vector2 = enemies[i]["pos"] - player_position
				if volley_hits < 3 and offset.length() < 285.0 and player_direction.dot(offset.normalized()) > 0.25:
					_damage_enemy(i, int(progression.attack_damage * 1.45 * special_multiplier), 180.0)
					volley_hits += 1
			room_message = "PRIZMA: UC ATIŞLIK YAYLIM"
		2:
			defense += 3
			player_hp = mini(progression.max_hp, player_hp + 12)
			for i in range(enemies.size() - 1, -1, -1):
				if enemies[i]["pos"].distance_to(player_position) < 112.0:
					_damage_enemy(i, int(progression.attack_damage * 1.25 * special_multiplier), 220.0)
			room_message = "KINETIK SIPER: KARSI SARSINTI"
		3:
			for i in range(enemies.size() - 1, -1, -1):
				if enemies[i]["pos"].distance_to(player_position) < 175.0:
					_damage_enemy(i, int(progression.attack_damage * 2.4 * special_multiplier), 420.0)
			room_message = "TITAN DARBE: YER SARSINTISI"
		4:
			var chain_hits := 0
			for i in range(enemies.size() - 1, -1, -1):
				if chain_hits < 4 and enemies[i]["pos"].distance_to(player_position) < 245.0:
					_damage_enemy(i, int(progression.attack_damage * 1.75 * special_multiplier), 190.0)
					chain_hits += 1
			room_message = "HIPER REZONANS: ZINCIR REAKSIYONU"
	message_timer = 2.0
	_spawn_hit_effect(player_position, "OZEL YETENEK", Color("#8ce7f2"))

func _spawn_hit_effect(pos: Vector2, label_text: String, tint: Color) -> void:
	_emit_pooled_hit_effect({"pos": pos, "velocity": Vector2(0, -34), "life": 0.62, "max_life": 0.62, "text": label_text, "color": tint})
	for i in range(7):
		var angle := randf_range(0.0, TAU)
		var speed := randf_range(45.0, 145.0)
		_emit_pooled_hit_effect({"pos": pos, "velocity": Vector2.RIGHT.rotated(angle) * speed, "life": randf_range(0.18, 0.34), "max_life": 0.34, "text": "", "color": tint})

func _emit_pooled_hit_effect(values: Dictionary) -> void:
	var effect: Dictionary = effect_pool.acquire_data(values)
	if not effect.is_empty():
		hit_effects.append(effect)

func _grant_enemy_rewards(enemy: Dictionary) -> void:
	total_kills += 1
	if player_hp > int(progression.max_hp * 0.30):
		_set_mood("MUTLU", 4.0)
	var difficulty := DifficultySystem.profile(selected_difficulty)
	var reward_multiplier := float(difficulty.get("rewards", 1.0))
	var xp_reward := DifficultySystem.scale_value(int(enemy.get("xp", 0)), reward_multiplier, 1)
	var gold_reward := DifficultySystem.scale_value(int(enemy.get("gold", 0)), reward_multiplier, 1)
	if current_mood == "MUTLU":
		gold_reward = int(round(float(gold_reward) * 1.25))
	var levels_gained: int = progression.grant_rewards(xp_reward, gold_reward)
	var rank_result := RankSystem.grant_xp(rank_state, maxi(1, int(xp_reward * 0.35)))
	if int(rank_result.get("rank_ups", 0)) > 0:
		_open_rank_choice()
	room_message = "+%d XP   +%d ALTIN" % [xp_reward, gold_reward]
	message_timer = 1.5
	if levels_gained > 0:
		player_hp = mini(progression.max_hp, player_hp + 25 * levels_gained)
		room_message = "SEVIYE ATLADIN! SEVIYE %d" % progression.level
		message_timer = 3.0

func _set_mood(next_mood: String, duration: float) -> void:
	current_mood = next_mood
	mood_timer = duration
	var messages := {
		"OFKELI": "OFKE: SALDIRI +25%",
		"MUTLU": "MUTLULUK: HIZ +15%, ALTIN +25%",
		"HUZUNLU": "HUZUN: ALINAN HASAR -25%",
		"KARARLI": "KARARLI: YETENEK DAHA HIZLI DOLAR"
	}
	room_message = String(messages.get(current_mood, ""))
	message_timer = 2.0
	queue_redraw()

func _try_dodge() -> void:
	if dodge_timer <= 0.0 and invulnerable_timer <= 0.0 and not game_over and not victory:
		var profile := RankSystem.character_profile(selected_character)
		var dodge_data: Dictionary = profile.get("dodge", {})
		var mood_profile := MoodEngine.combat_profile(selected_character, current_mood, int(rank_state.get("rank_index", 0)))
		dodge_timer = float(dodge_data.get("duration", DODGE_TIME))
		invulnerable_timer = float(mood_profile.get("dodge_iframes", 0.22))
		var dash_distance := float(dodge_data.get("distance", 110.0)) * 0.28
		player_position += player_direction.normalized() * dash_distance
		combat_feedback.add_hit_feedback(0.25, 0.08)
		_fire_relic_event("on_dodge")
		_set_mood("KARARLI", 2.5)
		_play_sfx("dodge")

func _check_room_exit() -> void:
	if enemies.is_empty() and not room_reward_paid:
		room_event.active = false
		room_reward_paid = true
		if run_ledger != null:
			run_ledger.record_room()
		var difficulty := DifficultySystem.profile(selected_difficulty)
		var reward_multiplier := float(difficulty.get("rewards", 1.0))
		var bonus_gold := DifficultySystem.scale_value(24 + room_number * 8, reward_multiplier, 1)
		var bonus_xp := DifficultySystem.scale_value(35 + room_number * 14, reward_multiplier, 1)
		progression.gold += bonus_gold
		var gained: int = progression.grant_rewards(bonus_xp, 0)
		var rank_result := RankSystem.grant_xp(rank_state, 45 + room_number * 5)
		if int(rank_result.get("rank_ups", 0)) > 0:
			_open_rank_choice()
		_fire_relic_event("on_room_clear")
		if gained > 0:
			player_hp = mini(progression.max_hp, player_hp + 20 * gained)
		reward_choice_active = true
		room_message = "ODA TEMIZLENDI: +%d XP  +%d ALTIN" % [bonus_xp, bonus_gold]
		message_timer = 3.0
		if String(current_room_data.get("type", "")) == "treasure":
			_grant_treasure_cache()
	if enemies.is_empty() and not reward_choice_active and not path_choice_active and player_position.y < 66.0:
		_open_dungeon_path_choice()

func _grant_treasure_cache() -> void:
	var cache_gold := 70 + room_number * 6
	progression.gold += cache_gold
	var available := RelicEngine.available_relics(owned_relics)
	if not available.is_empty():
		var seed_value := int(run_ledger.seed_value) if run_ledger != null else room_number
		var selected_relic := available[posmod(seed_value + room_number, available.size())]
		owned_relics.append(selected_relic)
		room_message = "HAZINE ACILDI: +%d ALTIN  |  KALINTI: %s" % [cache_gold, selected_relic.to_upper()]
	else:
		room_message = "HAZINE ACILDI: +%d ALTIN" % (cache_gold + 80)
		progression.gold += 80
	message_timer = 3.2
	queue_redraw()

func _fire_relic_event(trigger: String) -> int:
	var bonus_damage := 0
	var events := RelicEngine.resolve(trigger, owned_relics, owned_curses)
	for event in events:
		var effect := String(event.get("effect", ""))
		var power := int(event.get("power", 0))
		match effect:
			"shockwave":
				for enemy_index in range(enemies.size() - 1, -1, -1):
					if player_position.distance_to(enemies[enemy_index]["pos"]) <= 112.0:
						_damage_enemy(enemy_index, power, 210.0)
			"bonus_damage", "shadow_damage":
				bonus_damage += power
			"attack_speed":
				attack_cooldown = maxf(0.0, attack_cooldown - float(power) / 100.0)
			"temporary_shield":
				defense += 1
			"heal":
				player_hp = mini(progression.max_hp, player_hp + power)
			"rank_xp":
				if String(event.get("kind", "")) == "curse" and String(event.get("cost", "")) == "max_hp":
					progression.max_hp = maxi(40, progression.max_hp - int(event.get("cost_value", 0)))
					player_hp = mini(player_hp, progression.max_hp)
				var rank_result := RankSystem.grant_xp(rank_state, power)
				if int(rank_result.get("rank_ups", 0)) > 0:
					_open_rank_choice()
			"gold_echo":
				progression.gold += power
	return bonus_damage

func _save_run_result(won: bool) -> void:
	if run_ledger == null or String(run_ledger.result) != "in_progress":
		return
	var final_rank := RankSystem.rank_name(rank_state) if not rank_state.is_empty() else "E"
	run_ledger.finish(won, final_rank)
	run_ledger.rooms_cleared = maxi(run_ledger.rooms_cleared, room_number - 1)
	run_ledger.enemies_killed = total_kills
	var loaded := SaveService.load_profile()
	var profile: Dictionary = loaded.get("profile", {})
	var mastery: Dictionary = profile.get("mastery", {})
	mastery["total_runs"] = int(mastery.get("total_runs", 0)) + 1
	mastery["total_victories"] = int(mastery.get("total_victories", 0)) + (1 if won else 0)
	mastery["total_kills"] = int(mastery.get("total_kills", 0)) + run_ledger.enemies_killed
	mastery["best_combo"] = maxi(int(mastery.get("best_combo", 0)), run_ledger.best_combo)
	mastery["highest_rank_index"] = maxi(int(mastery.get("highest_rank_index", 0)), int(rank_state.get("rank_index", 0)))
	profile["mastery"] = mastery
	var character_result := CharacterMastery.record_run(profile, selected_character, run_ledger.rooms_cleared, run_ledger.enemies_killed, won, run_ledger.best_combo, int(rank_state.get("rank_index", 0)))
	profile = character_result["profile"]
	last_run_mastery_bonus = int(character_result.get("task_reward", 0))
	profile["last_run"] = run_ledger.to_dictionary()
	var meta_result := MetaProgression.award_run(profile.get("meta", {}), run_ledger.rooms_cleared, run_ledger.enemies_killed, won)
	meta_profile = meta_result["data"]
	last_run_shards = int(meta_result["earned"])
	profile["meta"] = meta_profile
	if SaveService.save_profile(profile):
		room_message = "KALICI ODUL: +%d RUH PARCASI" % int(meta_result["earned"])
	else:
		push_error("Meta progression profile save failed")

func _open_dungeon_path_choice() -> void:
	if current_room_id == "boss":
		victory = true
		_save_run_result(true)
		room_message = "ZINDAN TAMAMLANDI"
		queue_redraw()
		return
	path_choice_options = DungeonGraph.available_next_rooms(dungeon_graph, current_room_id, visited_rooms, dungeon_keys)
	if path_choice_options.is_empty():
		push_error("No reachable next dungeon room from: " + current_room_id)
		game_over = true
		_save_run_result(false)
		return
	path_choice_active = true
	queue_redraw()

func _choose_dungeon_path(choice: int) -> void:
	if not path_choice_active or choice < 0 or choice >= path_choice_options.size():
		return
	var selected_room: Dictionary = path_choice_options[choice]
	current_room_id = String(selected_room.get("id", ""))
	visited_rooms[current_room_id] = true
	room_number = visited_rooms.size()
	if String(selected_room.get("key_drop", "")) == "ritual_key" and not ("ritual_key" in dungeon_keys):
		dungeon_keys.append("ritual_key")
		room_message = "RITUAL ANAHTARI BULUNDU"
	if String(selected_room.get("type", "")) == "treasure":
		light_economy.add_fuel(25.0)
		room_message = "HAZINE ODASI: MUHAFIZLARI YEN, SANDIGI AC"
	if String(selected_room.get("type", "")) == "cursed_ritual" and not ("black_bargain" in owned_curses):
		owned_curses.append("black_bargain")
		light_economy.base_radius *= 0.75
		room_message = "KARA PAZAR: LANET ALINDI, RANK XP ARTAR"
		message_timer = 2.0
	path_choice_active = false
	path_choice_options.clear()
	_spawn_room()
	queue_redraw()

func _choose_room_reward(choice: int) -> void:
	if not reward_choice_active:
		return
	match choice:
		0:
			player_hp = mini(progression.max_hp, player_hp + int(progression.max_hp * 0.42))
			room_message = "DINLENME: CAN YENILENDI"
		1:
			progression.attack_damage += 7
			room_message = "KESKINLIK: HASAR +7"
		2:
			defense += 2
			progression.max_hp += 12
			player_hp = mini(progression.max_hp, player_hp + 12)
			room_message = "KADIM ZIRH: SAVUNMA +2"
	reward_choice_active = false
	message_timer = 2.0
	_open_dungeon_path_choice()
	queue_redraw()

func _draw_ui_panel(rect: Rect2, fill: Color, border: Color, accent: Color) -> void:
	draw_rect(Rect2(rect.position + Vector2(0.0, 4.0), rect.size), Color(0.0, 0.0, 0.0, 0.48))
	draw_rect(rect, fill)
	draw_rect(rect, border, false, 2.0)
	draw_line(rect.position + Vector2(7.0, 3.0), Vector2(rect.end.x - 7.0, rect.position.y + 3.0), Color(accent.r, accent.g, accent.b, 0.72), 2.0)
	draw_line(rect.position + Vector2(7.0, rect.size.y - 3.0), Vector2(rect.end.x - 7.0, rect.end.y - 3.0), Color(accent.r, accent.g, accent.b, 0.30), 1.0)


func _draw_main_menu(size: Vector2) -> void:
	PixelArt.draw_dungeon_floor(self, size, "combat", menu_time)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.025, 0.018, 0.03, 0.62))
	# Ruined throne-hall backdrop, moon portal and two large character silhouettes.
	var portal_center := Vector2(size.x * 0.5, size.y * 0.70)
	draw_circle(portal_center, 150.0 + sin(menu_time * 1.7) * 3.0, Color(0.42, 0.12, 0.16, 0.10))
	draw_arc(portal_center, 142.0, PI, TAU, 56, Color("#87534b"), 5.0)
	draw_arc(portal_center, 126.0, PI, TAU, 56, Color("#c09a67"), 2.0)
	for pillar_x in [size.x * 0.08, size.x * 0.92]:
		draw_rect(Rect2(pillar_x - 16, 40, 32, size.y - 72), Color("#282329"))
		draw_rect(Rect2(pillar_x - 21, 42, 42, 9), Color("#77604d"))
		draw_rect(Rect2(pillar_x - 21, size.y - 40, 42, 9), Color("#77604d"))
	PixelArt.draw_character(self, Vector2(size.x * 0.29, size.y * 0.72), selected_character, false, "KARARLI", menu_time)
	PixelArt.draw_boss(self, Vector2(size.x * 0.72, size.y * 0.72), false, menu_time)
	PixelArt.draw_boss_crown(self, Vector2(size.x * 0.72, size.y * 0.72), menu_time)
	for i in range(9):
		var x := fposmod(float(i) * 137.0 + menu_time * 7.0, size.x)
		draw_line(Vector2(x, 0), Vector2(x - 90, size.y), Color(0.30, 0.22, 0.20, 0.12), 2.0)
	draw_rect(Rect2(0, size.y * 0.68, size.x, size.y * 0.32), Color("#1d191b"))
	var logo_size := Vector2(minf(size.x * 0.76, 720.0), minf(size.y * 0.31, 170.0))
	var logo_rect := Rect2(Vector2((size.x - logo_size.x) * 0.5, size.y * 0.12), logo_size)
	draw_texture_rect(DUNGEON_LOGO, logo_rect, false)
	draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.47), "UNUTULMUS MEZARIN LANETI", HORIZONTAL_ALIGNMENT_CENTER, size.x, 16, Color("#d2b98f"))
	_draw_ui_panel(Rect2(size.x * 0.30, size.y * 0.55, size.x * 0.40, 62), Color("#71343a"), Color("#d5a96c"), Color("#f0d5a2"))
	draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.55 + 39), "OYUNA BASLA", HORIZONTAL_ALIGNMENT_CENTER, size.x, 22, Color("#fff0d7"))
	draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.80), "SES: " + ("ACIK" if audio_enabled else "KAPALI") + " - SES ICIN DOKUN", HORIZONTAL_ALIGNMENT_CENTER, size.x, 15, Color("#c8b9a7"))
	draw_string(ThemeDB.fallback_font, Vector2(0, size.y - 18), "5 KAHRAMAN | 10 ZINDAN ODASI | BOSS SAVASLARI", HORIZONTAL_ALIGNMENT_CENTER, size.x, 13, Color("#887c73"))

func _draw_character_select(size: Vector2) -> void:
	PixelArt.draw_dungeon_floor(self, size, "combat", menu_time)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.025, 0.018, 0.03, 0.68))
	draw_string(ThemeDB.fallback_font, Vector2(0, 42), "KAHRAMANINI SEC", HORIZONTAL_ALIGNMENT_CENTER, size.x, 27, Color("#e1c99f"))
	var difficulty_name := String(DifficultySystem.profile(selected_difficulty).get("name", "NORMAL"))
	draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.17), "ZORLUK: %s  (DOKUN / YUKARI-ASAGI)" % difficulty_name, HORIZONTAL_ALIGNMENT_CENTER, size.x, 15, Color("#d6b778"))
	var data: Dictionary = character_data[selected_character]
	var center := Vector2(size.x * 0.5, size.y * 0.40)
	draw_circle(center, 76.0, Color(0.24, 0.19, 0.18, 0.8))
	PixelArt.draw_character(self, center, selected_character, false, "KARARLI", menu_time)
	draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.60), String(data["name"]), HORIZONTAL_ALIGNMENT_CENTER, size.x, 22, data["color"])
	draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.60 + 26), String(data["role"]), HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, Color("#d1c2ae"))
	draw_multiline_string(ThemeDB.fallback_font, Vector2(size.x * 0.15, size.y * 0.68), String(data["story"]), HORIZONTAL_ALIGNMENT_CENTER, size.x * 0.70, 18, 14, Color("#e0d6c8"))
	draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.755), "CAN %d   HASAR %d   HIZ %d" % [int(data["hp"]), int(data["damage"]), int(data["speed"])], HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, Color("#d6b778"))
	var saved := SaveService.load_profile()
	var saved_data: Dictionary = saved.get("profile", {})
	var character_progress := CharacterMastery.get_character(saved_data, selected_character)
	var mastery_progress := CharacterMastery.progress_to_next(int(character_progress["points"]))
	var task := CharacterMastery.task_info(saved_data, selected_character)
	var mastery_title := CharacterMastery.title_info(selected_character, int(mastery_progress["level"]))
	var mastery_label := "USTALIK %d - %s  |  %d / %d" % [int(mastery_progress["level"]), String(mastery_title["title"]), int(mastery_progress["current"]), int(mastery_progress["needed"])]
	draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.785), mastery_label, HORIZONTAL_ALIGNMENT_CENTER, size.x, 11, Color("#d8c49e"))
	var mastery_bar := Rect2(size.x * 0.25, size.y * 0.792, size.x * 0.50, 4.0)
	draw_rect(mastery_bar, Color("#302a28"))
	draw_rect(Rect2(mastery_bar.position, Vector2(mastery_bar.size.x * float(mastery_progress["ratio"]), mastery_bar.size.y)), Color("#b58a52"))
	var meta := MetaProgression.normalize(saved.get("profile", {}).get("meta", {}))
	var hp_cost := MetaProgression.upgrade_cost("health", int(meta["health_level"]))
	var damage_cost := MetaProgression.upgrade_cost("damage", int(meta["damage_level"]))
	draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.02, size.y * 0.815), "RUH: %d" % int(meta["soul_shards"]), HORIZONTAL_ALIGNMENT_CENTER, size.x * 0.42, 10, Color("#a8d2bd"))
	var task_text := "%s %d/%d %s" % [String(task["title"]), int(task["current"]), int(task["target"]), ("TAMAM" if bool(task["complete"]) else "")]
	draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.48, size.y * 0.815), task_text, HORIZONTAL_ALIGNMENT_CENTER, size.x * 0.50, 10, Color("#d5b778" if bool(task["complete"]) else "#b8afa1"))
	var upgrade_y := size.y * 0.825
	var upgrade_height := 22.0
	var health_rect := Rect2(size.x * 0.12, upgrade_y, size.x * 0.36, upgrade_height)
	var damage_rect := Rect2(size.x * 0.52, upgrade_y, size.x * 0.36, upgrade_height)
	_draw_ui_panel(health_rect, Color("#303c36"), Color("#7fa18b"), Color("#a8d2bd"))
	_draw_ui_panel(damage_rect, Color("#3b3030"), Color("#b28a48"), Color("#f0d9b0"))
	draw_string(ThemeDB.fallback_font, Vector2(health_rect.position.x, upgrade_y + 17), "CAN +%d | Lv.%d | %d RUH" % [MetaProgression.health_bonus(meta), int(meta["health_level"]), hp_cost], HORIZONTAL_ALIGNMENT_CENTER, health_rect.size.x, 11, Color("#e0e8d7"))
	draw_string(ThemeDB.fallback_font, Vector2(damage_rect.position.x, upgrade_y + 17), "HASAR +%d | Lv.%d | %d RUH" % [MetaProgression.damage_bonus(meta), int(meta["damage_level"]), damage_cost], HORIZONTAL_ALIGNMENT_CENTER, damage_rect.size.x, 11, Color("#f0d9b0"))
	draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.08, size.y * 0.47), "<", HORIZONTAL_ALIGNMENT_CENTER, 40, 38, Color("#e2c68d"))
	draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.88, size.y * 0.47), ">", HORIZONTAL_ALIGNMENT_CENTER, 40, 38, Color("#e2c68d"))
	_draw_ui_panel(Rect2(size.x * 0.30, size.y * 0.87, size.x * 0.40, 48), Color("#71343a"), Color("#d5a96c"), Color("#f0d5a2"))
	draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.87 + 31), "BU KAHRAMANLA BASLA", HORIZONTAL_ALIGNMENT_CENTER, size.x, 17, Color("#fff0d7"))

func _draw_attack_animation(draw_position: Vector2) -> void:
	var progress := 1.0 - attack_animation_timer / 0.22
	var direction := player_direction.normalized()
	var angle := direction.angle()
	var alpha := clampf(1.0 - progress * 0.35, 0.0, 1.0)
	match selected_character:
		0:
			var start := draw_position + direction * 12.0
			var blade_angle := angle + lerpf(-1.15, 1.15, progress)
			var blade_end := draw_position + Vector2.RIGHT.rotated(blade_angle) * 66.0
			draw_line(start, blade_end, Color(0.72, 0.20, 0.25, alpha), 9.0, false)
			draw_line(start, blade_end, Color(1.0, 0.88, 0.72, alpha), 2.0, false)
			draw_arc(draw_position + direction * 22.0, 45.0, angle - 1.0 + progress * 0.3, angle + 0.2 + progress * 0.7, 18, Color(0.95, 0.55, 0.48, alpha), 3.0)
		1:
			var projectile := draw_position + direction * (38.0 + progress * 105.0)
			var side := direction.rotated(PI * 0.5)
			draw_line(draw_position + direction * 20.0, projectile, Color(0.45, 0.78, 0.94, alpha * 0.55), 5.0, false)
			draw_line(projectile - side * 8.0, projectile + side * 8.0, Color(0.84, 0.95, 1.0, alpha), 3.0, false)
			draw_circle(projectile, 6.0 + (1.0 - progress) * 3.0, Color(0.62, 0.86, 1.0, alpha))
		2:
			var shield_center := draw_position + direction * (27.0 + progress * 10.0)
			draw_arc(shield_center, 30.0, angle - 1.0, angle + 1.0, 20, Color(0.36, 0.78, 0.82, alpha), 7.0)
			draw_arc(shield_center, 24.0, angle - 0.82, angle + 0.82, 20, Color(0.86, 0.96, 0.88, alpha), 2.0)
			draw_circle(shield_center, 5.0, Color(0.72, 0.91, 0.91, alpha))
		3:
			var axe_radius := 58.0 + progress * 12.0
			draw_arc(draw_position + direction * 16.0, axe_radius, angle - 1.25 + progress * 0.25, angle + 0.45 + progress * 0.5, 22, Color(0.83, 0.56, 0.30, alpha), 10.0)
			draw_arc(draw_position + direction * 16.0, axe_radius, angle - 1.18 + progress * 0.25, angle + 0.38 + progress * 0.5, 22, Color(1.0, 0.88, 0.62, alpha), 2.0)
		4:
			var rune_center := draw_position + direction * (46.0 + progress * 20.0)
			var rune_radius := 22.0 + progress * 15.0
			draw_arc(rune_center, rune_radius, 0.0, TAU, 28, Color(0.55, 0.82, 0.72, alpha), 3.0)
			draw_arc(rune_center, rune_radius * 0.62, angle, angle + TAU, 20, Color(0.76, 0.95, 0.86, alpha), 2.0)
			for ray in range(6):
				var ray_angle := angle + TAU * float(ray) / 6.0
				var ray_start := rune_center + Vector2.RIGHT.rotated(ray_angle) * 5.0
				var ray_end := rune_center + Vector2.RIGHT.rotated(ray_angle) * (rune_radius + 9.0)
				draw_line(ray_start, ray_end, Color(0.68, 0.94, 0.82, alpha), 2.0, false)

func _draw() -> void:
	var size := get_viewport_rect().size
	if game_state == "menu":
		_draw_main_menu(size)
		_hide_boot_fallback()
		return
	if game_state == "select":
		_draw_character_select(size)
		_hide_boot_fallback()
		return
	PixelArt.draw_dungeon_floor(self, size, String(current_room_data.get("type", "combat")), animation_time)
	if String(current_room_data.get("rule", "")) == "darkness":
		var light_radius := lerpf(light_economy.minimum_radius, light_economy.base_radius, light_economy.fuel / 100.0)
		for x in range(0, int(size.x), 28):
			for y in range(0, int(size.y), 28):
				var tile_distance := Vector2(x + 14.0, y + 14.0).distance_to(player_position)
				var darkness_alpha := clampf((tile_distance - light_radius * 0.62) / maxf(1.0, light_radius * 1.25), 0.0, 0.78)
				if darkness_alpha > 0.01:
					draw_rect(Rect2(x, y, 28, 28), Color(0.015, 0.012, 0.02, darkness_alpha))
	draw_rect(Rect2(size.x * 0.5 - 38, 42, 76, 10), Color("#b28a48") if enemies.is_empty() else Color("#383438"))

	if boss_director.telegraph_left > 0.0:
		var boss_position := Vector2.ZERO
		for boss_enemy in enemies:
			if bool(boss_enemy.get("boss", false)):
				boss_position = boss_enemy["pos"]
				break
		var warning_color := Color("#d96b75") if boss_director.phase == 3 else Color("#e0b45f")
		if boss_director.phase == 2:
			draw_rect(Rect2(24, boss_position.y - 58.0, size.x - 48.0, 116.0), Color(warning_color.r, warning_color.g, warning_color.b, 0.16), true)
			draw_rect(Rect2(boss_position.x - 58.0, 46, 116.0, size.y - 70.0), Color(warning_color.r, warning_color.g, warning_color.b, 0.16), true)
			draw_rect(Rect2(24, boss_position.y - 58.0, size.x - 48.0, 116.0), warning_color, false, 2.0)
			draw_rect(Rect2(boss_position.x - 58.0, 46, 116.0, size.y - 70.0), warning_color, false, 2.0)
		else:
			draw_arc(boss_position, 150.0 if boss_director.phase == 1 else 205.0, 0.0, TAU, 40, warning_color, 4.0)
		draw_circle(boss_position, 8.0 + boss_director.telegraph_left * 8.0, warning_color)
	for enemy in enemies:
		var p: Vector2 = enemy["pos"]
		var hit := float(enemy["hit_timer"]) > 0.0
		if enemy["boss"]:
			PixelArt.draw_boss(self, p, hit, animation_time)
			PixelArt.draw_boss_crown(self, p, animation_time)
		else:
			var role := String(enemy.get("role", "bruiser"))
			PixelArt.draw_enemy(self, p, role, hit, animation_time)
			var role_color := Color("#d69b63")
			match role:
				"flanker":
					role_color = Color("#d77b83")
				"ranged":
					role_color = Color("#b68bd9")
				"support":
					role_color = Color("#82c99a")
				"tank":
					role_color = Color("#d6bd78")
			draw_arc(p, 18.0, 0.0, TAU, 16, role_color, 2.0)
			if float(enemy.get("telegraph_timer", 0.0)) > 0.0:
				if role == "tank":
					draw_arc(p, 94.0, 0.0, TAU, 28, role_color, 3.0)
				elif role == "ranged":
					draw_line(p, player_position, Color(role_color.r, role_color.g, role_color.b, 0.8), 3.0)
		var bar_width := 46.0 if enemy["boss"] else 34.0
		var health_bar_y := p.y - 54.0
		draw_rect(Rect2(p.x - bar_width * 0.5, health_bar_y, bar_width, 4), Color("#352629"))
		draw_rect(Rect2(p.x - bar_width * 0.5, health_bar_y, bar_width * float(enemy["hp"]) / float(enemy["max_hp"]), 4), Color("#b94a4a"))

	var bob := sin(animation_time * (13.0 if moving else 3.0)) * (2.0 if moving else 0.8)
	var draw_position := player_position + Vector2(0, bob) + combat_feedback.shake_offset(animation_time)
	PixelArt.draw_character(self, draw_position, selected_character, invulnerable_timer > 0.0, current_mood, animation_time)
	if attack_animation_timer > 0.0:
		_draw_attack_animation(draw_position)
	_draw_special_effects()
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
	var mood_color := Color("#e88a72") if current_mood == "OFKELI" else (Color("#e9d078") if current_mood == "MUTLU" else (Color("#83b5d0") if current_mood == "HUZUNLU" else Color("#c5c0b4")))
	draw_string(ThemeDB.fallback_font, Vector2(20, 64), "RUH HALI: %s" % current_mood, HORIZONTAL_ALIGNMENT_LEFT, 240, 14, mood_color)
	draw_string(ThemeDB.fallback_font, Vector2(20, 82), "ISIK %.0f%%  KALINTI %d  LANET %d" % [light_economy.fuel, owned_relics.size(), owned_curses.size()], HORIZONTAL_ALIGNMENT_LEFT, 300, 12, Color("#d7c38f"))
	if room_event.is_timed() and room_event.active:
		var seal_color := Color("#e66d68") if room_event.remaining <= 6.0 else Color("#e2c68d")
		draw_string(ThemeDB.fallback_font, Vector2(size.x * 0.5, 78), "MUHUR: %.1f sn" % room_event.remaining, HORIZONTAL_ALIGNMENT_CENTER, 180, 15, seal_color)
	_draw_ui_panel(Rect2(size.x - 242, 10, 70, 42), Color("#3b4057"), Color("#8b9ac2"), Color("#dce4ff"))
	_draw_ui_panel(Rect2(size.x - 164, 10, 70, 42), Color("#59402a"), Color("#b28a48"), Color("#f3dfbc"))
	_draw_ui_panel(Rect2(size.x - 86, 10, 70, 42), Color("#394b43"), Color("#7fa18b"), Color("#e0e8d7"))
	draw_string(ThemeDB.fallback_font, Vector2(size.x - 240, 36), "ODAK 80XP", HORIZONTAL_ALIGNMENT_CENTER, 68, 11, Color("#dce4ff"))
	draw_string(ThemeDB.fallback_font, Vector2(size.x - 162, 36), "HASAR 35", HORIZONTAL_ALIGNMENT_CENTER, 68, 12, Color("#f3dfbc"))
	draw_string(ThemeDB.fallback_font, Vector2(size.x - 84, 36), "SAVUNMA 30", HORIZONTAL_ALIGNMENT_CENTER, 68, 10, Color("#e0e8d7"))
	_draw_ui_panel(Rect2(size.x - 70, 60, 54, 38), Color("#39333b"), Color("#9b806d"), Color("#e5d0b2"))
	draw_string(ThemeDB.fallback_font, Vector2(size.x - 70, 85), "II", HORIZONTAL_ALIGNMENT_CENTER, 54, 18, Color("#f0d9b0"))
	if message_timer > 0.0 or enemies.is_empty():
		draw_string(ThemeDB.fallback_font, Vector2(250, 30), room_message, HORIZONTAL_ALIGNMENT_CENTER, 460, 16, Color("#e2c68d"))

	var button_y := size.y - 76.0
	draw_circle(Vector2(size.x - 86, button_y), 43.0, Color(0.55, 0.16, 0.18, 0.78))
	draw_string(ThemeDB.fallback_font, Vector2(size.x - 111, button_y + 6), "SALDIR", HORIZONTAL_ALIGNMENT_CENTER, 50, 14, Color.WHITE)
	draw_circle(Vector2(size.x - 86, button_y - 102), 34.0, Color(0.3, 0.32, 0.38, 0.78))
	draw_string(ThemeDB.fallback_font, Vector2(size.x - 111, button_y - 97), "KAC", HORIZONTAL_ALIGNMENT_CENTER, 50, 14, Color.WHITE)
	draw_circle(Vector2(size.x - 86, button_y - 190), 31.0, Color(0.22, 0.43, 0.58, 0.88))
	draw_string(ThemeDB.fallback_font, Vector2(size.x - 120, button_y - 185), "YETENEK", HORIZONTAL_ALIGNMENT_CENTER, 68, 12, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(size.x - 180, button_y - 232), "OZEL %.1f sn" % special_cooldown, HORIZONTAL_ALIGNMENT_CENTER, 150, 12, Color("#b5dce9"))
	if joystick_touch_id != -1:
		draw_circle(joystick_origin, JOYSTICK_RADIUS, Color(0.7, 0.7, 0.7, 0.18))
		draw_circle(joystick_origin + joystick_vector * JOYSTICK_RADIUS, 19.0, Color(0.85, 0.85, 0.85, 0.65))

	if reward_choice_active:
		draw_rect(Rect2(0, size.y * 0.56, size.x, size.y * 0.44), Color(0.035, 0.03, 0.035, 0.97))
		draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.62), "ODADAN SONRA BIR GELISIM SEC", HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, Color("#e2c68d"))
		var labels := ["CAN +42%", "HASAR +7", "SAVUNMA +2 / CAN +12"]
		var descriptions := ["Yaralarini sar", "Hasar gucunu artir", "Daha dayanikli ol"]
		for c in range(labels.size()):
			var rect := ChoiceLayout.card_rect(size, labels.size(), c)
			_draw_ui_panel(rect, Color("#3a3030"), Color("#b28a48"), Color("#f0d9b0"))
			draw_string(ThemeDB.fallback_font, Vector2(rect.position.x, rect.position.y + rect.size.y * 0.42), labels[c], HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 14, Color("#f0d9b0"))
			draw_string(ThemeDB.fallback_font, Vector2(rect.position.x + 4, rect.position.y + rect.size.y * 0.70), descriptions[c], HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 8, 12, Color("#d4c8b8"))
	if path_choice_active:
		draw_rect(Rect2(0, size.y * 0.50, size.x, size.y * 0.50), Color(0.025, 0.02, 0.03, 0.98))
		draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.57), "ZINDAN YOLUNU SEC", HORIZONTAL_ALIGNMENT_CENTER, size.x, 21, Color("#e2c68d"))
		for path_index in range(path_choice_options.size()):
			var path_option: Dictionary = path_choice_options[path_index]
			var path_card := ChoiceLayout.card_rect(size, path_choice_options.size(), path_index)
			_draw_ui_panel(path_card, Color("#342c32"), Color("#b28a48"), Color("#f0d9b0"))
			draw_string(ThemeDB.fallback_font, Vector2(path_card.position.x, path_card.position.y + path_card.size.y * 0.40), String(path_option.get("type", "ROOM")).to_upper(), HORIZONTAL_ALIGNMENT_CENTER, path_card.size.x, 14, Color("#f0d9b0"))
			draw_string(ThemeDB.fallback_font, Vector2(path_card.position.x, path_card.position.y + path_card.size.y * 0.70), "TEHLIKE %d" % int(path_option.get("danger", 0)), HORIZONTAL_ALIGNMENT_CENTER, path_card.size.x, 12, Color("#d4c8b8"))
	if rank_choice_active:
		draw_rect(Rect2(0, size.y * 0.50, size.x, size.y * 0.50), Color(0.025, 0.02, 0.03, 0.98))
		var heading := "RANK DALI SEC" if rank_choice_mode == "branch" else "SINIF MUTASYONU SEC"
		draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.57), heading, HORIZONTAL_ALIGNMENT_CENTER, size.x, 21, Color("#e2c68d"))
		for option_index in range(rank_choice_options.size()):
			var option: Dictionary = rank_choice_options[option_index]
			var card := ChoiceLayout.card_rect(size, rank_choice_options.size(), option_index)
			_draw_ui_panel(card, Color("#342c32"), Color("#b28a48"), Color("#f0d9b0"))
			draw_string(ThemeDB.fallback_font, Vector2(card.position.x + 4, card.position.y + card.size.y * 0.34), String(option.get("name", option.get("id", "EVRIM"))), HORIZONTAL_ALIGNMENT_CENTER, card.size.x - 8, 14, Color("#f0d9b0"))
			draw_multiline_string(ThemeDB.fallback_font, Vector2(card.position.x + 5, card.position.y + card.size.y * 0.52), String(option.get("tradeoff", option.get("effect", ""))), HORIZONTAL_ALIGNMENT_CENTER, card.size.x - 10, 14, 11, Color("#d4c8b8"))
	if dialogue_active:
		draw_rect(Rect2(0, size.y - 156, size.x, 156), Color(0.035, 0.03, 0.035, 0.96))
		draw_rect(Rect2(18, size.y - 146, size.x - 36, 2), Color("#a63d42"))
		var line: Dictionary = DIALOGUE[dialogue_index]
		draw_string(ThemeDB.fallback_font, Vector2(34, size.y - 112), String(line["speaker"]), HORIZONTAL_ALIGNMENT_LEFT, size.x - 68, 18, Color("#e2b65d"))
		draw_multiline_string(ThemeDB.fallback_font, Vector2(34, size.y - 80), String(line["text"]), HORIZONTAL_ALIGNMENT_LEFT, size.x - 68, 19, 17, Color("#eee4dc"))
		draw_string(ThemeDB.fallback_font, Vector2(size.x - 190, size.y - 18), "DEVAM ET  > ", HORIZONTAL_ALIGNMENT_RIGHT, 150, 14, Color("#d7b778"))
	if game_paused:
		_draw_pause_menu(size)
	if game_over or victory:
		draw_rect(Rect2(0, 0, size.x, size.y), Color(0, 0, 0, 0.72))
		var end_text := "YENILDIN - YENIDEN BASLAT" if game_over else "ZINDAN TAMAMLANDI!"
		draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.5), end_text, HORIZONTAL_ALIGNMENT_CENTER, size.x, 30, Color("#f0d9b0"))
		draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.5 + 34), "YENIDEN BASLAMAK ICIN DOKUN", HORIZONTAL_ALIGNMENT_CENTER, size.x, 16, Color("#d4c8b8"))
		if run_ledger != null:
			draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.5 + 62), "%d OD A  |  %d DUSMAN  |  %s" % [run_ledger.rooms_cleared, run_ledger.enemies_killed, run_ledger.highest_rank], HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, Color("#d7bd91"))
			draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.5 + 88), "KALICI ODUL: +%d RUH PARCASI" % last_run_shards, HORIZONTAL_ALIGNMENT_CENTER, size.x, 16, Color("#a8d2bd"))
			if last_run_mastery_bonus > 0:
				draw_string(ThemeDB.fallback_font, Vector2(0, size.y * 0.5 + 114), "KARAKTER GOREVI TAMAMLANDI: +%d USTALIK" % last_run_mastery_bonus, HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, Color("#d5b778"))


func _draw_special_effects() -> void:
	for effect in special_effects:
		var origin: Vector2 = effect["origin"]
		var direction: Vector2 = effect["direction"]
		var tint: Color = effect["color"]
		var progress := SpecialVisuals.progress(effect)
		var alpha := 1.0 - progress
		var radius := float(effect["base_radius"])
		match String(effect["kind"]):
			"slash":
				var center := origin + direction * (20.0 + progress * 30.0)
				var side := Vector2(-direction.y, direction.x) * (radius * 0.52)
				draw_line(center - side, center + side, Color(tint.r, tint.g, tint.b, alpha), 8.0 * alpha + 1.0)
				draw_line(center - side * 0.72 + direction * 8.0, center + side * 0.72 + direction * 8.0, Color("#ffe0b2", alpha * 0.8), 2.0)
			"volley":
				var reach := radius * (0.45 + progress * 0.8)
				for angle in [-0.22, 0.0, 0.22]:
					var ray := direction.rotated(float(angle))
					draw_line(origin + ray * 20.0, origin + ray * reach, Color(tint.r, tint.g, tint.b, alpha), 4.0 * alpha + 1.0)
			"shield":
				draw_arc(origin, 28.0 + progress * radius, -PI * 0.82, PI * 0.82, 36, Color(tint.r, tint.g, tint.b, alpha), 5.0 * alpha + 1.0)
				draw_arc(origin, 20.0 + progress * radius * 0.72, -PI * 0.68, PI * 0.68, 32, Color("#d9fff0", alpha * 0.75), 2.0)
			"shockwave":
				var wave_radius := 16.0 + progress * radius
				draw_arc(origin, wave_radius, 0.0, TAU, 48, Color(tint.r, tint.g, tint.b, alpha), 6.0 * alpha + 1.0)
				draw_arc(origin, wave_radius * 0.78, 0.0, TAU, 40, Color("#ffe0b2", alpha * 0.7), 2.0)
			"chain":
				var targets: Array = effect.get("targets", [])
				var previous := origin
				var visible_count := mini(targets.size(), 4)
				for index in range(visible_count):
					var target: Vector2 = targets[index]
					draw_line(previous, target, Color(tint.r, tint.g, tint.b, alpha), 4.0 * alpha + 1.0)
					draw_circle(target, 5.0 + alpha * 3.0, Color("#e6d9ff", alpha))
					previous = target

func _draw_pause_menu(size: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.015, 0.012, 0.02, 0.86))
	var panel := Rect2(size.x * 0.24, size.y * 0.17, size.x * 0.52, size.y * 0.73)
	_draw_ui_panel(panel, Color("#211d23"), Color("#a98458"), Color("#d8bd91"))
	draw_string(ThemeDB.fallback_font, Vector2(0, panel.position.y + 42), "DURAKLATILDI", HORIZONTAL_ALIGNMENT_CENTER, size.x, 25, Color("#e4c99e"))
	var resume_rect := Rect2(size.x * 0.32, size.y * 0.39, size.x * 0.36, 48)
	var menu_rect := Rect2(size.x * 0.32, size.y * 0.54, size.x * 0.36, 42)
	var volume_rect := Rect2(size.x * 0.32, size.y * 0.68, size.x * 0.36, 42)
	var audio_rect := Rect2(size.x * 0.32, size.y * 0.80, size.x * 0.36, 34)
	_draw_ui_panel(resume_rect, Color("#59402a"), Color("#b28a48"), Color("#f3dfbc"))
	_draw_ui_panel(menu_rect, Color("#353039"), Color("#8b7770"), Color("#cbb9a7"))
	_draw_ui_panel(volume_rect, Color("#303a3c"), Color("#7fa18b"), Color("#c5d8cb"))
	_draw_ui_panel(audio_rect, Color("#353039"), Color("#8b7770"), Color("#cbb9a7"))
	draw_string(ThemeDB.fallback_font, Vector2(0, resume_rect.position.y + 30), "DEVAM ET", HORIZONTAL_ALIGNMENT_CENTER, size.x, 18, Color("#fff0d7"))
	draw_string(ThemeDB.fallback_font, Vector2(0, menu_rect.position.y + 27), "ANA MENU", HORIZONTAL_ALIGNMENT_CENTER, size.x, 15, Color("#eee4dc"))
	draw_string(ThemeDB.fallback_font, Vector2(0, volume_rect.position.y + 27), "SES -   %.0f%%   +" % (audio_volume * 100.0), HORIZONTAL_ALIGNMENT_CENTER, size.x, 15, Color("#e0e8d7"))
	draw_string(ThemeDB.fallback_font, Vector2(0, audio_rect.position.y + 23), "SES: %s" % ("ACIK" if audio_enabled else "KAPALI"), HORIZONTAL_ALIGNMENT_CENTER, size.x, 13, Color("#d4c8b8"))

func _hide_boot_fallback() -> void:
	var fallback := get_node_or_null("BootFallback")
	if fallback != null and fallback.visible:
		call_deferred("_apply_hide_boot_fallback")


func _apply_hide_boot_fallback() -> void:
	var fallback := get_node_or_null("BootFallback")
	if fallback != null:
		fallback.hide()


func _open_rank_choice() -> void:
	var profile := RankSystem.character_profile(selected_character)
	if String(rank_state.get("branch_id", "")).is_empty():
		rank_choice_mode = "branch"
		rank_choice_options = profile.get("branches", []).duplicate(true)
	else:
		rank_choice_mode = "mutation"
		rank_choice_options = RankSystem.get_rank_choices(rank_state, current_mood, randi())
	rank_choice_active = not rank_choice_options.is_empty()
	queue_redraw()

func _choose_rank_choice(choice: int) -> void:
	if not rank_choice_active or choice < 0 or choice >= rank_choice_options.size():
		return
	var selected: Dictionary = rank_choice_options[choice]
	if rank_choice_mode == "branch":
		RankSystem.choose_branch(rank_state, String(selected.get("id", "")))
	else:
		RankSystem.choose_mutation(rank_state, String(selected.get("id", "")), rank_choice_options)
	rank_choice_active = false
	rank_choice_options.clear()
	room_message = "RANK EVRIMI: " + String(selected.get("name", selected.get("id", "")))
	message_timer = 2.5
	queue_redraw()
