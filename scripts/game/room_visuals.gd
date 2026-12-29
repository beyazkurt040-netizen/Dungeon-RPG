extends RefCounted
class_name RoomVisuals

# Lightweight, code-drawn set dressing. All geometry is screen-space and deterministic;
# only ember/glow intensity changes with the animation clock.
static func draw_room_details(target: CanvasItem, size: Vector2, room_type: String, clock: float) -> void:
	var center := size * 0.5
	_draw_perimeter_props(target, size, clock)
	match room_type:
		"cursed_ritual":
			_draw_ritual(target, center, clock)
		"trap_hall":
			_draw_trap_hall(target, size, clock)
		"elite":
			_draw_elite_hall(target, size, clock)
		"boss_prep":
			_draw_altar(target, size, clock)
		"boss":
			_draw_boss_arena(target, center, clock)
		"corridor":
			_draw_corridor(target, size)
		"treasure":
			_draw_treasure(target, center, clock)
		"combat":
			_draw_combat_debris(target, size, clock)


static func _draw_boss_arena(target: CanvasItem, center: Vector2, clock: float) -> void:
	var pulse := 0.5 + 0.5 * sin(clock * 1.7)
	target.draw_circle(center, 154.0, Color(0.22, 0.035, 0.045, 0.08 + pulse * 0.035))
	target.draw_arc(center, 148.0, 0.0, TAU, 72, Color("#a5484d", 0.78), 4.0)
	target.draw_arc(center, 118.0, 0.0, TAU, 64, Color("#c09a67", 0.48), 2.0)
	target.draw_arc(center, 78.0, 0.0, TAU, 56, Color("#8f3f4c", 0.62), 3.0)
	for i in range(12):
		var angle := TAU * float(i) / 12.0
		var direction := Vector2.RIGHT.rotated(angle)
		var outer := center + direction * 148.0
		var inner := center + direction * 124.0
		target.draw_line(inner, outer, Color("#d0a36a", 0.58), 3.0)
		var tip := center + direction * 165.0
		target.draw_colored_polygon(PackedVector2Array([
			tip + direction * 8.0,
			tip + direction.rotated(PI * 0.5) * 5.0,
			tip - direction * 8.0,
			tip + direction.rotated(-PI * 0.5) * 5.0
		]), Color("#9b414a", 0.82))
	target.draw_circle(center, 34.0 + pulse * 5.0, Color(0.72, 0.12, 0.16, 0.10))
	target.draw_arc(center, 40.0 + pulse * 3.0, 0.0, TAU, 40, Color("#e0a06a", 0.7), 2.0)


static func _draw_ritual(target: CanvasItem, center: Vector2, clock: float) -> void:
	var pulse := 0.5 + 0.5 * sin(clock * 2.2)
	target.draw_circle(center, 100.0, Color(0.16, 0.035, 0.055, 0.12 + pulse * 0.035))
	target.draw_arc(center, 96.0, 0.0, TAU, 64, Color("#8f3f4c", 0.74), 3.0)
	target.draw_arc(center, 78.0, 0.0, TAU, 56, Color("#c09a67", 0.58), 2.0)
	target.draw_arc(center, 54.0, 0.0, TAU, 48, Color("#8f3f4c", 0.55), 2.0)
	for i in range(8):
		var angle := TAU * float(i) / 8.0 + clock * 0.035
		var direction := Vector2.RIGHT.rotated(angle)
		var outer := center + direction * 88.0
		var inner := center + direction * 58.0
		target.draw_line(inner, outer, Color("#c09a67", 0.56), 2.0)
		var point := center + direction * 112.0
		target.draw_colored_polygon(PackedVector2Array([point + direction * 7.0, point + direction.rotated(PI * 0.5) * 5.0, point - direction * 7.0, point + direction.rotated(-PI * 0.5) * 5.0]), Color("#b34e59", 0.8))
	for i in range(5):
		var angle := clock * 0.24 + TAU * float(i) / 5.0
		var mote := center + Vector2.RIGHT.rotated(angle) * (126.0 + sin(clock * 1.8 + float(i)) * 5.0)
		target.draw_circle(mote, 2.0 + pulse, Color("#e5a66e", 0.68))


static func _draw_trap_hall(target: CanvasItem, size: Vector2, clock: float) -> void:
	for row in range(2):
		for column in range(4):
			var plate := Rect2(Vector2(size.x * 0.22 + column * size.x * 0.145, size.y * 0.34 + row * size.y * 0.25), Vector2(58.0, 34.0))
			target.draw_rect(plate, Color("#242126"))
			target.draw_rect(plate.grow(-4.0), Color("#51433c"), false, 2.0)
			var glow := 0.28 + 0.18 * (0.5 + 0.5 * sin(clock * 2.0 + float(column + row * 4)))
			target.draw_circle(plate.get_center(), 3.0, Color(0.78, 0.24, 0.18, glow))
	for side in [-1.0, 1.0]:
		var x: float = size.x * (0.5 + float(side) * 0.36)
		target.draw_line(Vector2(x, size.y * 0.22), Vector2(x, size.y * 0.78), Color("#8e4842", 0.45), 2.0)
		for i in range(4):
			var y := size.y * 0.27 + float(i) * size.y * 0.16
			target.draw_line(Vector2(x - 7.0, y), Vector2(x + 7.0, y), Color("#c09a67", 0.5), 2.0)


static func _draw_elite_hall(target: CanvasItem, size: Vector2, clock: float) -> void:
	for side in [-1.0, 1.0]:
		var x: float = size.x * (0.13 if float(side) < 0.0 else 0.87)
		target.draw_rect(Rect2(x - 15.0, size.y * 0.22, 30.0, 90.0), Color("#3a2028"))
		target.draw_rect(Rect2(x - 12.0, size.y * 0.24, 24.0, 82.0), Color("#71343d"))
		target.draw_colored_polygon(PackedVector2Array([Vector2(x - 12.0, size.y * 0.24), Vector2(x + 12.0, size.y * 0.24), Vector2(x, size.y * 0.34)]), Color("#c09a67"))
		var pulse := 0.65 + 0.2 * sin(clock * 2.0 + float(side))
		target.draw_circle(Vector2(x, size.y * 0.39), 5.0, Color(0.82, 0.42, 0.28, pulse))
	target.draw_arc(Vector2(size.x * 0.5, size.y * 0.53), 72.0, PI, TAU, 48, Color("#9b4b4e", 0.52), 3.0)
	target.draw_line(Vector2(size.x * 0.5 - 54.0, size.y * 0.53), Vector2(size.x * 0.5 + 54.0, size.y * 0.53), Color("#c09a67", 0.45), 2.0)


static func _draw_altar(target: CanvasItem, size: Vector2, clock: float) -> void:
	var center := Vector2(size.x * 0.5, size.y * 0.56)
	target.draw_rect(Rect2(center + Vector2(-68.0, -18.0), Vector2(136.0, 42.0)), Color("#28232a"))
	target.draw_rect(Rect2(center + Vector2(-58.0, -27.0), Vector2(116.0, 12.0)), Color("#786047"))
	target.draw_rect(Rect2(center + Vector2(-49.0, -15.0), Vector2(98.0, 30.0)), Color("#47343a"))
	target.draw_rect(Rect2(center + Vector2(-42.0, -11.0), Vector2(84.0, 3.0)), Color("#b18b59"))
	for side in [-1.0, 1.0]:
		var x: float = size.x * (0.5 + float(side) * 0.25)
		var flame := 5.0 + sin(clock * 7.0 + float(side)) * 2.0
		target.draw_circle(Vector2(x, size.y * 0.43), 22.0 + flame, Color(0.9, 0.35, 0.12, 0.07))
		target.draw_colored_polygon(PackedVector2Array([Vector2(x, size.y * 0.43 - flame * 2.0), Vector2(x - 7.0, size.y * 0.43 + 8.0), Vector2(x + 7.0, size.y * 0.43 + 8.0)]), Color("#e77b35"))
		target.draw_circle(Vector2(x, size.y * 0.43 + 1.0), 3.0, Color("#ffe0a0"))


static func _draw_corridor(target: CanvasItem, size: Vector2) -> void:
	for i in range(5):
		var y := size.y * 0.25 + float(i) * size.y * 0.12
		var half_width := size.x * (0.13 + float(i) * 0.045)
		target.draw_line(Vector2(size.x * 0.5 - half_width, y), Vector2(size.x * 0.5 + half_width, y), Color("#b29a7a", 0.12), 2.0)
	for side in [-1.0, 1.0]:
		for i in range(4):
			var x: float = size.x * (0.5 + float(side) * (0.24 + float(i) * 0.055))
			var y := size.y * (0.31 + float((i * 3) % 5) * 0.105)
			target.draw_rect(Rect2(Vector2(x, y), Vector2(13.0, 5.0)), Color("#a58a6c", 0.24))


static func _draw_treasure(target: CanvasItem, center: Vector2, clock: float) -> void:
	var chest := Rect2(center + Vector2(-39.0, -15.0), Vector2(78.0, 44.0))
	target.draw_rect(chest.grow(5.0), Color("#211a18"))
	target.draw_rect(Rect2(chest.position, Vector2(chest.size.x, 16.0)), Color("#9a6b36"))
	target.draw_rect(Rect2(chest.position + Vector2(0.0, 16.0), Vector2(chest.size.x, 28.0)), Color("#62442c"))
	target.draw_rect(Rect2(chest.position + Vector2(7.0, 4.0), Vector2(64.0, 3.0)), Color("#e0bd75"))
	target.draw_rect(Rect2(center + Vector2(-4.0, 3.0), Vector2(8.0, 17.0)), Color("#d8b76d"))
	target.draw_circle(center + Vector2(0.0, -23.0), 20.0 + sin(clock * 2.0) * 2.0, Color(0.9, 0.66, 0.25, 0.08))


static func _draw_combat_debris(target: CanvasItem, size: Vector2, clock: float) -> void:
	for i in range(9):
		var x := fposmod(float(i) * 113.0 + 47.0, size.x - 72.0) + 36.0
		var y := fposmod(float(i) * 71.0 + 29.0, size.y - 110.0) + 55.0
		var chip := 3.0 + float(i % 3) * 2.0
		target.draw_rect(Rect2(Vector2(x, y), Vector2(chip * 1.8, chip)), Color("#9a8975", 0.22))
	var pulse := 0.12 + 0.04 * sin(clock * 1.6)
	target.draw_arc(Vector2(size.x * 0.5, size.y * 0.5), 142.0, 0.0, TAU, 56, Color(0.63, 0.25, 0.24, pulse), 1.5)


# Reusable perimeter dressing: keeps the combat lane clear while making rooms feel hand-built.
static func _draw_perimeter_props(target: CanvasItem, size: Vector2, clock: float) -> void:
	var pulse := 0.5 + 0.5 * sin(clock * 2.0)
	for side in [-1.0, 1.0]:
		var x := size.x * (0.12 if side < 0.0 else 0.88)
		var y := size.y * 0.76
		# Broken crates with dark outlines, wooden slats and iron corner bands.
		var crate := Rect2(Vector2(x - 17.0, y - 13.0), Vector2(34.0, 27.0))
		target.draw_rect(crate.grow(3.0), Color("#111016", 0.72))
		target.draw_rect(crate, Color("#493326"))
		target.draw_rect(crate.grow(-4.0), Color("#795437"))
		target.draw_line(crate.position + Vector2(3, 4), crate.end - Vector2(3, 4), Color("#b08352", 0.65), 2.0)
		target.draw_line(crate.position + Vector2(3, crate.size.y - 4), crate.end - Vector2(3, crate.size.y - 4), Color("#2b211f"), 2.0)
		target.draw_line(crate.position + Vector2(7, 0), crate.position + Vector2(7, crate.size.y), Color("#c09a67", 0.45), 2.0)
		target.draw_line(crate.end - Vector2(7, 0), crate.end - Vector2(7, crate.size.y), Color("#c09a67", 0.45), 2.0)
		# Small moss and rubble accents vary deterministically by side.
		target.draw_circle(Vector2(x + side * 22.0, y + 12.0), 4.0, Color("#64724b", 0.42))
		target.draw_circle(Vector2(x - side * 25.0, y + 17.0), 2.5, Color("#a18a73", 0.4))
	# Wall-mounted iron sconces with animated warm cores.
	for side in [-1.0, 1.0]:
		var x := size.x * (0.12 if side < 0.0 else 0.88)
		var y := size.y * 0.22
		target.draw_rect(Rect2(x - 5.0, y + 5.0, 10.0, 18.0), Color("#30252a"))
		target.draw_circle(Vector2(x, y), 13.0 + pulse * 2.0, Color(0.92, 0.38, 0.12, 0.045))
		target.draw_circle(Vector2(x, y - 2.0), 3.0 + pulse, Color("#ffd18a", 0.75))
