extends RefCounted
class_name PixelArt

const STONE_FLOOR: Texture2D = preload("res://assets/stone_floor.svg")
const HERO_SHEET: Texture2D = preload("res://assets/hero_sheet.svg")
const ENEMY_SHEET: Texture2D = preload("res://assets/enemy_sheet.svg")
const RoomVisuals = preload("res://scripts/game/room_visuals.gd")

const PLAYER := [
	"....KKKK....",
	"...KSSSSK...",
	"...KSSSSK...",
	"....KKKK....",
	"..MMMMMMMM..",
	".MMRMMMMRMM.",
	"..MMMMMMMM..",
	"...BBWWBB...",
	"...BBWWBB...",
	"...BB..BB...",
	"..BBB..BBB..",
	"..BB....BB.."
]
const SKELETON := [
	"...WWWW...",
	"..WGGGGW..",
	"..WGYGYW..",
	"..WGGGGW..",
	"...WGGW...",
	"..RRRRRR..",
	".RR.RR.RR.",
	"...RRRR...",
	"...R..R...",
	"..RR..RR.."
]
const BOSS := [
	".....DDDDDD.....",
	"...DDDDDDDDDD...",
	"..DDDDDDDDDDDD..",
	"..DDYYDDDDYYDD..",
	"..DDYYDDDDYYDD..",
	"...DDDDDDDDDD...",
	"....DDRRRRDD....",
	"..DDDDRRRRDDDD..",
	".DDDDDDDDDDDDDD.",
	".DD.DDDDDDDD.DD.",
	"...DDDD..DDDD...",
	"..DDD......DDD..",
	"..DD........DD.."
]

static func draw_player(target: CanvasItem, center: Vector2, flash: bool = false) -> void:
	var palette := {
		"K": Color("#252a32"), "S": Color("#d6c7a8"), "M": Color("#8d969f"),
		"R": Color("#a73b40"), "B": Color("#343d4b"), "W": Color("#d9d4c8")
	}
	if flash:
		palette["S"] = Color("#fff0cf")
		palette["M"] = Color("#fff0cf")
	_draw_sprite(target, center, PLAYER, palette, 4.0)

static func draw_skeleton(target: CanvasItem, center: Vector2, flash: bool = false) -> void:
	_draw_atlas_creature(target, center, 0, flash)


static func draw_boss(target: CanvasItem, center: Vector2, flash: bool = false, clock: float = 0.0) -> void:
	var pulse := 1.0 + sin(clock * 3.2) * 0.035
	target.draw_circle(center + Vector2(0, 37), 31.0 * pulse, Color(0.28, 0.035, 0.055, 0.18))
	_draw_atlas_creature(target, center + Vector2(0, sin(clock * 2.4) * 1.5), 5, flash)


static func _draw_atlas_creature(target: CanvasItem, center: Vector2, frame: int, flash: bool = false) -> void:
	var sprite_size := Vector2(142, 122) if frame == 5 else Vector2(112, 96)
	var destination := Rect2(center - sprite_size * 0.5, sprite_size)
	var source := Rect2(Vector2(frame * 112, 0), Vector2(112, 96))
	target.draw_circle(center + Vector2(0, 37), 22.0, Color(0.008, 0.006, 0.012, 0.55))
	var tint := Color("#fff0cf") if flash else Color.WHITE
	target.draw_texture_rect_region(ENEMY_SHEET, destination, source, tint, false)

static func _draw_sprite(target: CanvasItem, center: Vector2, rows: Array, palette: Dictionary, pixel: float) -> void:
	var width: int = 0
	for row in rows:
		width = maxi(width, String(row).length())
	var height: int = rows.size()
	var origin := center - Vector2(width * pixel, height * pixel) * 0.5
	target.draw_rect(Rect2(origin + Vector2(2, height * pixel - 1), Vector2(width * pixel - 4, 4)), Color(0, 0, 0, 0.35))
	for y in range(height):
		var row := String(rows[y])
		for x in range(row.length()):
			var symbol := row.substr(x, 1)
			if symbol == ".":
				continue
			if palette.has(symbol):
				target.draw_rect(Rect2(origin + Vector2(x * pixel, y * pixel), Vector2(pixel, pixel)), palette[symbol])


static func draw_character(target: CanvasItem, center: Vector2, index: int, flash: bool = false, mood: String = "KARARLI", clock: float = 0.0) -> void:
	var hero_index := clampi(index, 0, 4)
	var bob := sin(clock * 5.0 + float(hero_index)) * 1.4
	var animated_center := center + Vector2(0, bob)
	var destination := Rect2(animated_center - Vector2(56, 48), Vector2(112, 96))
	var source := Rect2(Vector2(hero_index * 112, 0), Vector2(112, 96))
	target.draw_circle(center + Vector2(0, 38), 22.0 + sin(clock * 3.0) * 1.5, Color(0.015, 0.012, 0.018, 0.52))
	target.draw_arc(center + Vector2(0, 24), 26.0 + sin(clock * 3.5) * 1.2, 0.0, TAU, 32, Color("#c09a67", 0.22), 1.5)
	var aura := Color("#9c555c")
	match mood:
		"OFKELI": aura = Color("#d65a4f")
		"MUTLU": aura = Color("#e4c36f")
		"HUZUNLU": aura = Color("#6da9c9")
		"KARARLI": aura = Color("#8a9c80")
	target.draw_arc(center + Vector2(0, 8), 34.0, 0.0, TAU, 36, Color(aura, 0.38), 2.0)
	var tint := Color("#fff0cf") if flash else Color.WHITE
	target.draw_texture_rect_region(HERO_SHEET, destination, source, tint, false)
	# Tiny animated highlights make weapons and class silhouettes read clearly on mobile.
	var glint := 0.55 + 0.35 * (0.5 + 0.5 * sin(clock * 7.0))
	match hero_index:
		0:
			target.draw_line(animated_center + Vector2(52, -19), animated_center + Vector2(68, -49), Color(0.88, 0.76, 0.55, glint), 2.0)
		1:
			target.draw_arc(animated_center + Vector2(0, 0), 45.0, clock * 0.4, clock * 0.4 + 0.8, 18, Color(0.72, 0.48, 0.86, 0.45), 2.0)
		2:
			target.draw_circle(animated_center + Vector2(61, -34), 8.0 + glint * 2.0, Color(0.28, 0.82, 0.91, 0.12))
		3:
			target.draw_line(animated_center + Vector2(58, -30), animated_center + Vector2(70, -52), Color(0.88, 0.72, 0.49, glint), 3.0)
		4:
			target.draw_arc(animated_center + Vector2(57, -4), 25.0, -1.3, 1.3, 20, Color(0.73, 0.82, 0.53, 0.65), 1.5)

# Hand-drawn dungeon environment: deterministic stonework, worn seams, pillars and firelight.
static func draw_dungeon_floor(target: CanvasItem, size: Vector2, room_type: String, clock: float) -> void:
	# Seamless illustrated stone atlas replaces the old flat-color grid.
	target.draw_texture_rect(STONE_FLOOR, Rect2(Vector2.ZERO, size), true)
	_draw_stone_surface_detail(target, size, clock)
	# Outer masonry and inset border.
	target.draw_rect(Rect2(12, 30, size.x - 24, size.y - 48), Color("#08080b"), false, 10.0)
	target.draw_rect(Rect2(20, 38, size.x - 40, size.y - 64), Color("#77634e"), false, 2.0)
	target.draw_rect(Rect2(26, 44, size.x - 52, size.y - 76), Color(0.02, 0.015, 0.02, 0.28), false, 2.0)
	# Corner pillars with chipped highlights.
	for corner in [Vector2(38, 58), Vector2(size.x - 38, 58), Vector2(38, size.y - 58), Vector2(size.x - 38, size.y - 58)]:
		target.draw_rect(Rect2(corner - Vector2(13, 13), Vector2(26, 26)), Color("#242126"))
		target.draw_rect(Rect2(corner - Vector2(10, 10), Vector2(20, 20)), Color("#665344"))
		target.draw_rect(Rect2(corner - Vector2(7, 7), Vector2(14, 14)), Color("#302a2c"))
		target.draw_rect(Rect2(corner + Vector2(-8, -8), Vector2(3, 3)), Color("#b18b59"))
	# Room-specific floor dressing.
	if room_type == "boss":
		target.draw_rect(Rect2(size.x * 0.5 - 112, size.y * 0.5 - 112, 224, 224), Color("#291a22"), false, 5.0)
		target.draw_arc(size * 0.5, 112.0, 0.0, TAU, 48, Color("#9a4a49"), 3.0)
		target.draw_arc(size * 0.5, 82.0, 0.0, TAU, 40, Color("#b18b59"), 2.0)
		for i in range(8):
			var angle := TAU * float(i) / 8.0
			var mark := size * 0.5 + Vector2.RIGHT.rotated(angle) * 96.0
			target.draw_colored_polygon(PackedVector2Array([mark + Vector2(0,-8), mark + Vector2(7,0), mark + Vector2(0,8), mark + Vector2(-7,0)]), Color("#a34c51"))
	elif room_type == "treasure":
		target.draw_rect(Rect2(size.x * 0.5 - 100, size.y * 0.5 - 65, 200, 130), Color("#33271d"), false, 3.0)
		target.draw_rect(Rect2(size.x * 0.5 - 92, size.y * 0.5 - 57, 184, 114), Color("#80603b"), false, 2.0)
		for i in range(5):
			target.draw_circle(Vector2(size.x * 0.5 - 60 + i * 30, size.y * 0.5), 4.0, Color("#d8b76d"))
	# Wall torches: flickering ember, glow, iron bracket and sparks.
	for torch_x in [size.x * 0.18, size.x * 0.82]:
		var torch_y := size.y * 0.20
		var flicker := sin(clock * 9.0 + torch_x) * 3.0
		target.draw_circle(Vector2(torch_x, torch_y + 4), 35.0 + flicker, Color(0.86, 0.32, 0.10, 0.055))
		target.draw_rect(Rect2(torch_x - 3, torch_y + 2, 6, 18), Color("#765035"))
		target.draw_colored_polygon(PackedVector2Array([Vector2(torch_x, torch_y - 14 - flicker), Vector2(torch_x - 8, torch_y + 4), Vector2(torch_x + 7, torch_y + 4)]), Color("#e77b35"))
		target.draw_circle(Vector2(torch_x, torch_y - 3 - flicker * 0.4), 4.0, Color("#ffe0a0"))
		target.draw_circle(Vector2(torch_x - 10, torch_y - 15 - flicker), 2.0, Color(1.0, 0.55, 0.2, 0.65))
	# Distinctive floor dressing makes each room type readable before combat starts.
	RoomVisuals.draw_room_details(target, size, room_type, clock)

static func _draw_stone_surface_detail(target: CanvasItem, size: Vector2, clock: float) -> void:
	# Beveled grout and deterministic chips add depth without runtime textures or random allocations.
	for row in range(1, int(size.y / 64.0)):
		var y := float(row) * 64.0
		target.draw_line(Vector2(18, y), Vector2(size.x - 18, y), Color("#09090e", 0.22), 2.0)
		target.draw_line(Vector2(18, y + 2.0), Vector2(size.x - 18, y + 2.0), Color("#b19a84", 0.08), 1.0)
	for column in range(1, int(size.x / 80.0)):
		var x := float(column) * 80.0 + (32.0 if column % 2 == 0 else 0.0)
		for row in range(1, int(size.y / 64.0)):
			var y := float(row) * 64.0 + 12.0
			var seed := float(column * 17 + row * 31)
			if int(seed) % 3 == 0:
				target.draw_line(Vector2(x - 5.0, y), Vector2(x - 1.0, y + 5.0), Color("#b5a08b", 0.22), 1.0)
				target.draw_line(Vector2(x - 1.0, y + 5.0), Vector2(x + 4.0, y + 8.0), Color("#08080d", 0.4), 2.0)
			target.draw_rect(Rect2(Vector2(x + fposmod(seed, 13.0), y + 17.0), Vector2(2.0, 2.0)), Color("#c0a78b", 0.18))
	# Subtle animated torch bounce across the room.
	var shimmer := 0.5 + 0.5 * sin(clock * 2.0)
	target.draw_rect(Rect2(24, size.y - 25, size.x - 48, 1), Color(0.82, 0.48, 0.24, 0.035 + shimmer * 0.025))


static func draw_enemy(target: CanvasItem, center: Vector2, role: String, flash: bool = false, clock: float = 0.0) -> void:
	var bob := sin(clock * 6.0 + center.x * 0.03) * 1.6
	center += Vector2(0, bob)
	var frame := 0
	match role:
		"bruiser": frame = 1
		"flanker": frame = 2
		"ranged": frame = 0
		"support": frame = 3
		"tank": frame = 4
	_draw_atlas_creature(target, center, frame, flash)
	if role == "support":
		var pulse := 1.0 + sin(clock * 4.0) * 0.08
		target.draw_arc(center, 38.0 * pulse, 0.0, TAU, 32, Color("#82c99a", 0.65), 2.0)
	elif role == "ranged":
		target.draw_circle(center + Vector2(25, -32), 5.0 + sin(clock * 5.0), Color("#c69be8", 0.85))
	elif role == "bruiser":
		target.draw_arc(center + Vector2(0, 8), 29.0, 0.2, 2.9, 20, Color("#d69b63", 0.48), 2.0)
	elif role == "flanker":
		target.draw_line(center + Vector2(-35, 5), center + Vector2(-47, -7), Color("#c98be2", 0.6), 2.0)
	elif role == "tank":
		target.draw_rect(Rect2(center + Vector2(-23, -5), Vector2(46, 3)), Color("#c2a36b", 0.62))

static func draw_boss_crown(target: CanvasItem, center: Vector2, clock: float) -> void:
	var pulse := sin(clock * 3.0) * 2.0
	target.draw_colored_polygon(PackedVector2Array([
		center + Vector2(-29, -24), center + Vector2(-23, -45 - pulse),
		center + Vector2(-9, -31), center + Vector2(0, -52 - pulse),
		center + Vector2(10, -31), center + Vector2(25, -44 - pulse),
		center + Vector2(29, -24)
	]), Color("#c49a50"))
	target.draw_line(center + Vector2(-28, -24), center + Vector2(28, -24), Color("#f0d28b"), 3.0)
