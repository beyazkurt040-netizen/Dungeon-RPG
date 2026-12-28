# Dungeon RPG — Architecture foundation

This document records the first modular foundation layer. The legacy playable scene remains the runtime entry point while the new systems are validated independently.

## Verified legacy layout

- `scenes/main.tscn` loads `scripts/main.gd`.
- `scripts/main.gd` currently owns menu, input, combat, room spawning, reward flow, drawing and generated audio.
- `scripts/game/progression.gd` owns level, XP, gold, HP and base damage.
- `scripts/game/pixel_art.gd` contains code-drawn sprites.
- Android export is configured in `export_presets.cfg`; workflows are in `.github/workflows/`.

## New modules

- `scripts/data/rank_catalog.gd`: five intentionally asymmetric class identities, resource types, attack/dodge/combo profiles, class-specific evolution branches, mutation cards and Ultra signatures.
- `scripts/systems/rank_system.gd`: rank XP E→D→C→B→A→S→SS→ULTRA→APEX, class-specific draft pools, branch/card selection and mood-sensitive combat metadata.
- `scripts/systems/dungeon_graph.gd`: seeded multi-route graph with main route, treasure, curse, trap, elite, boss preparation and phase-arena nodes; includes connectivity validation.
- `scripts/systems/run_ledger.gd`: run summary counters and JSON save/load primitives.
- `tests/headless_suite.gd`: headless matrix for five classes, full rank progression, mutation selection, run-ledger round trip and 300 deterministic dungeon seeds.

## Integration boundary

These modules are a tested foundation, not yet a claim that every new feature is active in the playable scene. In particular, rank-draft UI, character-specific animation/audio/shader assets, relic/curse runtime triggers, dynamic lighting, enemy telegraphs, boss phase state machine, object pooling and safe-area-aware touch layout still require scene/runtime integration and device profiling. The existing main scene remains the launch scene to protect the currently playable APK.
