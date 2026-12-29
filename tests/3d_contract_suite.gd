extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	assert(ProjectSettings.get_setting("layer_names/3d_physics/layer_1") == "World_Terrain")
	assert(ProjectSettings.get_setting("layer_names/3d_physics/layer_6") == "Loot")
	var item_data := ItemData.new()
	item_data.id = &"test_sword"
	item_data.display_name = "Test Sword"
	item_data.category = ItemData.Category.WEAPON
	item_data.equip_slot = &"weapon"
	item_data.base_atk = 12.0
	var item_instance := ItemInstance.new()
	item_instance.data = item_data
	item_instance.upgrade_level = 9
	assert(item_instance.data.id == &"test_sword")
	assert(item_instance.upgrade_level == 9)
	var mob_data := MobData.new()
	mob_data.id = &"test_mob"
	mob_data.max_hp = 150.0
	assert(mob_data.max_hp == 150.0)
	var skill := SkillData.new()
	skill.id = &"test_skill"
	skill.sp_cost = 20
	assert(skill.sp_cost == 20)
	var shader := load("res://shaders/upgrade_glint.gdshader") as Shader
	assert(shader != null)
	var main_scene := load("res://scenes/3d/main_3d.tscn") as PackedScene
	assert(main_scene != null)
	var instance := main_scene.instantiate()
	root.add_child(instance)
	await process_frame
	assert(instance.get_node_or_null("Player") != null)
	assert(instance.get_node_or_null("World/LootSpawner") != null)
	assert(instance.get_node_or_null("HUD/HPBar") != null)
	print("3D contract tests passed.")
	quit(0)
