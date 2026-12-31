extends Node
## Piece 43 White Keep enemies: Court Swordsman and Whisperer, each with an
## elite variant through EliteEnemies modifiers.

const SPAWN_PREFIX: String = "WhiteSpawn_"
const PARry_WINDUP: float = 0.45
const RIPOSTE_MULTIPLIER: float = 1.6
const WHISPER_RADIUS: float = 5.0
const WHISPER_DURATION: float = 4.0
const WHISPER_SLOW: float = 0.65
const ENEMIES: Dictionary = {
	"court_swordsman": {"health": 85.0, "damage": 16.0, "speed": 3.4, "type_id": 14},
	"whisperer": {"health": 60.0, "damage": 11.0, "speed": 3.0, "type_id": 15},
}
const ELITE_VARIANTS: Dictionary = {
	"court_swordsman": "armoured",
	"whisperer": "cursed",
}
const ELITE_HEALTH_MULTIPLIER: float = 1.6
const ELITE_DAMAGE_MULTIPLIER: float = 1.35

var built_games: Dictionary = {}

func attach(game: Node) -> void:
	if game == null or built_games.has(game.get_instance_id()):
		return
	built_games[game.get_instance_id()] = true
	_spawn_nodes(game)

func _spawn_nodes(game: Node) -> void:
	for id in ENEMIES.keys():
		if game.has_node(SPAWN_PREFIX + str(id)):
			continue
		var n := Node3D.new()
		n.name = SPAWN_PREFIX + str(id)
		n.position = Vector3(200.0, 0.2, 20.0) if str(id) == "court_swordsman" else Vector3(214.0, 0.2, 34.0)
		n.add_to_group("white_keep_spawns")
		n.set_meta("enemy_id", str(id))
		n.set_meta("district", "white_keep")
		n.set_meta("elite_modifier", elite_modifier(str(id)))
		game.add_child(n)

func enemy_count() -> int:
	return ENEMIES.size()

func enemies() -> Array:
	return ENEMIES.keys()

func has_enemy(id: String) -> bool:
	return ENEMIES.has(id)

func stats(id: String) -> Dictionary:
	if not ENEMIES.has(id):
		return {}
	return ENEMIES[id].duplicate()

func elite_stats(id: String) -> Dictionary:
	if not ENEMIES.has(id) or not has_elite(id):
		return {}
	var s: Dictionary = stats(id)
	s["health"] = float(s.get("health", 0.0)) * ELITE_HEALTH_MULTIPLIER
	s["damage"] = float(s.get("damage", 0.0)) * ELITE_DAMAGE_MULTIPLIER
	s["elite"] = elite_modifier(id)
	s["sign"] = elite_sign(id)
	return s

func enemy_type_id(id: String) -> int:
	return int(ENEMIES.get(id, {}).get("type_id", -1))

func elite_count() -> int:
	return ELITE_VARIANTS.size()

func has_elite(id: String) -> bool:
	return ELITE_VARIANTS.has(id)

func elite_modifier(id: String) -> String:
	return str(ELITE_VARIANTS.get(id, ""))

func elite_is_valid(id: String) -> bool:
	return EliteEnemies.modifiers().has(elite_modifier(id))

func elite_sign(id: String) -> String:
	return EliteEnemies.visible_sign(elite_modifier(id))

func spawn_table() -> Array:
	return ENEMIES.keys()

func spawn_names(game: Node) -> Array:
	if game == null:
		return []
	var out: Array = []
	for id in ENEMIES.keys():
		if game.has_node(SPAWN_PREFIX + str(id)):
			out.append(str(id))
	return out

func swordsman_parries(attack_windup: float) -> bool:
	return attack_windup >= PARry_WINDUP

func swordsman_riposte(base_damage: float, parried: bool) -> float:
	if not parried:
		return base_damage
	return base_damage * RIPOSTE_MULTIPLIER

func make_whisper_debuff() -> Dictionary:
	return {"radius": WHISPER_RADIUS, "duration": WHISPER_DURATION, "timer": WHISPER_DURATION, "slow": WHISPER_SLOW}

func whisper_affects(distance: float) -> bool:
	return distance <= WHISPER_RADIUS

func whisper_movement_multiplier(debuffed: bool) -> float:
	if debuffed:
		return WHISPER_SLOW
	return 1.0

func tick_whisper(debuff: Dictionary, delta: float, in_range: bool) -> float:
	if float(debuff.get("timer", 0.0)) <= 0.0:
		return 1.0
	var step: float = max(0.0, delta)
	if in_range:
		debuff["timer"] = max(0.0, float(debuff.get("timer", 0.0)) - step)
		return float(debuff.get("slow", WHISPER_SLOW))
	debuff["timer"] = max(0.0, float(debuff.get("timer", 0.0)) - step)
	return 1.0

func boss_has_herald() -> bool:
	return NobleWiring.boss_rotation().has("Court Herald")
