# Devlog

## Current state (vertical slice)

Working Godot 4.8 project. 3D district (plaza, 4 buildings, castle gate,
market stall, shop). Third-person controller (walk/run/sprint/jump/dodge/
mouse look/block/lock-on). Combat with light/heavy/block, health/stamina,
3 enemy types. Wanted level 0-5 with decay. Coin, shop (sword/potion/food),
loot on kill. Story: Houses Vane/Krell/Morren, main quest chain with
branching dialogue, dialogue box with choices, quest log, inventory, XP/level.
Reputation for 3 houses. Save/load (JSON). HUD. Main menu, intro, settings,
pause menu. Headless test suite: 8 checks, all pass.

## Next steps

- Replace primitive meshes with CC0 .glb models (Kenney/Quaternius/Poly Haven).
- Add CC0 audio and wire buses.
- Expand story to 5 main quests, 3 side quests, 2 endings.
- Add fast travel between castle gate and docks; expand district (dock, alley, interior).
- Grow headless tests for new systems.

## Turn 2 update
- Replaced primitive player/enemy meshes with CC0 Kenney GLBs (character-human.glb, character-orc.glb).
- Added CC0 audio (generated WAVs): music_loop, footstep, sword_hit, hit_taken, ui_click, coin_pickup. Wired through Master/Music/SFX buses; volume setting applies to all.
- Expanded story: 5 main quests, 3 side quests, 4 ending beats. Updated STORY.md.
- Added fast travel between castle gate and docks; expanded district with dock area, alley, interior.
- Grew tests to 12 (audio buses, endings, quest progression, fast travel nodes). All pass.
- Audio assets are generated placeholders (CC0, original). Real CC0 packs can replace them.
- Binary GLBs are in workspace; download script at scripts/download_assets.sh. Repo keeps source small.
