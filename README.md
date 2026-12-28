# A Song of Iron and Ash (Godot 4.8 vertical slice)

A small, original, Game of Thrones-style political fantasy RPG.
It is a vertical slice that proves the whole loop: open world, combat,
sandbox systems (wanted level, coin, shop), story, dialogue, quest log,
inventory, reputation, save/load, HUD, menus and settings.

The story and world are original. There are no copyrighted names, art or
text from Game of Thrones / HBO / GRRM.

## Fetch assets (optional)

The game runs with primitive meshes if models are missing. To use the CC0 models:

```
bash scripts/download_assets.sh
```

## Download

Builds come from GitHub Actions and are published on the v0.4 release page:
https://github.com/ibta2040/goth-rpg-vertical-slice/releases/tag/v0.4

v0.3 fallback (if v0.4 is unavailable):
https://github.com/ibta2040/goth-rpg-vertical-slice/releases/tag/v0.3

Artifacts from the Actions tab (build workflow):
https://github.com/ibta2040/goth-rpg-vertical-slice/actions/workflows/build.yml

How to run:
- Linux: download goth-rpg-linux.zip, unzip, chmod +x game.x86_64, ./game.x86_64
- Windows: download goth-rpg-windows.zip, unzip, run game.exe
- Both: run with --headless --quit to verify exit 0.

## How to play

Goal: solve the main quest chain, choose a side, and claim the Iron Seat.
Start a new game from the main menu (New Game). Move with WASD, talk to
Lord Vane at the castle gate to begin. Use E to interact, Esc to pause.
Fast travel unlocks at the Castle Gate and Docks after you visit them.

## Open it in Godot

1. Install Godot **4.8** (stable).
2. Open the Godot project manager, click "Import", and pick this folder's
   `project.godot`.
3. Press **F5** to run the main scene (`scenes/main_menu.tscn`).

## Controls

| Action | Key / Mouse |
| --- | --- |
| Move | W A S D |
| Run (hold) | Move forward |
| Run (hold) | Move forward |
| Sprint (hold) | Shift |
| Jump | Space |
| Dodge | Ctrl |
| Light attack | Left Mouse |
| Heavy attack | Right Mouse |
| Block | Q |
| Lock-on | T |
| Interact | E |
| Pause menu | Esc |

## What is implemented

- **City district (3D)**: a flat 60x60 m plaza with four buildings, a
  castle gate block, a market stall and a shop trigger. Day/night lighting
  cycles through the sun.
- **Third-person controller**: walk, run, sprint, jump, dodge, mouse look,
  block, lock-on (picks nearest enemy).
- **Combat**: light attack (ray hit), heavy attack, block (reduces damage and
  drains stamina), health and stamina, three enemy types (Guard, Cutthroat,
  Champion) with different health, speed and damage.
- **Sandbox systems**: wanted level 0-5 that rises on crimes and decays over
  time; coin; a shop (sword, potion, food); loot from defeated enemies.
- **Story RPG layer**: an original Great-House conflict (House Vane, House
  Krell, House Morren), a main quest chain with branching dialogue,
  a choice with Lord Vane that sets your path, a dialogue box with choices,
  quest log in the HUD, inventory in `GameManager`, XP/level progression.
- **Houses**: reputation numbers for Vane, Krell, Morren that react to
  choices.
- **Save / load**: JSON save at `user://save.json`; settings at
  `user://settings.cfg`.
- **HUD**: health bar, stamina bar, coin, wanted level, quest tracker.
- **Menus**: main menu, intro text screen, settings (volume, mouse sensitivity),
  pause menu (resume, save, quit).
- **Tests**: headless test runner `tests/test_runner.tscn` (50 checks, all pass).

## What is placeholder

- **Art and models**: primitive meshes by default; optional CC0 GLBs via
  `scripts/download_assets.sh` (game falls back to primitives if missing).
- **Audio**: real CC0 sounds (footstep, sword hit, hit taken, UI click,
  coin pickup, exploration music loop, hoof, night ambient, tavern loop,
  quest complete sting, ending sting) in `assets/audio/`.
- **Mounts / fast travel**: mount toggle at the stable; fast travel unlocks at Castle Gate and Docks. Mount plays a hoof sound.
- **Open world**: one small flat district only.
- **Blender**: Blender could not be installed in the build sandbox, so the
  headless Blender/Python model pipeline is skipped. See "What was skipped".

## What was skipped and why

- **Blender models**: Blender is not installable in this headless sandbox
  (no root/apt access). The project uses Godot primitives. The structure is
  ready to swap in `.glb` files from `assets/models/`.
- **Export build**: Linux and Windows export presets are in
  `export_presets.cfg`; builds go to `build/` (gitignored).

## Roadmap

1. Add Blender headless scripts (`tools/blender/`) and commit `.glb` models.
2. Add Kenney / Quaternius CC0 character and building models.
3. Add CC0 audio: music, footsteps, sword hits, UI clicks.
4. Build more quests (at least 5 main quests + side quests) and more endings.
5. Add mounts and fast travel between the castle gate and the docks.
6. Expand the district: docks, alleys, interiors.
7. Make a Linux + Windows export build.

## Running the checks (commands I ran)

Commands (Godot 4.8, headless, Linux):

```
godot --headless --quit
godot --headless scenes/game.tscn
godot --headless tests/test_runner.tscn
```

The last one prints 50 PASS lines and `=== TESTS DONE: passed=50 failed=0 ===`.
