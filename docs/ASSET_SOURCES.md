# External asset sources and license ledger

This file records candidate production assets for the Dungeon-RPG visual and audio pass. Assets must be downloaded from their original creator pages, copied into the project, and kept with their original license/readme files. Do not hotlink remote assets at runtime.

## Visual assets

- **Stonecrypt Free — Dungeon Tileset 16x16** by callmenath
  - Source: https://callmenath.itch.io/stonecrypt-free
  - License: CC0 1.0; attribution optional.
  - Intended use: replace the placeholder floor/wall geometry with a Godot 4 TileSet, including terrain autotiling, collision, torch and door animation.
  - Import target: `res://assets/external/stonecrypt/`
- **UI Pack — Adventure** by Kenney
  - Source: https://getassetpack.com/asset/oga-ui-pack-adventure
  - License: CC0; verify the included source archive/readme on import.
  - Intended use: consistent panels, button states, sliders and HUD components.
  - Import target: `res://assets/external/kenney_ui_adventure/`

## Audio assets

- **Dark Cavern Ambient** by Paul Wortmann
  - Source: https://getassetpack.com/asset/oga-dark-cavern-ambient
  - License: CC0 1.0.
  - Intended use: low-volume dungeon ambience layer.
  - Import target: `res://assets/audio/ambience/`
- **DAYDREAM OF A DEITY** by Fablefly Music
  - Source: https://fablefly-music.itch.io/daydream-of-a-deity
  - License: CC BY 4.0; credit Fablefly Music.
  - Intended use: boss encounter music, with a separate volume control.
  - Import target: `res://assets/audio/music/`
- **Dark Dungeon Ambience — Dungeon.exe** by juanjo_sound
  - Source: https://juanjosound.itch.io/dungeonexe-4-free-tracks
  - The creator explicitly permits use in video games; credit is appreciated. Do not redistribute the audio as a standalone pack.
  - Intended use: exploration ambience alternative.
  - Import target: `res://assets/audio/ambience/`

## Integration rules

1. Keep music and ambience on separate audio buses/players so their volume can be adjusted independently.
2. Start menu/exploration/boss music only after the first frame has rendered; never block the title screen while audio loads.
3. Prefer OGG for Android package size; keep WAV only for short effects where appropriate.
4. Include creator, original URL and exact license in the shipped credits screen/README.
5. No asset is considered integrated until its file exists in the repository and the Android export confirms it was packaged.
