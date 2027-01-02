# A Song of Iron and Ash (Godot 4.8 vertical slice)

A small, original, Game of Thrones-style political fantasy RPG vertical slice.

## Fetch assets (optional)

The game runs with primitive meshes if models are missing. To use the CC0 models:

```
bash scripts/download_assets.sh
```

## Download

Builds come from GitHub Actions and are published on the release page.

How to run:
- Linux: download goth-rpg-linux.zip, unzip, chmod +x game.x86_64, ./game.x86_64
- Windows: download goth-rpg-windows.zip, unzip, run game.exe

## How to play

Goal: solve the main quest chain, choose a side, and claim the Iron Seat.
Start a new game from the main menu. Move with WASD, talk to
Lord Vane at the castle gate to begin. Use E to interact, Esc to pause.

## Controls

| Action | Key |
| --- | --- |
| Move | W A S D |
| Sprint | Shift |
| Jump | Space |
| Dodge | Ctrl |
| Light attack | Left mouse |
| Heavy attack | Right mouse |
| Block | Q |
| Lock on | T |
| Interact / talk / shop | E |
| Journal | J |
| Map | M |
| Pause and save menu | Esc |
| Quick save | F5 |
| Quick load | F9 |
| Market Day festival games | G |
| Noble Quarter carriage | C |
| Open companion upgrades | Pause menu > Companions |
| Open journal | Pause menu > Journal or J |
| Open map | Pause menu > Map or M |
| Map travel and routes | Click a district icon or route button |
| Carriage from the map | Click a carriage button (15 gold) |
| Open the sewer gate | Use the sewer gate key at the locked gate |
| Open the court decree panel | Click the Court Decree button in the HUD |
| Enter the White Keep | Use the White Keep gate from the Noble Quarter or the prison gate |
| Open the White Keep gate | Use the keep pass at the locked keep door |
| Recruit the Scribe | Talk to the Scribe in the White Keep |

## Undercity (v0.9)

Prison and sewers district below the city. It adds 4 main and 4 side
quests, 3 jailers, 2 rat swarms, 2 sewer brutes, the Prison Warden and
Pump Beast bosses, gear (chain weapon, lantern, key ring, sewer charm),
traps, wet status, and 3 endings for the prison choice.

## Undercity (v1.0)

Piece 18 adds wet slow wiring, fast travel between the city door and
sewer ladder, map markers, loot and crafting recipes, combat feel
(hit flash, freeze, damage numbers), two new enemies (crossbow jailer,
chain brute), difficulty scaling, and an undercity HUD.

Piece 19 turns Market Day into a real event: shared map data, fast travel
enemy lock, 10+ market stalls, festival timer and crowd, festival quests
and gear, a pickpocket enemy, a companion follower, and sound routing.

## Piece 21
Harbour quarter, crime system, companion growth, recent events.

## Piece 22
Harbour world, travel, quest wiring, enemy spawns, guard chase, companion gear,
sound hooks.

## Piece 23
Siege night, helpers, rewards, barricades, night look, arena tier 2, save load.

## Piece 24
Tavern card game, fishing, fish cooking, courier board, crafting tier 2,
stats screen.

## Piece 25
Main quest chain The Missing Ledger, Collector boss, weather, stealth,
quest log, end of act summary.

## Piece 26
Dialogue choices, achievements, save slots, difficulty, minimap, HUD pass.

## Piece 27
Rivercamp district, quest arc, enemies, boss, gear, companion (v2.0).

## Piece 28
House war, act 3 quests, plaza siege, Gate Warden, save migration, audio mixer (v2.1).

## Piece 29
Palace district, main quests, Regent boss, endgame, new game plus, accessibility (v2.2).

## Piece 30
Open world events, elite enemies, companions, shop restock, journey page, photo mode, balance (v2.3).

## Piece 31
Old Mine dungeon, traps, Mine Foreman, loot tables, controller support, strings, performance (v2.4).

## Piece 32
Prison and sewers district, visiting day and escape quests, side quests,
prison trustee and sewer crawler enemies, Turnkey boss, escape heat (v2.5).

## Piece 33
Kiln quarter below the city plaza, five rooms, four main and three side quests,
Ash Hound and Kiln Smith enemies with elites, Kilnmaster Vul boss, crafting
tier 3 with coal recipes and a kiln vendor, Burn status (v2.6).

## Piece 34
Lantern Row, merchant and festival quarter, six streets, four main and four side
quests, Lamp Thief and Row Enforcer enemies with elites, Lantern Broker boss,
market day festival, guild contracts, Blinded status (v2.7).

## Piece 35
Estate upgrades, night siege event, espionage, two companions, faction endgame,
Pale Envoy boss, horse travel, five achievements (v2.8).

## Piece 40
Performance modes (low, medium, high), pause and save menu flow with overwrite
confirm, first-time tutorial, quest compass strip, shop trade and barter with
daily restock timer, weather and time effect pass, travel link checks, quest
sweep tests (v3.3).

## Piece 41
Noble Quarter district with 12 buildings, three entrances, Glass Harbour and
Sunken Abbey travel and a paid carriage. Market Day festival with a day timer,
20 stalls, four games and saved state. House War act with five main and five
side quests, two rival houses, standing prices and a new ending line. Duelist,
Poisoner and Herald enemies with elites. Master of Coin four-phase boss with a
unique drop. Companion upgrades: new ability and three-tier gear slot each.
Journal acts, map quest marker and district travel icons (v3.4).

## Open it in Godot

1. Install Godot 4.8 (stable).
2. Import this folder's project.godot.
3. Press F5 to run scenes/main_menu.tscn.

## Tests

Headless tests: tests/test_runner.tscn, tests/test_undercity_runner.tscn,
tests/test_piece19_runner.tscn, tests/test_piece20_runner.tscn,
tests/test_piece21_runner.tscn, tests/test_piece22_runner.tscn,
tests/test_piece23_runner.tscn, tests/test_piece24_runner.tscn, tests/test_piece25_runner.tscn,
tests/test_piece26_runner.tscn,
tests/test_piece27_runner.tscn,
tests/test_piece28_runner.tscn,
tests/test_piece29_runner.tscn,
tests/test_piece30_runner.tscn,
tests/test_piece31_runner.tscn,
tests/test_piece32_runner.tscn,
tests/test_piece33_runner.tscn,
tests/test_piece34_runner.tscn, tests/test_piece35_runner.tscn,
tests/test_piece36_runner.tscn, tests/test_piece37_runner.tscn,
tests/test_piece38_runner.tscn, tests/test_piece39_runner.tscn,
tests/test_piece40_runner.tscn, tests/test_piece41_runner.tscn,
tests/test_piece42_runner.tscn, tests/test_piece43_runner.tscn,
tests/test_piece44_runner.tscn.

## Piece 42

Noble Quarter wiring into the running game: new modules registered as autoloads,
travel to the Noble Quarter from the Glass Harbour and the Sunken Abbey, map
travel buttons, and carriage travel from the map. Duelist, Poisoner and Herald
spawn in the quarter, and the Master of Coin joins the boss rotation with the
counting house arena reachable from the map.

The pause menu now has Companion, Journal and Map buttons. The companion screen
lists the new ability and three relic tiers, buys them with gold and saves them.
The journal opens from the pause menu or J, the map opens from the pause menu
or M with district icons and travel buttons, and a festival banner shows in the
HUD on market days.

Prison and Sewers district: 10 code-built rooms (cell block, yard, warden's
office, kitchens, drain mouth, three sewer tunnels, cistern, sluice gate), two
entrances, travel from the Noble Quarter and the Undercity, and a locked gate
that opens with the sewer gate key. New enemies: Gaoler (slow, heavy chain
swing) and Sewer Swarm (weak rats that split once), each with an elite variant.
The Tunnel Warden mini boss guards its arena in the cistern and drops the key.

Audio and UI pass: district music hooks, menu click and open sounds, and
tooltips on every new button. Tests: tests/test_piece42.gd (113 checks).

## Piece 43

White Keep district: 9 code-built rooms (Great Gate, Long Hall, Council
Chamber, Kitchens, Courtyard, Royal Library, Solar, Servant Stair, Throne
Room), two entrances from the Noble Quarter and the prison gate, a locked
keep door that opens with the keep pass, and the White Keep court music
hook with fog weather in the district.

Court decrees: three weekly choices (Tax Cut, Grain Store, Road Levy) with
visible numbers and effects on gold income, district prices and travel
speed. The journal shows the current decree, and two later consequence
lines appear in the world and the decree panel. Old saves default cleanly.

White Keep quests: 4 main and 3 side quests, including one main quest
(Weighing the Court) with two outcomes. New enemies are the Court Swordsman
and the Whisperer, each with an elite variant. The Court Herald joins the
boss rotation, and the Lord Protector waits in the Throne Room arena with
three phases and the unique Protector's Crest drop.

The Scribe companion joins through the quest "Ink and Ledger", grants
the Ink Ward ability, gains two growth levels, and has low and high
loyalty banter in all 9 rooms. Travel links now include White Keep from
the Noble Quarter and the prison gate in both directions. Tests:
tests/test_piece43.gd (110 checks). Version 3.6.

## Piece 44

The Grey Fens open as a swamp district beside the Glass Harbour and the
Rivercamp: 12 code-built rooms, travel links from both neighbours, a
locked fen gate opened by the fen token, green water, mire mist weather
and the fen mire music hook. Reed routes cross the marsh in the map and
fast travel menus. Bog Skulker, Reed Stalker and Fen Witch enemies spawn
across the rooms with elite variants. The Mire Sovereign waits in the
Mire Throne arena with three phases, three telegraphs and the unique
Sovereign's Reed drop, and joins the boss rotation.

The Grey Fens arc adds four main and three side quests, including The
Mire Pact with two outcomes (spare the fen witch or break the hex).
The Fen Guide becomes the fifth companion route: recruit quest, the
Reed Step short dash with a saved cooldown, two growth levels, and low
and high loyalty banter in all 12 fen rooms. Crafting tier 5 adds three
recipes that use fen drops, a fen vendor with restock and a purchasable
fen token. A loot table covers all three enemies with a fen token drop
chance. Save version 3 migrates old saves with safe defaults for every
new field. Tests: tests/test_piece44.gd (246 checks). Version 3.7.
