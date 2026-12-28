extends RefCounted
class_name PixelArt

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


const HERO_VARIANTS := [
	[
		"....KKKK....","...KSSSSK...","...KSKKSK...","....KSSK....",
		"..MMMMMMMM..",".MMRMMMMRMM.","..MMMMMMMM..","...BBWWBB...",
		"...BBWWBB...","...BBKKBB...","..BBB..BBB..","..BB....BB.."
	],
	[
		"....PPPP....","...PSSSSP...","...PSKSKP...","....PSSP....",
		"..PPPPPPPP..",".PPRPPPPPRP.","..PPPPPPPP..","...BBWWBB...",
		"..BBBWWBBB..","..BB....BB..",".BBB....BBB.","..BB......BB"
	],
	[
		"....CCCC....","...CSSSSC...","...CSYYSC...","....CSSC....",
		"..CCCCCCCC..",".CCWCCCCWCC.","..CCCCCCCC..","...WWCCWW...",
		"...WWCCWW...","...CC..CC...","..CCC..CCC..","..CC....CC.."
	],
	[
		"....OOOO....","...OSSSSO...","...OSKKSO...","....OSSO....",
		"..OOOOOOOO..",".OOROOOOORO.","..OOOOOOOO..","...BBWWBB...",
		"..BBBBBBBB..","..BB....BB..",".BBB....BBB.","..BB....BB.."
	],
	[
		"....GGGG....","...GSSSSG...","...GSKKSG...","....GSSG....",
		"..GGGGGGGG..",".GGRGGGGGRG.","..GGGGGGGG..","...WWGGWW...",
		"...WWGGWW...","...GG..GG...","..GGG..GGG..","..GG....GG.."
	]
]

static func draw_character(target: CanvasItem, center: Vector2, index: int, flash: bool = false, mood: String = "KARARLI") -> void:
	var palettes := [
		{"K":Color("#252a32"),"S":Color("#d6c7a8"),"M":Color("#8d969f"),"R":Color("#a73b40"),"B":Color("#343d4b"),"W":Color("#d9d4c8")},
		{"P":Color("#392b48"),"S":Color("#d6b99a"),"K":Color("#302536"),"B":Color("#4c405a"),"W":Color("#d9d4c8"),"R":Color("#a94b67")},
		{"C":Color("#29464c"),"S":Color("#d6c7a8"),"Y":Color("#e2b65d"),"W":Color("#d9d4c8")},
		{"O":Color("#78502f"),"S":Color("#d6b58e"),"K":Color("#342a24"),"B":Color("#493b31"),"W":Color("#e1d5c1"),"R":Color("#a63d42")},
		{"G":Color("#42583d"),"S":Color("#d6c7a8"),"K":Color("#29352b"),"W":Color("#e0dfc8"),"R":Color("#9a493d")}
	]
	var palette: Dictionary = palettes[clampi(index, 0, 4)].duplicate()
	if flash:
		for key in palette:
			palette[key] = Color("#fff0cf")
	_draw_sprite(target, center, HERO_VARIANTS[clampi(index, 0, 4)], palette, 5.0)
	# Distinct equipment silhouettes: sword, twin daggers, arcane staff, heavy axe, and bow.
	var hand := center + Vector2(27, 3)
	match index:
		0:
			target.draw_line(hand, hand + Vector2(22, -27), Color("#d9dce0"), 5.0)
			target.draw_line(hand + Vector2(14, -17), hand + Vector2(26, -7), Color("#b28a48"), 4.0)
		1:
			target.draw_line(center + Vector2(-24, 3), center + Vector2(-39, -17), Color("#d5d9e0"), 3.0)
			target.draw_line(center + Vector2(24, 3), center + Vector2(39, -17), Color("#d5d9e0"), 3.0)
		2:
			target.draw_line(center + Vector2(27, 12), center + Vector2(27, -38), Color("#8b6747"), 5.0)
			target.draw_circle(center + Vector2(27, -43), 9.0, Color("#71d9ed"))
			target.draw_circle(center + Vector2(27, -43), 4.0, Color("#e6fbff"))
		3:
			target.draw_line(center + Vector2(23, 8), center + Vector2(43, -22), Color("#76502f"), 7.0)
			target.draw_colored_polygon(PackedVector2Array([center + Vector2(36,-24), center + Vector2(53,-35), center + Vector2(48,-13)]), Color("#b7bec4"))
		4:
			target.draw_arc(center + Vector2(31, -1), 23.0, -1.4, 1.4, 16, Color("#c8b58b"), 4.0)
			target.draw_line(center + Vector2(31, -24), center + Vector2(31, 22), Color("#8a6a45"), 3.0)
	# Face details change with the hero's current emotion.
	var eye_color := Color("#fff0cf")
	var pupil_color := Color("#25212a")
	target.draw_rect(Rect2(center + Vector2(-10, -19), Vector2(4, 3)), eye_color)
	target.draw_rect(Rect2(center + Vector2(6, -19), Vector2(4, 3)), eye_color)
	target.draw_rect(Rect2(center + Vector2(-9, -18), Vector2(2, 2)), pupil_color)
	target.draw_rect(Rect2(center + Vector2(7, -18), Vector2(2, 2)), pupil_color)
	match mood:
		"OFKELI":
			target.draw_line(center + Vector2(-12, -23), center + Vector2(-5, -21), Color("#35202a"), 2.5)
			target.draw_line(center + Vector2(5, -21), center + Vector2(12, -23), Color("#35202a"), 2.5)
			target.draw_line(center + Vector2(-4, -9), center + Vector2(4, -9), Color("#8b343b"), 2.5)
		"MUTLU":
			target.draw_arc(center + Vector2(0, -12), 6.0, 0.15, 2.99, 12, Color("#6b3038"), 2.5)
		"HUZUNLU":
			target.draw_line(center + Vector2(-12, -21), center + Vector2(-5, -23), Color("#35202a"), 2.5)
			target.draw_line(center + Vector2(5, -23), center + Vector2(12, -21), Color("#35202a"), 2.5)
			target.draw_circle(center + Vector2(12, -11), 2.0, Color("#75c8e8"))
			target.draw_arc(center + Vector2(0, -5), 5.0, 3.3, 6.1, 12, Color("#6b3038"), 2.0)
		_:
			target.draw_line(center + Vector2(-4, -9), center + Vector2(4, -9), Color("#6b3038"), 2.0)


# Hand-drawn dungeon environment: deterministic stonework, worn seams, pillars and firelight.
static func draw_dungeon_floor(target: CanvasItem, size: Vector2, room_type: String, clock: float) -> void:
	var tile_size := 48
	target.draw_rect(Rect2(Vector2.ZERO, size), Color("#100f13"))
	for y in range(0, int(size.y) + tile_size, tile_size):
		for x in range(0, int(size.x) + tile_size, tile_size):
			var cell := int(x / tile_size) + int(y / tile_size) * 17
			var shade := float(abs(cell * 37 + 11) % 7) / 100.0
			var base := Color(0.105 + shade, 0.098 + shade, 0.105 + shade)
			var rect := Rect2(x, y, tile_size - 2, tile_size - 2)
			target.draw_rect(rect, base)
			target.draw_rect(Rect2(x + 3, y + 3, tile_size - 8, 2), Color(0.30, 0.27, 0.25, 0.20))
			target.draw_line(Vector2(x + 5, y + 8), Vector2(x + 5, y + tile_size - 7), Color(0.025, 0.022, 0.028, 0.65), 2.0)
			if cell % 5 == 0:
				target.draw_line(Vector2(x + 15, y + 23), Vector2(x + 24, y + 28), Color("#393238"), 2.0)
				target.draw_line(Vector2(x + 24, y + 28), Vector2(x + 29, y + 37), Color("#393238"), 1.0)
			if cell % 9 == 2:
				target.draw_rect(Rect2(x + 31, y + 12, 4, 3), Color("#51443e"))
			if cell % 7 == 3:
				target.draw_rect(Rect2(x + 12, y + 38, 8, 2), Color(0.025, 0.02, 0.025, 0.8))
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
