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
- Market Day: 12 stalls, timer, crowd, festival gear, quests.
- Pickpocket enemy steals gold; companion follower state machine.
- Sound routing through Sound autoload.
