# Godot 4.4.1 — 3D ARPG Core Architecture

## Runtime ownership
Autoload order is intentional and acyclic:
1. `EventBus` — signal declarations only; no service references.
2. `CombatService` — owns damage math; emits to EventBus.
3. `InventoryService` — owns inventory/equipment and emits to EventBus.
4. `UpgradeService` — owns upgrade rolls and emits to EventBus.
5. `PoolManager` — generic PackedScene pool; depends on no other singleton.

Services do not preload or call entity scripts. Entities call services; UI listens to signals. This is a one-way dependency graph.

## Scene tree
```
Main3D (Node3D)
├── World (Node3D)
│   ├── WorldEnvironment
│   ├── Sun (DirectionalLight3D)
│   ├── Ground / Terrain / Buildings
│   ├── NavigationRegion3D
│   ├── MobSpawner
│   └── LootSpawner
├── Player (CharacterBody3D, layer 2)
│   ├── CollisionShape3D
│   ├── Visual (MeshInstance3D)
│   ├── PlayerHitbox (Area3D, layer 4, mask 3)
│   └── CameraPivot / SpringArm3D / Camera3D
├── DamagePopupPool (CanvasLayer)
└── HUD (CanvasLayer)
    ├── HP / SP
    ├── SkillAndPotionBar
    ├── TargetPanel
    └── Inventory / Blacksmith windows
```

Mob root is CharacterBody3D (layer 3), with body collision mask World + Player, NavigationAgent3D, and MobHitbox (Area3D, layer 5, mask Player). Loot Area3D uses layer 6 and mask Player.

## Collision matrix (bit values)
| Layer | Name | Typical mask |
|---|---|---|
| 1 | World / Terrain | none |
| 2 | Player | 1 + 3 |
| 3 | Mob | 1 + 2 |
| 4 | Hitbox_Player | 3 |
| 5 | Hitbox_Mob | 2 |
| 6 | Loot | 2 |

Player body: layer 2, mask 1+3. Mob body: layer 3, mask 1+2. Hitboxes are Area3D and do not collide with body physics; they only query their intended target. Loot Area3D only detects Player.

## Data and rendering
ItemData, ItemInstance, MobData, LootEntry and SkillData are Resource classes under `data/`. Keep authored .tres data files alongside their corresponding type. The 3D prototype has no imported production textures yet; assign Albedo, tangent-space Normal, Roughness and Metallic textures to StandardMaterial3D resources when actual assets are added.

Forward+ is configured for desktop. Android uses the Mobile renderer override. ACES tonemapping, restrained glow and warm fog are configured in the prototype environment. Volumetric fog, screen-space reflections and expensive real-time GI should be tier-gated on mobile; use baked lightmaps for static village geometry.

## Navigation
Bake a NavigationMesh in NavigationRegion3D over walkable ground. Set NavigationAgent3D path_desired_distance around 0.5, target_desired_distance around 1.0, and avoidance_enabled=true for crowd scenes. Do not update target_position every frame unless the destination moved materially; stagger mob repaths across frames for 15–20 mobs.

## Migration policy
The old 2D game remains in place while the 3D branch is validated. Move legacy-only files to `_archive_2d/` only after references, tests and release packaging have been migrated. Never delete source assets during this transition.
