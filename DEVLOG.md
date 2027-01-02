# Devlog

## Piece 17 - Undercity playable

- Enemy state machines for jailer, rat swarm, sewer brute.
- UndercityWorld spawns 3 jailers, 2 rat swarms, 2 brutes, Warden, Pump Beast.
- Bosses have two phases, telegraphs, trophies and rewards.
- Gear effects: chain damage, lantern light, key ring doors, charm wet gain.
- Wet status ticks in sewers, slows, warns, resets in city.
- Quests use GameManager start/finish, journal hints, 3 endings.
- UndercityState saves to user://undercity.json with version field.

## Piece 18 - Undercity playable place

- Wet slow wired via UndercityWetEffect autoload.
- Fast travel between city door and sewer ladder with fade and label.
- Map markers for rooms, pump room, boss rooms, fast travel, player dot.
- Loot table and two crafting recipes with real effects.
- Combat feel: hit flash, freeze, damage numbers capped.
- New enemies: crossbow jailer, chain brute.
- Difficulty scaling for enemy health, damage, wet gain; shown in HUD.
- Tests extended with 30+ new checks.

## Piece 19 - Market Day event

- Shared map data in scripts/map_data.gd; map drawing reads it.
- Fast travel lock via enemies_near(point, radius).
- Market Day: 12 stalls, timer, crowd, festival quests and gear.
- Pickpocket enemy steals gold; companion follower state machine.
- Sound routing through Sound autoload.

## Piece 20
- Sound routing: combat hit (sword_hit), door open (door_open via auto-hook), pickup (coin_pickup), quest finish (quest_completed) routed. Skipped where no matching Sound call.
- Reputation: scripts/reputation.gd autoload with district scores, save/load, price multiplier, greeting, market quest gate.
- Arena: scripts/arena.gd with 3 waves, rewards, crowd shouts, rest point.
- Quick save: F5 saves, F9 loads current slot with on-screen note, guarded in menus.
- Settings: pause menu music/sound volume and screen-flash toggle, saved and applied.
- Balance: cap 12 live enemies per district (undercity 12, others 8-10), clear enemies beyond 40 units.
- Enemy manager: scripts/enemy_manager.gd.

## Piece 21
Harbour quarter, crime system, companion growth, recent events.

## Piece 22
Harbour world, travel, quest wiring, enemy spawns, guard chase, companion gear, sound hooks.
Sound routed: door_open via auto-hook for Door_Docks and Door_Harbour gates; city_ambient via play_ambience. Skipped: no harbour-specific ambience, crane, warehouse or NPC sounds.

## Piece 23
Siege night, helpers, rewards, barricades, night look, arena tier 2, save load.
Sound routed: battle music skipped because Sound has no matching battle_music stream or play call. Skipped: light, glow and barricade sounds where no matching Sound call.

## Piece 24
Tavern card game, fishing, fish cooking, courier board, crafting tier 2, stats screen.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

## Piece 25
Main quest chain The Missing Ledger, Collector boss, weather, stealth, quest log, end of act summary.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

## Piece 26
Dialogue choices, achievements, save slots, difficulty, minimap, HUD pass.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

## Piece 27
Rivercamp district, quest arc, enemies, boss, gear, companion.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

## Piece 28
House war, act 3 quests, plaza siege, Gate Warden, save migration, audio mixer.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

## Piece 29
Palace district, main quests, Regent boss, endgame, new game plus, accessibility.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

## Piece 30
Open world events, elite enemies, companions, shop restock, journey page, photo mode, balance.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

Balance table:
- easy: player health 150, enemy damage 4, gold reward 15
- normal: player health 100, enemy damage 8, gold reward 25
- hard: player health 70, enemy damage 14, gold reward 40
Max fight time: 180 seconds. Minimum hits to kill: 2.

## Piece 31
Old Mine dungeon, traps, Mine Foreman, loot tables, controller support, strings, performance.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

Performance:
- Busy plaza fight frame time budget: 16.7 ms (60 FPS).
- Active enemy cap in plaza: 8.
- Projectiles reused from a pool of 16.

## Piece 32
Prison and sewers district, six prison rooms, three sewer tunnels,
two grates and a lever, four main and four side quests, trustee
and crawler enemies with elites, Turnkey boss, escape heat.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

## Piece 33
Kiln quarter, five rooms, travel door, four main and three side quests,
Ash Hound and Kiln Smith enemies with elites, Kilnmaster Vul three-phase boss,
crafting tier 3 with coal recipes and kiln vendor stock, Burn status.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

## Piece 34
Lantern Row, six streets, travel doors, market day festival, four main
and four side quests, Lamp Thief and Row Enforcer enemies with elites,
Lantern Broker three-phase boss, guild contracts, Blinded status.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

## Piece 35
Estate upgrades, night siege, espionage, two companions, faction endgame,
Pale Envoy boss, horse travel, five achievements.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

## Piece 36
Salt Steps pass, snow weather, duels, quests, Frost Ram and Pass Raider,
Summit Warden, tournament, Chilled status, accessibility options.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

## Piece 37
Ashen Foothills district, ash weather, bounty board tier 2, Ashen arc,
Ash Wraith and Cinder Hound, Ashen Matriarch, Scorched status, finisher,
dodge stamina cost, crafting tier 4, quest tracker, fast travel menu,
autosave, controller remap.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

## Piece 38
Glass Harbour district, storm weather, skiff sea travel, Glass Harbour arc,
Glass Archer and Drowned Sailor, Lighthouse Keeper, Soaked status,
five-floor lighthouse dungeon, companion command wheel, trophy room,
bestiary, stats play time.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

## Piece 39
Sunken Abbey district, low tide gate, Last Claim finale arc, three new
endings, Tide Knight and Siren, Abbot of Tides, companion finale,
run summary, NG+ bonus, Hard+ difficulty, level balance, district enemy
caps, load time cuts, clean audio shutdown.
Sound routed: no new Sound calls added; skipped where no matching stream or call.

## Piece 40
Performance modes low, medium and high, saved and applied on load, changing
enemy caps, shadow quality, draw distance and particle count. Pause and save
menu flow with slot loading and overwrite confirm. First-time tutorial with
seven steps that runs once per save. Compass strip with tracked quest marker
and north. Trade and barter with 60 percent sell back, smith and tavern keeper
barter checks and a saved daily restock timer. Weather and time effect pass:
rain darkens the sky and slows enemies, fog shortens sight, snow slows movement,
storm adds lightning flashes. Reverse district travel links added, headless
audio playback skipped, quest and travel sweep tests added.
Sound routed: playback is skipped in headless runs to avoid leaked streams.

## Piece 41
Noble Quarter district (12 buildings, three entrances, Glass Harbour and Sunken
Abbey travel, paid carriage), Market Day festival (day timer, 20 stalls, four
games, saved state), House War act (5 main and 5 side quests, two rival houses,
standing prices, new ending line), Duelist, Poisoner and Herald with elites,
Master of Coin four-phase boss with unique drop, companion ability and
three-tier gear slot upgrades, journal acts, map marker, district travel icons
(v3.4).
Sound routed: gate travel uses the existing door sound path; no new streams.

## Piece 42
Wired Piece 41 into the running game with autoloads and live scene hooks.
Noble Quarter travel from Glass Harbour and Sunken Abbey, map travel buttons
and map carriage. Duelist, Poisoner and Herald spawn table; Master of Coin in
the boss rotation with the counting house arena reachable from the map.
Pause menu companion screen (new ability, three relic tiers, gold purchase,
saved), journal from pause menu and J, map from pause menu and M with district
icons, festival banner in HUD on market days. New Prison and Sewers district:
10 code-built rooms, two entrances, travel from Noble Quarter and Undercity,
locked gate opened by sewer gate key. Gaoler and Sewer Swarm enemies with
elite variants, and Tunnel Warden mini boss in the cistern arena. Audio and UI
pass: district music hooks, menu click and open sounds, tooltips on every new
button. Added tests/test_piece42.gd (113 checks), runner scene, workflow step
and docs (v3.5).

## Piece 43
White Keep district (9 rooms, Noble Quarter and prison gate entrances, keep
pass locked door, court music hook and fog weather), court decrees (three
weekly choices with visible numbers, journal line, two consequence lines,
saved state and old-save defaults), White Keep quests (4 main and 3 side, one
two-outcome main quest), Court Swordsman and Whisperer enemies with elites,
Court Herald in the boss rotation, three-phase Lord Protector boss with the
unique Protector's Crest drop, and the Scribe companion (recruit quest Ink and
Ledger, Ink Ward ability, two growth levels, low and high loyalty banter in
all 9 rooms). Two-way travel links added from the Noble Quarter and prison
gate; fast travel routes made symmetric; all headless suites 32 to 43 pass
with zero warnings. Fixed the existing music loop asset and warning sources.
Added tests/test_piece43.gd (110 checks), runner scene, workflow Run and
Upload steps, README, STORY and export version 3.6.
Sound routed: White Keep court music hook uses the existing Sound routing; no
new streams added.

## Piece 44
The Grey Fens swamp district wired into the game: 12 code-built rooms, travel
links from the Glass Harbour and the Rivercamp in both directions, map and
fast travel routes, a fen token gate, green water, mire mist weather and the
fen mire music hook. Bog Skulker, Reed Stalker and Fen Witch enemies with
elites and a 12-room spawn table. The Mire Sovereign boss with three phases,
three telegraphs and the unique Sovereign's Reed drop joins the boss rotation.
The Grey Fens arc has four main and three side quests, with two outcomes for
The Mire Pact. Fen Guide is the fifth companion route: recruit quest, Reed
Step dash with saved cooldown, two growth levels, and low and high loyalty
banter in all 12 rooms. Crafting tier 5 adds three fen recipes, a restocking
fen vendor and a purchasable fen token; a loot table covers all three enemies
with token drop chances. Save version 3 migrates old saves with safe defaults
for every new field. All headless suites 32 to 44 pass with zero warnings.
Added tests/test_piece44.gd (246 checks), runner scene, workflow Run and
Upload steps, README, STORY and export version 3.7.
Sound routed: Grey Fens mire music hook uses the existing Sound routing; no
new streams added.
