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

## v0.4 audio update (procedural sound)
- Added Sound autoload (scripts/audio.gd): builds 10 sounds in code as 16-bit mono AudioStreamWAV at 22050 Hz. No binary audio files added.
- Sounds: city_ambient and night_wind (2 s loops), footstep (0.06 s), sword_hit, sword_block, ui_click, quest_accepted, quest_completed, coin_pickup, door_open.
- Sound has one ambience player and a 3-player one-shot pool; play(name) reuses the oldest player when all 3 are busy. set_night(bool) switches day/night ambience.
- Hooks: footstep on player walking, sword_hit/sword_block in combat, ui_click on menu buttons, quest_accepted/quest_completed on quest changes, coin_pickup on money gain, door_open on entering buildings, set_night(true/false) on night/day.
- Deleted 5 orphan .wav.import files under GoT_RPG/assets/audio.
- Tests: 53 PASS 0 FAIL. Version stays v0.4.

## v0.4 update (piece 12b: market and temple quarter)
- Added market_temple quarter: 9 buildings with collision, 4 enterable with interiors, one gate and one bridge, all walkable both ways. World bounds expanded for the new quarter.
- Added FT_Temple fast travel point once the player reaches the quarter, plus a fast travel board and a Market Temple entry on the map panel.
- Added 3 new main quests and 4 new side quests using all 36 named characters, each with a start line, an objective and a finish line.
- Added 2 new endings (temple_bless, temple_claim) that depend on temple quests and altar choices. The 4 earlier endings still resolve when no temple choice is made.
- Deleted leftover binary GoT_RPG/assets/audio/sword_block.wav.
- Tests: 58 PASS 0 FAIL. Version stays v0.4.

## v0.6 update (piece 13: richer combat and quest flow)
- Added Shieldbearer (guard breaks on heavy/parry) and Poisoner (DoT cleared by dodge) enemy types.
- Added Temple Warden boss: two phases, telegraphed attacks, trophy drop and unique reward.
- Added quest journal (key J) listing active/finished quests with next-step hints.
- Added difficulty option (Story/Normal/Hard) scaling enemy damage and health; saved with profile.
- Spawned new enemies in market_temple district and two bounties.
- Tests: 72 PASS 0 FAIL. Version bumped to v0.6.

## v0.5 update (piece 12c: save migration, soft-lock fixes, art fallback)
- Bumped save_version to 2 and game_version to v0.5.
- Old saves (save_version 1 or missing) load with safe defaults for district, quest list, endings, and audio settings; migration runs once.
- Corrupt or unreadable saves show a clear message and start a new game instead of crashing.
- Quest guards: no quest starts twice; item-required quests cannot finish without the item.
- Interiors are escapable (front-wall gaps plus corrected door toggle logic) and fast-travel points remain reachable.
- GLB loaders check file size before loading; zero-byte placeholders removed and empty model references dropped from player/enemy scenes, so primitives are used silently.
- Tests: 64 PASS 0 FAIL.

## v0.7 update (piece 14: noble quarter and house war act)
- Added noble_quarter district: 10 buildings, 4 enterable, bell tower landmark, gate link and bridge, FT_Noble fast travel, map entry.
- Added house war act: 4 main quests and 4 side quests, new noble endings, keeping earlier endings.
- Added House Guard and Duelist enemies; spawn in noble quarter and 2 bounties.
- Added manor boss (Master of Coin): two phases, telegraphs, trophy and unique reward.
- Added crafting system with 6 recipes at the smith.
- Added companion draw-attention ability with HUD hint and cooldown.
- Old saves migrate to v0.7 with clear message on failure; difficulty scaling applies in new district.
- Tests: 82. Version bumped to v0.7.
