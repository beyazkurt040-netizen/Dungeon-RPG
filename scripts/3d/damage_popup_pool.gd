extends CanvasLayer
class_name DamagePopupPool3D

@export var camera: Camera3D
@export var player_path: NodePath
@export var pool_size: int = 24
@export var rise_speed: float = 42.0
@export var lifetime: float = 0.75

var _available: Array[Label] = []
var _active: Array[Dictionary] = []

func _ready() -> void:
	var player := get_node_or_null(player_path)
	if is_instance_valid(player) and player.has_signal("hit_confirmed"):
		player.hit_confirmed.connect(_on_player_hit_confirmed)
	for index in range(maxi(pool_size, 1)):
		var label := Label.new()
		label.visible = false
		label.add_theme_font_size_override("font_size", 22)
		add_child(label)
		_available.append(label)

func _on_player_hit_confirmed(target: Node, amount: float, critical: bool) -> void:
	if target is Node3D:
		show_damage((target as Node3D).global_position + Vector3.UP, amount, critical)

func show_damage(world_position: Vector3, amount: float, critical: bool = false) -> void:
	if not is_instance_valid(camera) or _available.is_empty():
		return
	var label: Label = _available.pop_back()
	label.text = str(roundi(amount)) + ("!" if critical else "")
	label.modulate = Color(1.0, 0.72, 0.18) if critical else Color(1.0, 1.0, 1.0)
	label.scale = Vector2.ONE * (1.35 if critical else 1.0)
	label.visible = true
	_active.append({"label": label, "world": world_position, "age": 0.0})

func _process(delta: float) -> void:
	for index in range(_active.size() - 1, -1, -1):
		var entry: Dictionary = _active[index]
		var age: float = float(entry.age) + delta
		var label: Label = entry.label
		var world: Vector3 = entry.world
		entry.age = age
		if age >= lifetime:
			label.visible = false
			_available.append(label)
			_active.remove_at(index)
			continue
		var screen := camera.unproject_position(world)
		label.position = screen + Vector2(0.0, -age * rise_speed)
		label.modulate.a = 1.0 - age / lifetime
