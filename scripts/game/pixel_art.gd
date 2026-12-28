extends RefCounted
class_name PixelArt

const STONE_FLOOR: Texture2D = preload("res://assets/stone_floor.svg")
const HERO_SHEET: Texture2D = preload("res://assets/hero_sheet.svg")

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
	var palette := {
		"W": Color("#d8cfb5"), "G": Color("#59665b"), "Y": Color("#d6ad58"), "R": Color("#51423d")
	}
	if flash:
		palette["W"] = Color("#fff0cf")
		palette["G"] = Color("#fff0cf")
	_draw_sprite(target, center, SKELETON, palette, 4.0)

static func draw_boss(target: CanvasItem, center: Vector2, flash: bool = false) -> void:
	var palette := {
		"D": Color("#542d35"), "Y": Color("#e2b65d"), "R": Color("#a63d42")
	}
	if flash:
		palette["D"] = Color("#f2d6a0")
		palette["R"] = Color("#fff0cf")
	_draw_sprite(target, center, BOSS, palette, 4.0)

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


static func draw_character(target: CanvasItem, center: Vector2, index: int, flash: bool = false, mood: String = "KARARLI") -> void:
	var hero_index := clampi(index, 0, 4)
	var destination := Rect2(center - Vector2(32, 48), Vector2(64, 96))
	var source := Rect2(Vector2(hero_index * 64, 0), Vector2(64, 96))
	target.draw_circle(center + Vector2(0, 37), 19.0, Color(0.015, 0.012, 0.018, 0.48))
	var aura := Color("#9c555c")
	match mood:
		"OFKELI": aura = Color("#d65a4f")
		"MUTLU": aura = Color("#e4c36f")
		"HUZUNLU": aura = Color("#6da9c9")
		"KARARLI": aura = Color("#8a9c80")
	target.draw_arc(center + Vector2(0, 8), 34.0, 0.0, TAU, 36, Color(aura, 0.38), 2.0)
	var tint := Color("#fff0cf") if flash else Color.WHITE
	target.draw_texture_rect_region(HERO_SHEET, destination, source, tint, false)

# Hand-drawn dungeon environment: deterministic stonework, worn seams, pillars and firelight.
static func draw_dungeon_floor(target: CanvasItem, size: Vector2, room_type: String, clock: float) -> void:
	# Seamless illustrated stone atlas replaces the old flat-color grid.
	target.draw_texture_rect(STONE_FLOOR, Rect2(Vector2.ZERO, size), true)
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

static func draw_enemy(target: CanvasItem, center: Vector2, role: String, flash: bool = false, clock: float = 0.0) -> void:
	draw_skeleton(target, center, flash)
	var metal := Color("#c5b18b") if not flash else Color("#fff0cf")
	match role:
		"bruiser":
			target.draw_line(center + Vector2(17, 1), center + Vector2(32, -24), Color("#76503a"), 5.0)
			target.draw_colored_polygon(PackedVector2Array([center + Vector2(25,-29), center + Vector2(40,-32), center + Vector2(35,-15)]), metal)
		"flanker":
			target.draw_line(center + Vector2(-17, 1), center + Vector2(-30, -17), Color("#a9b2bb"), 3.0)
			target.draw_line(center + Vector2(17, 1), center + Vector2(30, -17), Color("#a9b2bb"), 3.0)
			target.draw_arc(center, 25.0 + sin(clock * 8.0) * 2.0, -2.5, 2.5, 18, Color("#d77b83"), 2.0)
		"ranged":
			target.draw_arc(center + Vector2(19, 0), 17.0, -1.5, 1.5, 16, Color("#b68bd9"), 3.0)
			target.draw_line(center + Vector2(19, -16), center + Vector2(19, 16), Color("#9b7a56"), 2.0)
			target.draw_circle(center + Vector2(0, -2), 3.0, Color("#c69be8"))
		"support":
			target.draw_circle(center + Vector2(0, -22), 7.0, Color("#82c99a", 0.85))
			target.draw_arc(center, 26.0 + sin(clock * 5.0) * 2.0, 0.0, TAU, 20, Color("#82c99a", 0.65), 2.0)
		"tank":
			target.draw_rect(Rect2(center + Vector2(-23, -17), Vector2(12, 30)), Color("#8a7959"))
			target.draw_rect(Rect2(center + Vector2(11, -17), Vector2(12, 30)), Color("#8a7959"))
			target.draw_rect(Rect2(center + Vector2(-20, -14), Vector2(6, 23)), Color("#c4ad78"))
		_:
			pass

static func draw_boss_crown(target: CanvasItem, center: Vector2, clock: float) -> void:
	var pulse := sin(clock * 3.0) * 2.0
	target.draw_colored_polygon(PackedVector2Array([
		center + Vector2(-29, -24), center + Vector2(-23, -45 - pulse),
		center + Vector2(-9, -31), center + Vector2(0, -52 - pulse),
		center + Vector2(10, -31), center + Vector2(25, -44 - pulse),
		center + Vector2(29, -24)
	]), Color("#c49a50"))
	target.draw_line(center + Vector2(-28, -24), center + Vector2(28, -24), Color("#f0d28b"), 3.0)
