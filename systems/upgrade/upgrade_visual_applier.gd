extends RefCounted
class_name UpgradeVisualApplier

static func apply_to_mesh(mesh_instance: MeshInstance3D, level: int) -> bool:
	if not is_instance_valid(mesh_instance) or mesh_instance.mesh == null:
		push_error("UpgradeVisualApplier: target MeshInstance3D or mesh is missing.")
		return false
	var applied := false
	for surface_index in range(mesh_instance.mesh.get_surface_count()):
		var material := mesh_instance.get_active_material(surface_index)
		if material is ShaderMaterial:
			var shader_material := material as ShaderMaterial
			if shader_material.shader == null or shader_material.shader.get_shader_uniform_list().all(func(u: Dictionary) -> bool: return String(u.name) != "upgrade_level"):
				continue
			var unique_material := shader_material.duplicate() as ShaderMaterial
			mesh_instance.set_surface_override_material(surface_index, unique_material)
			unique_material.set_shader_parameter("upgrade_level", clampi(level, 0, 9))
			applied = true
	if not applied:
		push_error("UpgradeVisualApplier: no compatible ShaderMaterial with 'upgrade_level' uniform found.")
	return applied
