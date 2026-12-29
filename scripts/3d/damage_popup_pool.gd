extends CanvasLayer
class_name DamagePopupPool3D

@export var camera: Camera3D
@export var popup_scene: PackedScene
@export_range(1, 128) var pool_size: int = 24
@export var rise_speed: float = 42.0
@export var lifetime: float = 0.75

var _active: Array[Dictionary] = []

func _ready() -> void:
	if popup_scene == null:
		push_error("DamagePopupPool3D: popup_scene is not assigned.")
		return
	PoolManager.prewarm(popup_scene, pool_size, self)
	EventBus.damage_dealt.connect(_on_damage_dealt)

func _on_damage_dealt(_attacker: Node, target: Node, amount: float, critical: bool, _element: StringName) -> void:
	if target is Node3D:
		show_damage((target as Node3D).global_position + Vector3.UP, amount, critical)

func show_damage(world_position: Vector3, amount: float, critical: bool = false) -> void:
	if not is_instance_valid(camera) or popup_scene == null:
		return
	var label := PoolManager.acquire(popup_scene, self) as Label
	if label == null:
		return
	label.text = str(roundi(amount)) + ("!" if critical else "")
	label.modulate = Color(1.0, 0.72, 0.18) if critical else Color(1.0, 1.0, 1.0)
	label.scale = Vector2.ONE * (1.35 if critical else 1.0)
	_active.append({"label": label, "world": world_position, "age": 0.0})

func _process(delta: float) -> void:
	for index in range(_active.size() - 1, -1, -1):
		var entry: Dictionary = _active[index]
		var age: float = float(entry.age) + delta
		var label: Label = entry.label
		var world: Vector3 = entry.world
		entry.age = age
		if age >= lifetime:
			PoolManager.release(label)
			_active.remove_at(index)
			continue
		if is_instance_valid(camera):
			label.position = camera.unproject_position(world) + Vector2(0.0, -age * rise_speed)
			label.modulate.a = 1.0 - age / lifetime
