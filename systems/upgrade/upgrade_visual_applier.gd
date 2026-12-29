extends RefCounted
class_name UpgradeVisualApplier

static func apply_to_mesh(mesh_instance: MeshInstance3D, level: int) -> bool:
	if not is_instance_valid(mesh_instance) or mesh_instance.mesh == null:
		push_error("UpgradeVisualApplier: target MeshInstance3D or mesh is missing.")
		return false
	var applied := false
	for surface_index in range(mesh_instance.mesh.get_surface_count()):
		var material := mesh_instance.get_active_material(surface_index) as ShaderMaterial
		if material == null or material.shader == null:
			continue
		var has_upgrade_uniform := false
		for uniform_info in material.shader.get_shader_uniform_list():
			if String(uniform_info.get("name", "")) == "upgrade_level":
				has_upgrade_uniform = true
				break
		if not has_upgrade_uniform:
			continue
		var unique_material := material.duplicate() as ShaderMaterial
		mesh_instance.set_surface_override_material(surface_index, unique_material)
		unique_material.set_shader_parameter("upgrade_level", clampi(level, 0, 9))
		applied = true
	if not applied:
		push_error("UpgradeVisualApplier: no compatible ShaderMaterial with 'upgrade_level' uniform found.")
	return applied
