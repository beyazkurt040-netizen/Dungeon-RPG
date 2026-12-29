extends Node3D
class_name WorldEnvironmentSetup3D

@export var environment: Environment
@export var directional_light: DirectionalLight3D

func apply_profile() -> bool:
	if environment == null:
		push_error("WorldEnvironmentSetup3D: assign an Environment resource.")
		return false
	var world_environment := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_environment == null:
		push_error("WorldEnvironmentSetup3D: child WorldEnvironment is missing.")
		return false
	world_environment.environment = environment
	if is_instance_valid(directional_light):
		directional_light.shadow_enabled = true
	return true
