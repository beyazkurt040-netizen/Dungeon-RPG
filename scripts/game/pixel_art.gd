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
