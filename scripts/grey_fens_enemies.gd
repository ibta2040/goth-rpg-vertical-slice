extends Node
## Piece 44 Grey Fens enemies: three swamp foes, elite variants, a spawn table
## for all 12 rooms and the Fen Witch's ranged slow hex.

const ENEMY_IDS: Array = ["bog_skulker", "reed_stalker", "fen_witch"]
const NAMES: Dictionary = {
	"bog_skulker": "Bog Skulker",
	"reed_stalker": "Reed Stalker",
	"fen_witch": "Fen Witch",
}
const STATS: Dictionary = {
	"bog_skulker": {"health": 85.0, "damage": 12.0, "speed": 2.6, "range": 1.6, "type_id": 31},
	"reed_stalker": {"health": 65.0, "damage": 10.0, "speed": 3.8, "range": 2.0, "type_id": 32},
	"fen_witch": {"health": 70.0, "damage": 9.0, "speed": 2.0, "range": 8.0, "type_id": 33},
}
const ELITES: Dictionary = {
	"bog_skulker": {"modifier": "cursed", "sign": "bog glow", "health_mult": 1.5, "damage_mult": 1.25},
	"reed_stalker": {"modifier": "swift", "sign": "reed blur", "health_mult": 1.4, "damage_mult": 1.2},
	"fen_witch": {"modifier": "cursed", "sign": "green mist", "health_mult": 1.5, "damage_mult": 1.2},
}
const SPAWN_TABLE: Dictionary = {
	"fens_path": ["bog_skulker", "reed_stalker"],
	"reed_maze": ["reed_stalker", "reed_stalker", "fen_witch"],
	"sunken_shrine": ["bog_skulker", "fen_witch"],
	"mud_hut_village": ["bog_skulker", "reed_stalker"],
	"leech_pool": ["bog_skulker", "bog_skulker"],
	"stilt_walk": ["reed_stalker", "fen_witch"],
	"drowned_chapel": ["fen_witch", "bog_skulker"],
	"witch_hollow": ["fen_witch", "fen_witch", "reed_stalker"],
	"bog_heart": ["bog_skulker", "reed_stalker", "fen_witch"],
	"ferry_landing": ["bog_skulker"],
	"old_sluice": ["bog_skulker", "reed_stalker"],
	"mire_throne": ["fen_witch", "bog_skulker"],
}
const WITCH_RANGE: float = 8.0
const HEX_SLOW: float = 0.55
const HEX_DURATION: float = 3.0
const SPAWN_ORIGIN: Vector3 = Vector3(262.0, 1.0, 24.0)

var attached_games: Dictionary = {}

func attach(game: Node) -> void:
	if game == null or attached_games.has(game.get_instance_id()):
		return
	attached_games[game.get_instance_id()] = true
	var idx: int = 0
	for id in ENEMY_IDS:
		_make_spawn(game, "FenSpawn_" + str(id), str(id), false, idx)
		_make_spawn(game, "FenElite_" + str(id), str(id), true, idx + 3)
		idx += 1

func _make_spawn(game: Node, node_name: String, id: String, elite: bool, idx: int) -> void:
	if game.has_node(node_name):
		return
	var marker := Node3D.new()
	marker.name = node_name
	marker.position = SPAWN_ORIGIN + Vector3(float(idx) * 3.0, 0.0, 0.0)
	marker.add_to_group("fen_spawns")
	marker.set_meta("enemy_id", id)
	marker.set_meta("elite", elite)
	marker.set_meta("display_name", enemy_name(id, elite))
	game.add_child(marker)

func tick(_delta: float) -> void:
	pass

func enemy_count() -> int:
	return ENEMY_IDS.size()

func enemies() -> Array:
	return ENEMY_IDS.duplicate()

func has_enemy(id: String) -> bool:
	return ENEMY_IDS.has(id)

func enemy_name(id: String, elite: bool = false) -> String:
	var base: String = str(NAMES.get(id, ""))
	if base == "":
		return ""
	return ("Elite " + base) if elite else base

func stats(id: String) -> Dictionary:
	if not STATS.has(id):
		return {}
	return (STATS[id] as Dictionary).duplicate(true)

func has_elite(id: String) -> bool:
	return ELITES.has(id)

func elite_modifier(id: String) -> String:
	if not ELITES.has(id):
		return ""
	return str(ELITES[id].get("modifier", ""))

func elite_sign(id: String) -> String:
	if not ELITES.has(id):
		return ""
	var sign_text: String = str(ELITES[id].get("sign", ""))
	if EliteEnemies != null:
		var known: String = EliteEnemies.visible_sign(elite_modifier(id))
		if known != "":
			return known
	return sign_text

func elite_stats(id: String) -> Dictionary:
	if not STATS.has(id) or not ELITES.has(id):
		return {}
	var out: Dictionary = (STATS[id] as Dictionary).duplicate(true)
	var e: Dictionary = ELITES[id]
	out["health"] = float(out["health"]) * float(e.get("health_mult", 1.5))
	out["damage"] = float(out["damage"]) * float(e.get("damage_mult", 1.2))
	out["elite"] = true
	out["modifier"] = str(e.get("modifier", ""))
	out["sign"] = elite_sign(id)
	out["display_name"] = enemy_name(id, true)
	return out

func spawn_table() -> Dictionary:
	return SPAWN_TABLE.duplicate(true)

func spawn_room_count() -> int:
	return SPAWN_TABLE.size()

func has_spawn_room(room_name: String) -> bool:
	return SPAWN_TABLE.has(room_name)

func spawns_for(room_name: String) -> Array:
	if not SPAWN_TABLE.has(room_name):
		return []
	return (SPAWN_TABLE[room_name] as Array).duplicate()

func spawn_count(room_name: String) -> int:
	return spawns_for(room_name).size()

func total_spawn_entries() -> int:
	var total: int = 0
	for room_name in SPAWN_TABLE.keys():
		total += (SPAWN_TABLE[room_name] as Array).size()
	return total

func room_has_enemy(room_name: String, id: String) -> bool:
	return spawns_for(room_name).has(id)

func witch_is_ranged() -> bool:
	return true

func witch_attack_range() -> float:
	return WITCH_RANGE

func witch_hex_only() -> bool:
	return true

func witch_hex_damage() -> float:
	return 0.0

func make_witch_hex() -> Dictionary:
	return {"slow": HEX_SLOW, "time_left": HEX_DURATION, "damage": 0.0, "kind": "slow_hex"}

func hex_affects(distance: float) -> bool:
	return distance >= 0.0 and distance <= WITCH_RANGE

func tick_witch_hex(debuff: Dictionary, delta: float, in_range: bool) -> float:
	if not in_range or float(debuff.get("time_left", 0.0)) <= 0.0:
		return 0.0
	debuff["time_left"] = max(0.0, float(debuff["time_left"]) - max(0.0, delta))
	return float(debuff.get("slow", HEX_SLOW))
