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
