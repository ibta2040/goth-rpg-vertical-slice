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

## Turn 3 update
- Real CC0 audio already in place (Kenney impact sounds + ambient loop), mono 22050 WAV, ~400 KB total.
- Asset fallback: game runs with primitives if models missing; verified with emptied assets folder (no errors, 15 tests pass).
- Interiors: real walls, door triggers, collision via StaticBody3D; 3 interiors incl. upper floor; visual floor + y-clamp (no physics re-entrancy).
- Saving: round-trip test covers fast-travel unlocks, quest stage, completed side quests, reputation, coin, wanted level, ending flags (15 tests pass).
- Export: installed Godot 4.8 templates; Linux (73 MB) and Windows (100 MB) builds succeed; binaries gitignored; docs/BUILD.md written.
- Tests: 15 PASS 0 FAIL.

## Turn 4 update
- Second district: bridge/gate, second street, keep/temple landmark visible; 3 more enterable buildings with collision.
- Main quests raised to 8 (Q1..Q8), side quests to 6, endings 4 (vane/krell/morren/kael) chosen by flags.
- New enemy types: Skirmisher (fast/weak), Armored (slow/tanky), Ranged (distance attacks).
- Combat feel: attack wind-up, stagger on hit, dodge i-frames, enemy flees at low health, damage numbers + health bars.
- Tests: 19 PASS 0 FAIL. Release v0.1 created; binaries not attached (no staging token) - see docs/BUILD.md.

## v0.5 update
- Audio pass: wired CC0 audio for ambient, footsteps, sword hit/block, UI clicks, quest accepted/completed, coin pickup, door open, district music loops.
- New district: market-and-temple quarter (9 enterable buildings, temple landmark, fast travel unlock).
- Content: 3 new main quests, 4 new side quests, 2 new endings (temple_bless, temple_claim).
- Save migration: old saves load and migrate to save_version 2.
- Tests: 60 PASS 0 FAIL.
- Audio files added in this pass (city_ambient, night_wind, sword_block, quest_accepted, door_open) are generated placeholder WAVs (Python wave, simple tones/noise); replace with CC0 packs later.

## v0.4 audio update (procedural sound)
- Added Sound autoload script (scripts/audio.gd): 10 sounds built in code as AudioStreamWAV (16-bit mono, 22050 Hz), 3-player one-shot pool, day/night ambience switch.
- Deleted 5 orphan .wav.import files in assets/audio.
- Tests: 53 PASS 0 FAIL. Version stays v0.4.
