extends Label
class_name DamagePopup3D

func on_pool_acquired() -> void:
	visible = true
	modulate.a = 1.0

func on_pool_released() -> void:
	visible = false
	text = ""
