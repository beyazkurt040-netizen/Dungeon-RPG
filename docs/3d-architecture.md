# 3D Eastern-Fantasy Action RPG — Technical Architecture

> Target: Godot 4.4.1, GDScript, Android-first. Original IP inspired by classic Eastern-fantasy MMORPG atmosphere and progression; no copied Metin2 assets, maps, names, UI, or proprietary content.

## 1. One-page architecture

### Product boundary
Build a polished, offline-first 3D vertical slice before introducing networking. The first playable slice contains one small golden-hour stone village edge, one combat field, one player class, one mob archetype, one loot table, a 3-hit melee combo, three active skills, inventory/equipment, and a configurable blacksmith upgrade. Initial target: stable 30 FPS on a mid-range Android device, with a 60 FPS profile for stronger devices.

### Runtime layers
- **Core** — composition root, game state, typed event bus, save/load, input routing, service interfaces, scene transitions. No gameplay rules.
- **Actors** — player and mob scene composition, locomotion, animation state, targeting and interaction.
- **Combat** — local damage calculation, attack windows/hitboxes, status effects, hit-stop, knockback, floating numbers and pooled VFX.
- **Inventory** — item definitions, grid inventory, equipment slots, stat aggregation, pickups, potions and upgrade service.
- **AI** — finite-state mob controller (Idle/Patrol/Chase/Attack/Return/Dead), aggro, leash, loot roll and spawn points.
- **World** — village/field scenes, lighting profiles, environment, navigation, spawn directors, weather/wind hooks.
- **UI** — event-driven HUD, target frame, skill bar, inventory, equipment, blacksmith and mobile controls.
- **Data** — versioned JSON definitions for items, mobs, skills, loot and difficulty. Runtime resources validate data on load.
- **Presentation** — reusable PBR materials, shaders, animation libraries, audio buses, post-processing and VFX pools.

### Dependency rules
1. Core may be used by every layer; no layer may reach into UI nodes directly.
2. Combat depends on IDamageable and ICombatStatsProvider contracts, not concrete Player/Mob scripts.
3. Inventory exposes IInventoryService and IEquipmentService; UI sends commands and observes events.
4. AI talks to IDamageable, ITargetable and ILootSpawner; it does not know HUD implementation.
5. World owns spawning/navigation/lighting, but actor logic remains inside Actors.
6. Data definitions are immutable at runtime; player-owned mutable state is saved separately.
7. Multiplayer later replaces local service implementations behind interfaces. Never trust client-reported damage, loot, upgrade outcomes or inventory mutations on a future server.

### Scene tree and folder layout
    res://
      project.godot
      scenes/
        bootstrap/Bootstrap.tscn
        world/VillageEdge.tscn
        world/CombatField.tscn
        actors/player/Player.tscn
        actors/mobs/StoneRaider.tscn
        items/WorldPickup.tscn
        ui/HUD.tscn
        ui/InventoryWindow.tscn
        ui/BlacksmithWindow.tscn
      scripts/
        core/{GameRoot,GameState,EventBus,SaveService,SceneRouter}.gd
        core/contracts/{IDamageable,ITargetable,IInventoryService,IEquipmentService}.gd
        actors/player/{PlayerController,ThirdPersonCamera,PlayerCombat,PlayerAnimationDriver}.gd
        actors/mobs/{MobBrain,MobCombat,MobLoot}.gd
        combat/{DamageCalculator,AttackDefinition,Hitbox,StatusEffect}.gd
        combat/vfx/{VFXPool,FloatingDamageText,HitStopService}.gd
        inventory/{InventoryModel,EquipmentModel,ItemInstance,UpgradeService}.gd
        world/{SpawnDirector,WorldInteractor,WindController}.gd
        ui/{HUDPresenter,InventoryPresenter,BlacksmithPresenter}.gd
      data/
        items/{weapons,armor,consumables}.json
        mobs/stone_raider.json
        skills/starter_skills.json
        loot/stone_raider_loot.json
        difficulty.json
      assets/
        characters/ environment/ weapons/ animations/
        materials/ shaders/ audio/ vfx/
      tests/
        unit/ integration/ data_validation/

### Scene composition contracts
- **Player.tscn**: CharacterBody3D root; CollisionShape3D; visual Skeleton3D/mesh placeholder; AnimationTree; SpringArm3D + Camera3D; hand weapon socket; Area3D interaction sensor. Mobile virtual joystick and attack/skill buttons feed the same InputRouter as keyboard/gamepad.
- **Mob.tscn**: CharacterBody3D root; collision; visual rig; AnimationTree; NavigationAgent3D; aggro Area3D; attack Area3D; loot marker. AI state machine owns transitions.
- **World**: StaticBody3D collision for ground/structures, NavigationRegion3D baked for walkable space, DirectionalLight3D + WorldEnvironment, GPUParticles3D wind/embers, ReflectionProbe only where useful.
- **HUD**: HP/SP, skill/potion bar, target health, minimap placeholder and contextual prompts. UI listens to events and never polls actor internals.

### Rendering and performance
Use Forward+ for capable desktop/editor previews and the Mobile renderer for Android after visual parity checks. PBR uses Albedo/Normal/Roughness/Metallic textures; prefer baked lightmaps for village structures, one main shadow-casting sun, restrained real-time lights, fog distance/height approximation on mobile, ACES tonemapping, subtle glow and a single color-grade LUT. SSR/SSIL/volumetric fog are optional quality-tier features, not mandatory mobile defaults. Use LOD, occlusion culling, mesh/material reuse, MultiMesh foliage, compressed textures and pooled particles/numbers. Keep explicit low/medium/high quality profiles.

### Combat feel
Combo input buffers for a short window; each AttackDefinition specifies startup/active/recovery, reach, arc, SP cost, damage multiplier and animation key. Hitboxes are enabled only during active frames. DamageCalculator combines base attack, defense, skill multiplier, level delta and bounded variance; critical chance/multiplier are data-driven. Hit feedback uses short local hit-stop, pooled sparks/slash trail, knockback and readable floating text. Elite resistance can reduce stagger without making hits visually silent.

### Progression and difficulty
Mob difficulty is controlled by authored profiles, not uncontrolled multipliers. Each profile specifies mob count, level range, HP/damage bands, aggro radius, attack cadence, elite chance and loot budget. Normal/Hard/Expert are tuned around expected time-to-kill and incoming damage; difficulty must increase mechanics/pressure, not only HP. Add telemetry counters to test median kill time, potion use and death rate.

### Upgrade prototype
UpgradeService receives an item instance and a versioned UpgradeRule from data. Rule defines success, downgrade, destruction and protection-token outcomes for each +level. Roll is performed only by the service; it emits result events for UI/audio/VFX. The first slice should use forgiving rates and no real-money mechanics.

### Multiplayer seam
LocalDamageService implements IDamageService; LocalInventoryService implements IInventoryService. Later server implementations own authoritative combat, cooldowns, loot RNG, currency and upgrade rolls. Network messages carry commands/intents, not trusted outcomes. No peer-to-peer authority is assumed.

## 2. Vertical-slice implementation order
1. Project/renderer baseline, Bootstrap, service contracts, data validation and test harness.
2. Third-person CharacterBody3D controller, camera collision/lag, mobile input mapping and one greybox field.
3. One mob with patrol/aggro/chase/attack/return/death; NavigationRegion3D and leash behavior.
4. DamageCalculator, combo attack windows, hit-stop, knockback, pooled floating numbers and hit VFX.
5. Loot pickup, grid inventory, equipment slots and derived player stats.
6. Blacksmith +0 to +9 simulation with data-driven outcomes and feedback.
7. HUD, audio mix, environment art, PBR material pass, fog/post-process and Android optimization.
8. Difficulty playtest matrix, save/load migration, Android APK smoke test.

## 3. Definition of done
- Clean import and headless launch with zero script/resource errors.
- Unit tests for damage, combo windows, loot distributions, inventory moves and upgrade probabilities.
- Integration test for spawn → aggro → combat → death → loot → pickup → equip → save/load.
- Android export signed and installable; test cold launch, touch controls, pause/resume and 20-minute session.
- Stable frame pacing on the agreed target device; no claim of device validation until actually tested.

## 4. Explicit asset policy
No invented asset paths are referenced by scripts. The first pass uses primitive greybox meshes/materials created in scenes; imported art is connected only after its exact files exist. Shader hooks are isolated in Presentation and must have a non-shader fallback.
