# A Song of Iron and Ash (Godot 4.8 vertical slice)

A small, original, Game of Thrones-style political fantasy RPG.
It is a vertical slice that proves the whole loop: open world, combat,
sandbox systems (wanted level, coin, shop), story, dialogue, quest log,
inventory, reputation, save/load, HUD, menus and settings.

The story and world are original. There are no copyrighted names, art or
text from Game of Thrones / HBO / GRRM.

## Open it in Godot

1. Install Godot 4.8 (stable).
2. Open the Godot project manager, click Import, pick this folder's project.godot.
3. Press F5 to run the main scene (scenes/main_menu.tscn).

## Controls

Move: WASD. Run: move forward. Sprint: Shift. Jump: Space. Dodge: Ctrl.
Light attack: Left Mouse. Heavy attack: Right Mouse. Block: Q. Lock-on: T.
Interact: E. Pause: Esc.

## Implemented

- City district 3D: 60x60 plaza, 4 buildings, castle gate, market stall, shop. Day/night lighting.
- Third-person controller: walk, run, sprint, jump, dodge, mouse look, block, lock-on.
- Combat: light/heavy attack, block, health/stamina, 3 enemy types (Guard, Cutthroat, Champion).
- Sandbox: wanted level 0-5 rises on crimes and decays; coin; shop; loot from enemies.
- Story RPG: House Vane/Krell/Morren conflict, main quest chain with branching dialogue, dialogue box with choices, quest log, inventory, XP/level.
- Houses: reputation numbers react to choices.
- Save/load: JSON at user://save.json; settings at user://settings.cfg.
- HUD: health, stamina, coin, wanted, quest tracker.
- Menus: main menu, intro text, settings (volume, sensitivity), pause menu.
- Tests: tests/test_runner.tscn (8 checks, all pass).

## Placeholder

- Art/models: Godot primitive meshes only.
- Audio: none yet (volume bus ready).
- Mounts/fast travel: not in slice.
- Open world: one small district.
- Blender: not installable in build sandbox; pipeline skipped.

## Skipped

- Blender models: no root/apt in sandbox.
- CC0 packs/audio: not bundled to keep repo small.
- Export build: templates not installed.

## Roadmap

1. Blender headless scripts and .glb models.
2. Kenney/Quaternius CC0 models.
3. CC0 audio.
4. More quests and endings.
5. Mounts and fast travel.
6. Expand district.
7. Linux + Windows export.

## Checks run

godot --headless --quit
godot --headless scenes/game.tscn
godot --headless tests/test_runner.tscn

Last prints: 8 PASS lines and === TESTS DONE: passed=8 failed=0 ===.
