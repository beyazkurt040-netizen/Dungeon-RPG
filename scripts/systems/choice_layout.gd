extends RefCounted
class_name ChoiceLayout

## Shared hit-testing and drawing geometry for every choice overlay.
## Supports one to six cards without assuming a fixed option count.

static func card_rect(viewport_size: Vector2, option_count: int, option_index: int, top_ratio: float = 0.64, bottom_ratio: float = 0.94, gap: float = 8.0) -> Rect2:
	var count := maxi(1, option_count)
	if option_index < 0 or option_index >= count:
		return Rect2()
	var columns := mini(3, count)
	var rows := ceili(float(count) / float(columns))
	var cell_width := viewport_size.x / float(columns)
	var available_height := maxf(1.0, viewport_size.y * (bottom_ratio - top_ratio))
	var cell_height := available_height / float(rows)
	var column := option_index % columns
	var row := int(option_index / columns)
	return Rect2(
		Vector2(float(column) * cell_width + gap, viewport_size.y * top_ratio + float(row) * cell_height + gap),
		Vector2(maxf(1.0, cell_width - gap * 2.0), maxf(1.0, cell_height - gap * 2.0))
	)

static func index_at(viewport_size: Vector2, option_count: int, point: Vector2, top_ratio: float = 0.64, bottom_ratio: float = 0.94, gap: float = 8.0) -> int:
	for option_index in range(option_count):
		if card_rect(viewport_size, option_count, option_index, top_ratio, bottom_ratio, gap).has_point(point):
			return option_index
	return -1
