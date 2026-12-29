# 3D Prototype — Scene Integration & Test Checklist

## Collision layers (Project Settings → Layer Names → 3D Physics)
| Bit | Name | Used by |
|---|---|---|
| 1 | World | Ground, static level geometry, walls |
| 2 | Player | Player CharacterBody3D and player pickup detection |
| 3 | Mob | Mob CharacterBody3D |
| 4 | Interaction | Loot Area3D and future NPC/interactable areas |

Masks:
- Player: World + Mob (1 + 4).
- Mob: World + Player (1 + 2).
- World: no mask required for static ground.
- Loot Area3D: Player (2).
- Camera SpringArm3D: World + Mob (1 + 4).

## Scene setup
1. Open `scenes/3d/main_3d.tscn`; this is a separate 3D entry scene. The existing 2D `scenes/main.tscn` and project default startup remain unchanged.
2. Main3D owns World, Player, MobSpawner, CombatService, InventoryService, UpgradeService, GameServices, DamagePopupPool and HUD.
3. Player root is CharacterBody3D with collision layer 2 and mask 1|4. Keep the capsule collision centered on the root; visual mesh is offset upward.
4. CameraPivot → SpringArm3D → Camera3D. Spring arm collides with world and mob layers.
5. Mob scene root is CharacterBody3D, layer 4, mask 1|2, with NavigationAgent3D child. Bake a NavigationRegion3D mesh over walkable terrain for navmesh pathing. Without a baked navmesh the AI deliberately falls back to direct steering.
6. Ground is StaticBody3D on layer 1. Add collision shapes to every blocking building/rock; decorative meshes alone do not block movement.
7. HUD and DamagePopupPool are CanvasLayer nodes. Assign the active Camera3D to the popup pool.

## Input actions
The controller registers keyboard defaults if missing: WASD for movement and Space for attack. For Android, add a virtual joystick and attack button to HUD and route their pressed/vector values into the same InputMap actions; do not create a second movement implementation.

## PBR material recipe
Create a StandardMaterial3D per material family:
- Albedo: base color/albedo texture, sRGB import.
- Normal: tangent-space normal map, enable normal mapping and keep strength conservative.
- Roughness: grayscale texture; stone 0.75–0.95, worn leather 0.55–0.8, polished metal 0.2–0.4.
- Metallic: 0.0 for stone/wood/leather, 0.7–1.0 for metal.
- Enable triplanar only for suitable tiling world materials; use UVs for character equipment.
- Prefer baked lighting for static village architecture. Keep one primary shadow-casting sun and limit dynamic point lights on mobile.

## Environment profile
The prototype WorldEnvironment uses ACES tonemapping, restrained glow and distance fog with a warm fog color. For production:
- Golden-hour DirectionalLight3D: warm color, energy around 1.0–1.4, shadows enabled.
- Glow: low intensity; keep UI and combat silhouettes readable.
- Fog: tune density against the actual level scale; avoid hiding enemies.
- Volumetric fog, screen-space reflections and expensive GI are high-tier-only. Use baked lightmaps and ordinary fog on Android low/medium presets.
- Keep a neutral material preview scene to prevent over-warming all albedo textures.

## Upgrade shader
`assets/shaders/upgrade_glow.gdshader` exposes `upgrade_level` (0–9), `glow_color`, `emission_strength`, `fresnel_power` and `pulse_speed`. Assign it as a ShaderMaterial to the equipped mesh material override. UpgradeSystem updates the shader parameter through its configured MeshInstance3D path. Level 0 has no level glow; +9 has the strongest Fresnel/Emission rim.

## Signal wiring and expected tests
| Source | Signal / call | Receiver | Expected result |
|---|---|---|---|
| PlayerController3D | `health_changed` | HUD presenter | HP display follows damage |
| PlayerController3D | `attack_started` | Animation/VFX presenter | Combo index 1→2→3 then loops |
| PlayerController3D | `hit_confirmed` | DamagePopupPool / hit VFX | Floating number and impact feedback |
| CombatService3D | `damage_applied` | Combat log / popup presenter | Applied damage and critical flag emitted |
| MobAI3D | `health_changed` | Target HUD | Mob HP updates |
| MobAI3D | `died` | Quest/loot telemetry | Death and loot id reported |
| InventoryService3D | `inventory_changed` | Inventory presenter | Stack count and grid refresh |
| InventoryService3D | `equipment_changed` | Character stats / equipment UI | Slot changes update derived stats |
| UpgradeSystem3D | `upgrade_resolved` | Blacksmith UI/audio/VFX | Result text and +level glow update |

### Smoke-test checklist
- [ ] Open and run `scenes/3d/main_3d.tscn` directly; player capsule, floor, camera and mob appear.
- [ ] WASD moves relative to camera; Space performs a 3-step combo.
- [ ] Mob acquires player inside aggro radius, attacks at close range, and stops chasing beyond leash distance.
- [ ] Hits reduce mob HP, apply knockback and spawn a pickup on defeat.
- [ ] Player walks over pickup; item enters InventoryService3D.
- [ ] Upgrade test Resource has an integer `upgrade_level` property; +0…+9 updates ShaderMaterial parameter.
- [ ] Test low/medium/high rendering profiles and Android touch input on device.

## Known prototype limits
The included scene uses capsule placeholders, not final character art. The HUD is a wiring placeholder, not a complete inventory interface. The first mob uses direct steering until a NavigationRegion3D bake is supplied. No actual Android touch controls or device performance claim is included yet. Loot currently uses the mob's configured loot_id as a single pickup; weighted multi-item loot tables are a later data pass.
