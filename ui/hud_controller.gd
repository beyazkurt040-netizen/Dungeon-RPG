extends CanvasLayer
class_name HUDController3D

@export var player_path: NodePath
@export var hp_bar_path: NodePath
@export var sp_bar_path: NodePath
@export var hp_label_path: NodePath
@export var inventory_panel_path: NodePath
@export var blacksmith_panel_path: NodePath
@export var inventory_button_path: NodePath
@export var blacksmith_button_path: NodePath
@onready var _player: Node = get_node_or_null(player_path)
@onready var _hp_bar: ProgressBar = get_node_or_null(hp_bar_path) as ProgressBar
@onready var _sp_bar: ProgressBar = get_node_or_null(sp_bar_path) as ProgressBar
@onready var _hp_label: Label = get_node_or_null(hp_label_path) as Label
@onready var _inventory_panel: Control = get_node_or_null(inventory_panel_path) as Control
@onready var _blacksmith_panel: Control = get_node_or_null(blacksmith_panel_path) as Control
@onready var _inventory_button: Button = get_node_or_null(inventory_button_path) as Button
@onready var _blacksmith_button: Button = get_node_or_null(blacksmith_button_path) as Button

func _ready() -> void:
	if is_instance_valid(_inventory_button):
		_inventory_button.pressed.connect(toggle_inventory)
	if is_instance_valid(_blacksmith_button):
		_blacksmith_button.pressed.connect(toggle_blacksmith)
	if is_instance_valid(_player) and _player.has_signal("health_changed"):
		_player.health_changed.connect(_on_health_changed)
	if is_instance_valid(_player) and _player.has_signal("sp_changed"):
		_player.sp_changed.connect(set_sp)
	var controller := _player as PlayerController3D
	if controller != null:
		_on_health_changed(controller.health, controller.max_health)
		set_sp(controller.sp, controller.max_sp)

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

func toggle_inventory() -> void:
	if is_instance_valid(_inventory_panel):
		_inventory_panel.visible = not _inventory_panel.visible

func toggle_blacksmith() -> void:
	if is_instance_valid(_blacksmith_panel):
		_blacksmith_panel.visible = not _blacksmith_panel.visible
