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

static func draw_character(target: CanvasItem, center: Vector2, index: int, flash: bool = false) -> void:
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
