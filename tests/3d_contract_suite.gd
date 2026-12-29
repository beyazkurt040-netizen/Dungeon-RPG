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
	var sword := load("res://data/items/iron_sword.tres") as ItemData
	assert(sword != null and sword.id == &"iron_sword")
	var raider_data := load("res://data/mobs/stone_raider.tres") as MobData
	assert(raider_data != null and raider_data.max_hp == 80.0)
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
	assert(instance.get_node_or_null("Player/PlayerHitbox") is Area3D)
	var player_hitbox := instance.get_node("Player/PlayerHitbox") as Area3D
	assert(player_hitbox.collision_layer == 8 and player_hitbox.collision_mask == 4)
	var mob_hitbox := instance.get_node("World/MobSpawner/StoneRaider/MobHitbox") as Area3D
	assert(mob_hitbox.collision_layer == 16 and mob_hitbox.collision_mask == 2)
	assert(root.get_node_or_null("EventBus") != null)
	assert(root.get_node_or_null("CombatService") != null)
	assert(root.get_node_or_null("InventoryService") != null)
	assert(root.get_node_or_null("UpgradeService") != null)
	assert(root.get_node_or_null("PoolManager") != null)
	var inventory_service: Node = root.get_node("InventoryService")
	var upgrade_service: Node = root.get_node("UpgradeService")
	assert(inventory_service.call("add_item", &"iron_sword", 1))
	var inventory_items: Array = inventory_service.get("items")
	var sword_instance := inventory_items[0] as ItemInstance
	assert(sword_instance != null)
	assert(inventory_service.call("equip_item", &"weapon", sword_instance))
	assert(inventory_service.get("total_atk") > 0.0)
	var upgrade_result: Dictionary = upgrade_service.call("try_upgrade", sword_instance)
	assert(upgrade_result.get("success", false) == true)
	assert(upgrade_result.get("visual_updated", false) == true)
	assert(inventory_service.call("add_item", &"healing_potion", 22))
	assert(inventory_service.call("consume_item", &"healing_potion"))
	print("3D contract tests passed.")
	quit(0)
