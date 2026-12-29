extends CanvasLayer
class_name HUDController3D

@export var player_path: NodePath
@export var hp_bar_path: NodePath
@export var sp_bar_path: NodePath
@export var hp_label_path: NodePath
@onready var _player: Node = get_node_or_null(player_path)
@onready var _hp_bar: ProgressBar = get_node_or_null(hp_bar_path) as ProgressBar
@onready var _sp_bar: ProgressBar = get_node_or_null(sp_bar_path) as ProgressBar
@onready var _hp_label: Label = get_node_or_null(hp_label_path) as Label

func _ready() -> void:
	if is_instance_valid(_player) and _player.has_signal("health_changed"):
		_player.health_changed.connect(_on_health_changed)
	var controller := _player as PlayerController3D
	if controller != null:
		_on_health_changed(controller.health, controller.max_health)

func _on_health_changed(current: float, maximum: float) -> void:
	if is_instance_valid(_hp_bar):
		_hp_bar.max_value = maximum
		_hp_bar.value = current
	if is_instance_valid(_hp_label):
		_hp_label.text = "HP  %d / %d" % [roundi(current), roundi(maximum)]

func set_sp(current: float, maximum: float) -> void:
	if is_instance_valid(_sp_bar):
		_sp_bar.max_value = maximum
		_sp_bar.value = current
